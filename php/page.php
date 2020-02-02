<?php
include_once(__DIR__ . '/script.php');
include_once(__DIR__ . '/frontend.php'); // TODO: remove when all content ported
include_once(__DIR__ . '/session.php');

//define('STATIC_ROOT', 'https://static.activitymon.com/account/v1/');

class Page extends Script
{
  var $downloadurl = '';

  protected $texts = array(
    'OlderEventsLink' => '',
    'CopyrightHeader' => '',
    'Keywords' => ''
  );
  protected $links = array(
    'OlderEvents' => ''
  );

  public function __construct()
  {
    // call parent implementation
    parent::__construct();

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

  protected function title()
  {
    return frontendText('PageTitle');
  }

  protected function generateHead()
  {
    frontendLoadHtml($this->texts);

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
    $news = "<h2>" . frontendText('News') . "</h2>\n" .
            "<div class='content'>\n" .
            frontendNews(1, $sessionlangid) . "\n" .
            $this->generateALink('OlderEvents', $this->texts['OlderEventsLink']) . "\n" .
            "</div>\n";
    return $news;
  }

  protected function generateBody()
  {
  }

  public function generateFooter()
  {
    global $environment;
    global $site;

    $version = $environment->getVersion();
    $label = $version['label'];
    $label .= ', ';
    $label .= frontendDate($version['released']);

    // render head template to the output
    $args = [];
    return $this->renderTemplate('footer.html.twig', $args);
  }

  protected function renderTemplate($template, $args=[])
  {
    global $environment;
    global $sessionuser;
    global $twig;

    $session['administrator'] = sessionIsAdministrator();
    $session['anonymous'] =     sessionIsAnonymous();
    $session['user'] =          $sessionuser;

    $feature['activity'] = $environment->hasActivity();

    $args['STATIC_ROOT'] = 'https://static.activitymon.com/account/v1/';
    $args['session'] =     $session;
    $args['feature'] =     $feature;
    return $twig->render($template, $args);
  }

  protected function renderTemplateToOutput($template, $args=[])
  {
    $output = $this->renderTemplate($template, $args);
    $this->appendToOutput($output);
  }
}
?>
