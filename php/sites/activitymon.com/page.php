<?php
include_once('../../page.php');

class PageStatic extends Page
{
  private $title = '';
  private $body = '';

  public function __construct($title, $body)
  {
    parent::__construct();

    $this->title = $title;
    $this->body = $body;
  }

  public function title()
  {
    return $this->title;
  }
  
  public function generateBody()
  {
    $output = "<h1 class='page-title'>" . $this->title . "</h1>\n";
    $output .= $this->body;
    return $output;
  }
}

function pageCreate()
{
  global $environment;

  // default language is Czech
  // TODO: obtain identifier of the really used language
  $langid = 1;

  $path = $environment->getParam('path');
  $select = "SELECT spg.Script, sph.Title, sph.Html FROM SitePath sp " .
            "LEFT OUTER JOIN SitePage spg ON sp.PageId=spg.Id " .
            "LEFT OUTER JOIN SitePageHtml sph ON (spg.Id=sph.PageId AND sph.LanguageId=" . sqlEscapeString($langid) . ") " .
            "WHERE sp.Path='" . sqlEscapeString($path) . "'";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (!empty($row))
  {
    $script = $row['Script'];
    if (empty($script))
    {
      $title = $row['Title'];
      $html =  $row['Html'];
      $page = new PageStatic($title, $html);
    }
    else
    {
      $scriptpath = '../../' . $script;
      include_once($scriptpath);
    }
  }

  if (empty($page))
  {
    // load unknown page
    $name = 'UnknownPage';
    $select = "SELECT sph.Title, sph.Html FROM SitePageHtml sph LEFT OUTER JOIN SitePage sp ON sph.PageId=sp.Id " .
              "WHERE sp.Name='" . sqlEscapeString($name) . "' AND sph.LanguageId=" . sqlEscapeString($langid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $title = $row['Title'];
    $html =  $row['Html'];
    $page = new PageStatic($title, $html);
  }

  return $page;
}

pageProcess();
?>
