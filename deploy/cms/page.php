<?php
/*
 *  Page base class
 *
 *  (c) Copyright 2020 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/script.php');
include_once(__DIR__ . '/frontend.php'); // TODO: remove when all content ported
include_once(__DIR__ . '/session.php');

$function = new \Twig\TwigFunction('page_title', function ($title)
  {
    global $script;

    $script->getPage()->setTitle($title);
  });
$twig->addFunction($function);

$function = new \Twig\TwigFunction('place_chart', function(string $name, $width, $height): string
  {
    global $script;

    return $script->getPage()->chart($name)->place($width, $height);
  });
$twig->addFunction($function);

abstract class Verbosity
{
    const Information = 2;
    const Warning =     3;
    const Error =       4;
}

class ScriptPage extends Script
{
  private $page = null;
  
  public function __construct()
  {
    // call parent implementation
    parent::__construct();

    $this->page = pageCreate();
  }

  public function handleAction($action)
  {
    $page = $this->getPage();
    $page->handleAction($action);
  }

  public function invoke(): void
  {
    $page = $this->getPage();
    $page->loadLocalizedTexts();

    // call parent implementation
    parent::invoke();

    $page->invoke();
  }

  public function getOutput()
  {
    $page = $this->getPage();
    return $page->getOutput();
  }

  public function getHttpStatus()
  {
    $page = $this->getPage();
    return $page->getHttpStatus();
  }

  public function getHttpHeaders()
  {
    $page = $this->getPage();
    return $page->getHttpHeaders();
  }

  public function getPage()
  {
    return $this->page;
  }
}
function scriptCreate()
{
  return new ScriptPage();
}

class Page extends ScriptOutput
{
  protected $title = '';
  protected $template = '';
  protected $templateName = '';  
  protected $download = null;
  protected $notifications = [];
  protected $args = [];

  protected $texts = [];
  protected $links = [];

  protected $charts = [];
  protected $datasources = [];

  public function __construct($title='', $template='')
  {
    parent::__construct();

    sessionHandle();

    $this->setTitleTemplate($title, $template);
  }
  
  public function setTitleTemplate($title, $template): void
  {
    $this->setTitle(empty($title) ? '' : $title);
    $this->template = empty($template) ? '' : $template;
  }

  public function invoke()
  {
    global $environment;
    global $site;

    $this->generateArgs($this->args);

    $body =          $this->generateBody();
    $leftpane =      $this->generateLeftPane();
    $advertisement = $this->generateAdvertisement();
    $index =         $this->generateIndex();

    $version = $environment->getVersion();
    $label = $version['label'];
    $label .= ', ';
    $label .= frontendDate($version['released']);

    // render resulting page
    $args = $this->args;
    $args['body'] =          $body;
    $args['title'] =         $this->title();
    $args['advertisement'] = $advertisement;
    $args['index'] =         $index;
    $args['leftpane'] =      $leftpane;
    $args['notifications'] = $this->notifications;
    $args['version'] =       $label;
    if ($this->download)
    {
      $args['download'] = $this->download;
    }
    $output = parent::renderTemplate($site['pagetemplate'], $args);
    $this->appendToOutput($output);
  }

  public function loadLocalizedTexts(): void
  {
    global $session;

    frontendLoadHtml($this->texts);

    if (sizeof($this->links) > 0)
    {
      $langid = $session['langid'];
      frontendResolveLinks($this->links, $langid);
    }
  }

  protected function title(): string
  {
    return $this->title;
  }

  public function setTitle(string $title): void
  {
    $this->title = $title;
  }

  // TODO: remove this method when accounting and activities news will use TWIG templates
  protected function generateALink($name, $label): string
  {
    $path = path($name);
    $atag = "<a href='$path'>$label</a>";
    return $atag;
  }

  protected function generateLeftPane()
  {
    global $session;
    global $twig;
      
    $news = "{% if session.lang == 'en' %}" . PHP_EOL .
            "{% set News = 'News' %}" . PHP_EOL .
            "{% set OlderEvents = 'Older events...' %}" . PHP_EOL .
            "{% else %}" . PHP_EOL .
            "{% set News = 'Novinky' %}" . PHP_EOL .
            "{% set OlderEvents = 'Starší události...' %}" . PHP_EOL .
            "{% endif %}" . PHP_EOL .
            "<h2>{{ News }}</h2>" . PHP_EOL .
            "<div class='content'>" . PHP_EOL .
            frontendNews(1, $session['langid']) . PHP_EOL .
            $this->generateALink('OlderEvents', '{{ OlderEvents }}') . PHP_EOL .
            "</div>";

    $twigTemplate = $twig->createTemplate($news);
    return $twigTemplate->render($this->args);
  }

  protected function generateArgs(array &$args): void
  {
    global $cart;
    global $environment;
    global $request;
    global $session;

    $feature = [
      'activity' => $environment->hasActivity(),
      'accounting' => $environment->hasAccounting()
    ];

    $argsession['administrator'] = sessionIsAdministrator();
    $argsession['anonymous'] =     sessionIsAnonymous();
    $argsession['user'] =          $session['user'];
    $argsession['carttotal'] =     frontendMoney($cart->total);
    $argsession['carttotalvat'] =  frontendMoney($cart->totalvat);
    $argsession['lang'] =          $session['lang'];

    // HEAD
    $args['scripts'] = [];
    $args['metas'] =   [];

    $args['session'] = $argsession;
    $args['texts'] =   $this->texts;
    $args['links'] =   $this->links; // TODO: subject to remove
    $args['feature'] = $feature;
    $args['request'] = $request;

    $charts = [];
    foreach($this->charts as $chartobj)
    {
      $chart = $chartobj->generateArgs();

      array_push($charts, $chart);
    }
    $args['charts'] = $charts;

    $datasources = [];
    foreach($this->datasources as $source)
    {
      array_push($datasources, $source->generateArgs());
    }
    $args['datasources'] = $datasources;
  }

  public function addChart($chart): void
  {
    $this->charts[$chart->name()] = $chart;
  }
  public function chart($name)
  {
    return $this->charts[$name];
  }

  public function addDataSource($data): void
  {
    array_push($this->datasources, $data);
  }

  protected function generateBody(): string
  {
    if (empty($this->templateName))
    {
      global $twig;
      
      $twigTemplate = $twig->createTemplate($this->template);
      $output = $twigTemplate->render($this->args);
    }
    else
    {
      // we call parent to avoid another generateArgs() method call
      $output = parent::renderTemplate($this->templateName, $this->args);
    }

    return $output;
  }

  // legacy template rending
  protected function renderTemplate($template, $args=[]): string
  {
    $this->generateArgs($args);

    // call parent implementation
    return parent::renderTemplate($template, $args);
  }

  protected function generateAdvertisement(): string
  {
    return parent::renderTemplate('advertisement/subscription.html.twig', $this->args);
  }

  protected function generateIndex(): string
  {
    global $request;
    global $session;
    global $site;
    global $twig;

    $items = $request['items'];
    $topindex = min(1, count($items));

    $conditions = [];
    $uri = '';
    for ($index = 0;;)
    {
      array_push($conditions, "ccp.Path='$uri'");

      if ($index >= $topindex)
      {
        break;
      }

      if (!empty($uri))
      {
        $uri .= "/";
      }
      $uri .= $items[$index++];
    }

    $select = sprintf("SELECT c.Id, c.Name, ccp.PathType, ccp.Http " .
                      "FROM ContentCategoryPath ccp LEFT OUTER JOIN Content c ON ccp.ContentId=c.Id " .
                      "LEFT OUTER JOIN SiteFrontendCategory sfc ON ccp.CategoryId=sfc.CategoryId " .
                      "WHERE sfc.SiteId=%d AND c.Type=%d AND ((%s)) " .
                      "ORDER BY sfc.Priority ASC LIMIT 1",
                      $site['id'],
                      2, # block
                      implode(') OR (', $conditions));
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      return '';
    }

    $blockid = $row['Id'];

    $select = sprintf("SELECT c.Script, c.Parameters, ct.Title, ct.Content, ABS(ct.LanguageId-%d) AS LangDiff FROM " .
                      "Content c LEFT OUTER JOIN ContentTemplate ct ON c.Id=ct.ContentId " .
                      "WHERE c.Id=%d " .
                      "ORDER BY LangDiff ASC LIMIT 1",
                      $session['langid'],
                      $blockid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);
    
    if (empty($row))
    {
      return '';
    }

    $twigTemplate = $twig->createTemplate($row['Content']);
    return $twigTemplate->render($this->args);
  }

  protected function loginForm(): string
  {
    return $this->renderTemplate('account/login.html.twig');
  }

  protected function notify(int $verbosity, $templatename, $args=[])
  {
    global $twig;

    // load template
    $texts = [
      $templatename => ''
    ];
    frontendLoadHtml($texts);

    $twigTemplate = $twig->createTemplate($texts[$templatename]);
    $text = $twigTemplate->render($args);

    $notification = [
      'verbosity' => $verbosity,
      'text' =>      $text,
    ];
    array_push($this->notifications, $notification);
  }

  protected function sqlQueryToArgs($select): array
  {
    $result = sqlSelect($select);
    if ($row = sqlFetchRow($result))
    {
      return $row;
    }

    return [];
  }

  protected function sqlQueryToArray($select): array
  {
    $rows = [];

    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      array_push($rows, $row);
    }
    sqlFreeResult($result);

    return $rows;
  }
}

class PageContact extends Page
{
  protected $accountBilling = null;

  private $billingDbToItems = [];

  public function __construct()
  {
    parent::__construct();

    $this->texts['InvoiceEmail'] = '';
    $this->texts['InvoicePhone'] = '';
    $this->texts['InvoiceFirstName'] = '';
    $this->texts['InvoiceLastName'] = '';
    $this->texts['InvoiceCompany'] = '';
    $this->texts['InvoiceStreet'] = '';
    $this->texts['InvoiceCity'] = '';
    $this->texts['InvoiceZip'] = '';
    $this->texts['InvoiceState'] = '';
    $this->texts['InvoiceCountry'] = '';
    $this->texts['InvoiceRegistrationId'] = '';
    $this->texts['InvoiceVatId'] = '';
  }

  protected function ensureAccountBilling()
  {
    global $account;

    if (empty($this->accountBilling))
    {
      $select = sprintf("SELECT HEX(s.Uuid) AS SubjectUuid, HEX(sb.Uuid) AS SubjectBillingUuid, a.Email AS AccountEmail, " .
                        "sb.Email, sb.Phone, sb.FirstName, sb.LastName, sb.Company, sb.Street, sb.City, sb.Zip, sb.State, " .
                        "sb.Country, sb.TaxId, sb.VatId " .
                        "FROM Account a LEFT OUTER JOIN Subject s ON (a.Id=s.AccountId AND s.Type=0) " .
                        "LEFT OUTER JOIN SubjectBilling sb ON (s.Uuid=sb.SubjectUuid AND sb.Invalidated IS NULL) " .
                        "WHERE a.Id=%d",
                        $account['id']);
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if (empty($row['SubjectUuid']))
      {
        $row['Email'] = $row['AccountEmail'];
      }

      $this->accountBilling = $row;
    }
  }

  protected function getBillingFromParams()
  {
    global $environment;

    $billing = [
      'Email' =>     $environment->getParam('email'),
      'Phone' =>     $environment->getParam('phone'),
      'FirstName' => $environment->getParam('firstname'),
      'LastName' =>  $environment->getParam('lastname'),
      'Company' =>   $environment->getParam('company'),
      'Street' =>    $environment->getParam('street'),
      'City' =>      $environment->getParam('city'),
      'Zip' =>       $environment->getParam('zip'),
      'State' =>     $environment->getParam('state'),
      'Country' =>   $environment->getParam('country'),
      'TaxId' =>     $environment->getParam('taxid'),
      'VatId' =>     $environment->getParam('vatid')
    ];
    return $billing;
  }

  protected function invoiceContact($required='')
  {
    $this->ensureAccountBilling();

    $args = [
      'contact' =>  $this->accountBilling,
      'required' => $required
    ];
    return $this->renderTemplate('contact.html.twig', $args);
  }

  protected function updateAccountBilling($newAccountBilling)
  {
    global $account;
    global $environment;

    $this->ensureAccountBilling();

    // detect account billing change
    $changed = ($this->accountBilling['Email'] !=     $newAccountBilling['Email']) ||
               ($this->accountBilling['Phone'] !=     $newAccountBilling['Phone']) ||
               ($this->accountBilling['FirstName'] != $newAccountBilling['FirstName']) ||
               ($this->accountBilling['LastName'] !=  $newAccountBilling['LastName']) ||
               ($this->accountBilling['Company'] !=   $newAccountBilling['Company']) ||
               ($this->accountBilling['Street'] !=    $newAccountBilling['Street']) ||
               ($this->accountBilling['City'] !=      $newAccountBilling['City']) ||
               ($this->accountBilling['Zip'] !=       $newAccountBilling['Zip']) ||
               ($this->accountBilling['State'] !=     $newAccountBilling['State']) ||
               ($this->accountBilling['Country'] !=   $newAccountBilling['Country']) ||
               ($this->accountBilling['TaxId'] !=     $newAccountBilling['TaxId']) ||
               ($this->accountBilling['VatId'] !=     $newAccountBilling['VatId']);

    if ($changed)
    {
      // make sure the account subject exists
      if (empty($this->accountBilling['SubjectUuid']))
      {
        $subjectUuid = $environment->generateUuid();
        $insert = sprintf("INSERT INTO Subject(Uuid, AccountId) " .
                          "VALUES(0x%s, %d)",
                          $subjectUuid,
                          $account['id']);
        sqlExecute($insert);

        $this->accountBilling['SubjectUuid'] = $subjectUuid;
      }

      // mark previous account billing as the invalid one
      if (!empty($this->accountBilling['SubjectBillingUuid']))
      {
        $currentDateTime = $environment->getCurrentDateTime();
        $update = sprintf("UPDATE SubjectBilling SET Invalidated='%s' " .
                          "WHERE Uuid=0x%s",
                          $currentDateTime->format('Y-m-d H:i:s'),
                          $this->accountBilling['SubjectBillingUuid']);
        sqlExecute($update);
      }

      // insert new account billing record
      $subjectBillingUuid = $environment->generateUuid();
      $insert = sprintf("INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, " .
                        "Street, City, Zip, State, Country, TaxId, VatId) " .
                        "VALUES(0x%s, 0x%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)",
                        $subjectBillingUuid,
                        $this->accountBilling['SubjectUuid'],
                        sqlNullString($newAccountBilling['Email']),
                        sqlNullString($newAccountBilling['Phone']),
                        sqlNullString($newAccountBilling['FirstName']),
                        sqlNullString($newAccountBilling['LastName']),
                        sqlNullString($newAccountBilling['Company']),
                        sqlNullString($newAccountBilling['Street']),
                        sqlNullString($newAccountBilling['City']),
                        sqlNullString($newAccountBilling['Zip']),
                        sqlNullString($newAccountBilling['State']),
                        sqlNullString($newAccountBilling['Country']),
                        sqlNullString($newAccountBilling['TaxId']),
                        sqlNullString($newAccountBilling['VatId']));
      sqlExecute($insert);

      $newAccountBilling['SubjectUuid'] =        $this->accountBilling['SubjectUuid'];
      $newAccountBilling['SubjectBillingUuid'] = $subjectBillingUuid;
      $this->accountBilling = $newAccountBilling;
    }
  }
}

function pageProcess()
{
  scriptProcess();
}
?>