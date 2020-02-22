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
    'OlderEvents' => ''
  );

  public function __construct()
  {
    sessionHandle();
  }
  
  public function invoke()
  {
    $head = $this->generateHead();
    $body = $this->generateBody();
    $leftpane = $this->generateLeftPane();
    $footer = $this->generateFooter();

    // render resulting page
    $args = [
      'head' =>     $head,
      'body' =>     $body,
      'leftpane' => $leftpane,
      'footer' =>   $footer,
    ];
    $this->renderTemplateToOutput('page.html.twig', $args);
  }

  public function loadLocalizedTexts()
  {
    global $environment;
    global $sessionlangid;

    frontendLoadHtml($this->texts);

    $select = "SELECT Variable, Text FROM " .
              "ScriptText st " .
              "WHERE (st.ScriptId IS NULL OR st.ScriptId=" . $this->scriptid . ") AND (LanguageId IS NULL OR LanguageId=" . $sessionlangid . ")";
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

  protected function title()
  {
    return $this->texts['PageTitle'];
  }

  protected function generateHead()
  {
    if (sizeof($this->links) > 0)
    {
      $langid = $GLOBALS['sessionlangid'];
    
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
    
      $select = "SELECT sp.Name, spth.Path FROM " .
                "SitePage sp LEFT OUTER JOIN SitePath spth ON ((sp.Id = spth.PageId) AND (LanguageId=" . $langid . " OR (LanguageId IS NULL))) " .
                "WHERE sp.Name IN (" . $names . ")";
      $result = sqlSelect($select);
    
      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        $name = $row['Name'];
        $path = $row['Path'];
    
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

  protected function linkUrl ($name, $params=null)
  {
    $link = '/page.php?path=' . $this->links[$name];

    if (isset($params) && (sizeof($params) > 0))
    {
      $link .= "&" . http_build_query($params);
    }

    return $link;
  }

  protected function generateALink($name, $label, $params=null)
  {
    $atag = '<a href="' . $this->linkUrl($name, $params) . '">' . $label . '</a>';
    return $atag;
  }

  protected function generateLeftPane()
  {
    global $sessionlangid;
    $news = "<h2>" . $this->texts['News'] . "</h2>\n" .
            "<div class='content'>\n" .
            frontendNews(1, $sessionlangid) . "\n" .
            $this->generateALink('OlderEvents', $this->texts['OlderEventsLink']) . "\n" .
            "</div>";
    return $news;
  }

  protected function generateBody()
  {
  }

  public function generateFooter()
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

  protected function renderTemplate($template, $args=[])
  {
    global $session;
    global $sessionuser; // TODO: isn't it part of $session variable?

    $argsession['administrator'] = sessionIsAdministrator();
    $argsession['anonymous'] =     sessionIsAnonymous();
    $argsession['user'] =          $sessionuser;
    $argsession['carttotal'] =     frontendMoney($session['carttotal']);
    $argsession['carttotalvat'] =  frontendMoney($session['carttotal'] * (1 + VAT));

    $args['session'] = $argsession;
    $args['texts'] =   $this->texts;

    // call parent implementation
    return parent::renderTemplate($template, $args);
  }
}
function pageProcess()
{
  scriptProcess();
}
?>
