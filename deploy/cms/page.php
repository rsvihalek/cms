<?php
include_once(__DIR__ . '/script.php');
include_once(__DIR__ . '/frontend.php'); // TODO: remove when all content ported
include_once(__DIR__ . '/session.php');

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
    $page = $this->page;
    $page->handleAction($action);
  }

  public function invoke()
  {
    $page = $this->page;
    $page->loadLocalizedTexts();

    // call parent implementation
    parent::invoke();

    $page->invoke();
  }

  public function getOutput()
  {
    $page = $this->page;
    return $page->getOutput();
  }

  public function getHttpStatus()
  {
    $page = $this->page;
    return $page->getHttpStatus();
  }

  public function getHttpHeaders()
  {
    $page = $this->page;
    return $page->getHttpHeaders();
  }
}
function scriptCreate()
{
  return new ScriptPage();
}

class Page extends ScriptOutput
{
  protected $scriptid = 0;
  protected $downloadurl = '';

  protected $texts = array(
    'OlderEventsLink' => '',
    'CopyrightHeader' => '',
    'Keywords' => '',
    'News' => '',
  );
  protected $links = array(
    'PageHome' => '',
    'ActivitiesSummary' => '',
    'Shop' => '',
    'ShopCart' => '',
    'Download' => '',
    'Support' => '',
    'AdminSummary' => '',
    'Account' => '',
    'AccountLogout' => '',
    'AccountRegistration' => '',
    'AccountSettings' => '',
    'OlderEvents' => ''
  );

  public function __construct()
  {
    sessionHandle();
  }
  
  public function invoke()
  {
    global $environment;
    global $site;

    $head =          $this->generateHead();
    $body =          $this->generateBody();
    $leftpane =      $this->generateLeftPane();
    $advertisement = $this->generateAdvertisement();
    $index =         $this->generateIndex();

    $version = $environment->getVersion();
    $label = $version['label'];
    $label .= ', ';
    $label .= frontendDate($version['released']);

    // render resulting page
    $args = [
      'head' =>          $head,
      'body' =>          $body,
      'advertisement' => $advertisement,
      'index' =>         $index,
      'leftpane' =>      $leftpane,
      'version' =>       $label,
      'downloadurl' =>   $this->downloadurl,
    ];
    $this->renderTemplateToOutput($site['pagetemplate'], $args);
  }

  public function loadLocalizedTexts()
  {
    global $environment;
    global $session;

    frontendLoadHtml($this->texts);

    $select = "SELECT Variable, Text FROM " .
              "ScriptText st " .
              "WHERE LanguageId IS NULL OR LanguageId=" . $session['langid'];
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
        $variable = $row['Variable'];
        $text =     $row['Text'];

        $this->texts[$variable] = $text;
        //logDebug($variable . " => " . $this->texts[$variable]);

        $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    if (sizeof($this->links) > 0)
    {
      $langid = $session['langid'];
    
      // create loading query
      $names = "";
      foreach ($this->links as $name => $link)
      {
        if (!empty($names))
        {
          $names .= ",";
        }
        $names .= "'" . $name . "'";
      }
    
      $languages = [
        0 => 'en',
        1 => 'cs'
      ];

      $select = "SELECT c.Name, ccp.Path, ccp.LanguageId FROM " .
                "Content c LEFT OUTER JOIN ContentCategoryPath ccp ON ((c.Id = ccp.ContentId) AND (LanguageId=" . $langid . " OR (LanguageId IS NULL))) " .
                "WHERE c.Name IN (" . $names . ")";
      $result = sqlSelect($select);
    
      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        $name =   $row['Name'];
        $path =   $row['Path'];
        $langid = $row['LanguageId'];

        if (array_key_exists($langid, $languages))
        {
          $path = '/' . $languages[$langid] . '/' . $path;
        }
        else
        {
          $path = '/' . $path;
        }
    
        $this->links[$name] = $path;
    
        $row = sqlFetchRow($result);
      }
      sqlFreeResult($result);
    }
  }

  protected function title(): string
  {
    return $this->texts['PageTitle'];
  }

  protected function generateHead()
  {
    global $session;

    // render head template to the output
    $args = [
      'title' =>     $this->title(),
      'copyright' => $this->texts['CopyrightHeader'],
      'keywords' =>  $this->texts['Keywords'],
    ];
    return $this->renderTemplate('head.html.twig', $args);
  }

  protected function generateALink($name, $label): string
  {
    $atag = '<a href="' . $this->links[$name] . '">' . $label . '</a>';
    return $atag;
  }

  protected function generateLeftPane()
  {
    global $session;
    $news = "<h2>" . $this->texts['News'] . "</h2>\n" .
            "<div class='content'>\n" .
            frontendNews(1, $session['langid']) . "\n" .
            $this->generateALink('OlderEvents', $this->texts['OlderEventsLink']) . "\n" .
            "</div>";
    return $news;
  }

  protected function generateBody(): string
  {
    return '';
  }

  protected function renderTemplate($template, $args=[]): string
  {
    global $cart;
    global $session;

    $argsession['administrator'] = sessionIsAdministrator();
    $argsession['anonymous'] =     sessionIsAnonymous();
    $argsession['user'] =          $session['user'];
    $argsession['carttotal'] =     frontendMoney($cart->total);
    $argsession['carttotalvat'] =  frontendMoney($cart->totalvat);
    $argsession['lang'] =          $session['lang'];

    $args['session'] = $argsession;
    $args['texts'] =   $this->texts;
    $args['links'] =   $this->links;

    // call parent implementation
    return parent::renderTemplate($template, $args);
  }

  protected function generateAdvertisement(): string
  {
    $args = [];
    return $this->renderTemplate('advertisement/subscription.html.twig', $args);
  }

  protected function generateIndex(): string
  {
    $index = '';
    return $index;
  }
}

class PageContact extends Page
{
  protected $accountBilling = null;

  private $billingDbToItems = [

  ];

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
