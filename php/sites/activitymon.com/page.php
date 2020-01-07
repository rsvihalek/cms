<?php

// account.activitymon.com/page.php
$scriptid = 23;

// start script procesing
include_once '../../frontend.php';
include_once '../../session.php';
scriptStart($scriptid);

// handle session related stuff
sessionHandle();

class frontendStaticPage extends frontendPage
{
  private $title = '';
  private $body = '';

  public function __construct($title, $body)
  {
    $this->title = $title;
    $this->body = $body;
  }

  public function title()
  {
    return $this->title;
  }
  
  public function generateBody()
  {
    echo("<h1 class='page-title'>" . $this->title . "</h1>\n");
    echo($this->body);
  }
}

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
    $page = new frontendStaticPage($title, $html);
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
  $page = new frontendStaticPage($title, $html);
}

include_once '../../frontend-page.php';

// finish script processing
scriptStop();
?>
