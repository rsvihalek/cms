<?php
/*
 *  TWIG based script base class
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/vendor/autoload.php');

include_once(__DIR__ . '/environment/current.php');
include_once(__DIR__ . '/actmon.php');

// initialize twig templating engine stuff
$loader = new \Twig\Loader\FilesystemLoader(__DIR__ . '/templates');
$twig = new \Twig\Environment($loader, [
    'cache' => $environment->getPathCacheTwig(),
]);
$function = new \Twig\TwigFunction('path', function ($content, $langid=null) {
  return path($content, $langid);
});
$twig->addFunction($function);

function path($content, $langid=null): string
{
  global $session;
  global $site;

  if (empty($content))
  {
    return '';
  }

  if (empty($langid))
  {
    $langid = $session['langid'];
  }

  $sitemap = getSiteMap($site);

  if (!array_key_exists($content, $sitemap))
  {
    return '';
  }

  switch ($langid) {
  case 1: $language = 'cs'; break;
  case 2: $language = 'en'; break;
  }

  if (!array_key_exists($langid, $sitemap[$content]))
  {
    // if there is language neutral path use it
    if (array_key_exists(0, $sitemap[$content]))
    {
      $langid = 0;
    }
    else
    {
      // otherwise use the first available path
      foreach($sitemap[$content] as $langid => $path)
      {
        break;
      }
    }
  }

  // create final path
  $path = sprintf("/%s/%s",
          $language,
          $sitemap[$content][$langid]);

  return $path;
}

function getSiteMap($site)
{
  global $environment;
  global $request;
  global $twig;

  // generate site map file if needed
  $sitefile = $environment->getPathCacheSites() . str_replace('.', '-', $site['dns']) . '.php';
  if (!file_exists($sitefile))
  {
    $select = sprintf("SELECT ccp.Path, ccp.LanguageId, c.Name AS Content, l.Name AS Language " .
                      "FROM ContentCategoryPath ccp LEFT OUTER JOIN SiteFrontendCategory sfc ON ccp.CategoryId=sfc.CategoryId " .
                      "LEFT OUTER JOIN Content c ON ccp.ContentId=c.Id " .
                      "LEFT OUTER JOIN Language l ON ccp.LanguageId=l.Id " .
                      "WHERE sfc.SiteId=%d AND ccp.PathType=%d " .
                      "ORDER BY sfc.Priority ASC, Language ASC, Path ASC",
                      $site['id'],
                      1); # content
    $result = sqlSelect($select);

    // build dictionary from the database query
    $pathmap = [];
    while ($row = sqlFetchRow($result))
    {
      $content =    $row['Content'];
      $path =       $row['Path'];
      $language =   $row['Language'];
      $languageid = $row['LanguageId'];

      if (empty($languageid))
      {
        $languageid = 0;
      }

      if (array_key_exists($content, $pathmap))
      {
        $pathmap[$content][$languageid] = $path;
      }
      else
      {
        $pathmap[$content] = [
          $languageid => $path
        ];
      }
    }
    sqlFreeResult($result);

    // build contents from the path dictionary
    $contents = [];
    foreach($pathmap as $name => $dictionary)
    {
      $languages = [];
      foreach ($dictionary as $langid => $path)
      {
        $language = [
          'id' =>   $langid,
          'path' => $path
        ];
        array_push($languages, $language);
      }

      $content = [
        'name' =>      $name,
        'languages' => $languages
      ];
      array_push($contents, $content);
    }

    // generate temporary file
    $tempfile = sprintf("%d-sites.tmp", $request['id']);
    $file = fopen($tempfile, 'wt');
    $args = [
      'contents' => $contents
    ];
    fwrite($file, $twig->render('sitemap.php.twig', $args));
    fclose($file);

    // move temporary file to the proper location
    rename($tempfile, $sitefile);
  }

  include($sitefile);
  return $sitemap;
}

class ScriptOutput
{
  private $httpStatus = 200;
  private $httpHeaders = array();
  private $output = '';
  
  public function handleAction($action)
  {
    logWarning("Unhandled action: " . $action);
  }

  public function invoke()
  {
  }

  public function getOutput()
  {
    return $this->output;
  }

  protected function appendToOutput($output)
  {
    $this->output .= $output;
  }

  public function getHttpStatus()
  {
    return $this->httpStatus;
  }

  public function setHttpStatus($status)
  {
    $this->httpStatus = $status;
  }

  public function setHttpHeader($header, $replace=null, $status=null)
  {
    // TODO: handle $replace variable
    $index = count($this->httpHeaders);
    $this->httpHeaders[$index] = $header;

    if (isset($status))
    {
      $this->httpStatus = $status;
    }
    //header($header, $replace, $status);
  }

  public function getHttpHeaders()
  {
    return $this->httpHeaders;
  }

  protected function renderTemplate($template, $args=[])
  {
    global $twig;
    global $site;

    $args['STATIC_ROOT'] = 'https://static.activitymon.com/account/v1/';
    $args['site'] =        $site;
    return $twig->render($template, $args);
  }

  protected function renderTemplateToOutput($template, $args=[])
  {
    $output = $this->renderTemplate($template, $args);
    $this->appendToOutput($output);
  }
}
?>
