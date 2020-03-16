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

    $head = $this->generateHead();
    $body = $this->generateBody();
    $leftpane = $this->generateLeftPane();
    $footer = $this->generateFooter();

    // create top level menu
/*    $menu = [];
    $item = [
      'url' =>         $this->links['PageHome'],
      'label' =>       $this->texts['Summary'],
      'description' => $this->texts['SummaryDesc']
    ];
    array_push($menu, $item);

    if ($environment->hasActivity())
    {
      $item = [
        'url' =>         $this->links['ActivitiesSummary'],
        'label' =>       $this->texts['Activities'],
        'description' => $this->texts['ActivitiesDesc']
      ];
      array_push($menu, $item);
    }

    $item = [
      'url' =>         $this->links['Shop'],
      'label' =>       $this->texts['Shop'],
      'description' => $this->texts['ShopDesc']
    ];
    array_push($menu, $item);

    $item = [
      'url' =>         $this->links['Download'],
      'label' =>       $this->texts['Download'],
      'description' => $this->texts['DownloadDesc']
    ];
    array_push($menu, $item);

    $item = [
      'url' =>         $this->links['Support'],
      'label' =>       $this->texts['Support'],
      'description' => $this->texts['SupportDesc']
    ];
    array_push($menu, $item);

    if (sessionIsAdministrator())
    {
      $item = [
        'url' =>         $this->links['AdminSummary'],
        'label' =>       $this->texts['Administration'],
        'description' => $this->texts['AdministrationDesc']
      ];
      array_push($menu, $item);
    }*/

    // render resulting page
    $args = [
      'head' =>     $head,
      'body' =>     $body,
      'leftpane' => $leftpane,
      'footer' =>   $footer,
//      'menu' =>     $menu
    ];
    $this->renderTemplateToOutput('page.html.twig', $args);
  }

  public function loadLocalizedTexts()
  {
    global $environment;
    global $session;

    frontendLoadHtml($this->texts);

    $select = "SELECT Variable, Text FROM " .
              "ScriptText st " .
              "WHERE (st.ScriptId IS NULL OR st.ScriptId=" . $this->scriptid . ") AND (LanguageId IS NULL OR LanguageId=" . $session['langid'] . ")";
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
  }

  protected function title(): string
  {
    return $this->texts['PageTitle'];
  }

  protected function generateHead()
  {
    global $session;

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

      $select = "SELECT sp.Name, spth.Path, spth.LanguageId FROM " .
                "SitePage sp LEFT OUTER JOIN SitePath spth ON ((sp.Id = spth.PageId) AND (LanguageId=" . $langid . " OR (LanguageId IS NULL))) " .
                "WHERE sp.Name IN (" . $names . ")";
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

    // render head template to the output
    $args = [
      'title' =>     $this->title(),
      'copyright' => $this->texts['CopyrightHeader'],
      'keywords' =>  $this->texts['Keywords'],
    ];
    return $this->renderTemplate('head.html.twig', $args);
  }

/*  protected function linkUrl ($name, $params=null)
  {
    $link = '/page.php?path=' . $this->links[$name];

    if (isset($params) && (sizeof($params) > 0))
    {
      $link .= "&" . http_build_query($params);
    }

    return $link;
  }*/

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

  protected function generateFooter(): string
  {
    global $environment;
    global $version;

    $version = $environment->getVersion();
    $label = $version['label'];
    $label .= ', ';
    $label .= frontendDate($version['released']);

    // render head template to the output
    $args = array(
      'version' => $label
    );
    if (!empty($this->downloadurl))
    {
      $args['downloadurl'] = $this->downloadurl;
    }

    return $this->renderTemplate('footer.html.twig', $args);
  }

  protected function renderTemplate($template, $args=[]): string
  {
    global $session;

    $argsession['administrator'] = sessionIsAdministrator();
    $argsession['anonymous'] =     sessionIsAnonymous();
    $argsession['user'] =          $session['user'];
    $argsession['carttotal'] =     frontendMoney($session['carttotal']);
    $argsession['carttotalvat'] =  frontendMoney($session['carttotal'] * (1 + VAT));

    $args['session'] = $argsession;
    $args['texts'] =   $this->texts;
    $args['links'] =   $this->links;

    // call parent implementation
    return parent::renderTemplate($template, $args);
  }
}

class PageContact extends Page
{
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

  protected function invoiceContact($row, $required='')
  {
    $args = [
      'contact' => $row,
      'required' => $required
    ];
    return $this->renderTemplate('contact.html.twig', $args);
  }
}

function pageProcess()
{
  scriptProcess();
}
?>
