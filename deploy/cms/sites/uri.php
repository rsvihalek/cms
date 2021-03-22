<?php
/*
 *  URI handling script
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../page.php');
include_once(__DIR__ . '/../ScriptGo.php');

define('MAX_SUPPORTED_PARAMS', 2);

class PageNotFoundException extends Exception
{
  public function __construct($pathNotFound)
  {
    parent::__construct("Requested page not found: $pathNotFound");
  }
}

function pageCreate()
{
  global $environment;
  global $request;
  global $session;

  try
  {
    // obtain page URI
    $uri = $environment->getRequestUri();
    $https = $environment->isHttps();
    $page = scriptByUri($uri, $https);
  }
  catch(PageNotFoundException $exception)
  {
    // load unknown page
    $pagename = 'PageNotFound';
    $select = "SELECT ct.Title, ct.Content FROM ContentTemplate ct LEFT OUTER JOIN Content c ON ct.ContentId=c.Id " .
              "WHERE c.Name='" . $pagename . "' AND ct.LanguageId=" . $request['langid'];
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $title =    $row['Title'];
    $template = $row['Content'];

    $page = new Page($title, $template);
    $page->setHttpStatus(404);

    $request['content'] = $pagename;
  }

  // update session language
  if ($session && ($request['langid'] != $session['langid']))
  {
    $update = sprintf("UPDATE AccountUserSession SET LanguageId=%d WHERE Guid=0x%s",
                      $request['langid'],
                      $session['id']);
    sqlExecute($update);

    $session['lang'] = $request['lang'];
    $session['langid'] = $request['langid'];
  }

  return $page;
}

function scriptByUri($uri, $https=true)
{
  global $environment;
  global $request;
  global $session;
  global $site;

  $originalpath = strtok($uri, '?');

  // TODO: check path for invalid characters

  $path = ltrim(rtrim($originalpath, '/'), '/');

  // obtain language
  $langid = $site['deflangid'];

  // check for language in the path
  $items = explode('/', $path);
  if (count($items) > 0)
  {
    $languages = [
      'cs' => 1,
      'en' => 2
    ];
    $language = $items[0];
    if (array_key_exists($language, $languages))
    {
      //logDebug('Language path: ' . $language);

      $langid = $languages[$language];
      array_splice($items, 0, 1);
    }
  }
  $request['items'] = $items;

  switch ($langid) {
    case 1: $request['lang'] = 'cs'; break;
    case 2: $request['lang'] = 'en'; break;
  }
  $request['langid'] = $langid;

  // obtain name of page 
  $count = count($items);
  $conditions = [];
  $maxparams = min(MAX_SUPPORTED_PARAMS, max($count - 1, 0));
  for ($params = 0; $params <= $maxparams; ++$params)
  {
    // create page path without parameters
    $pathitems = $items;
    if ($params > 0)
    {
      array_splice($pathitems, -$params);
    }
    $path = implode('/', $pathitems);

    $condition = "ccp.Path='" . sqlEscapeString($path) . "' AND c.Parameters=" . $params;
    array_push($conditions, $condition);
  }
  $select = sprintf("SELECT c.Id, c.Name, c.Script, c.Parameters, c.Type, ccp.PathType, ccp.Http " .
                    "FROM ContentCategoryPath ccp LEFT OUTER JOIN Content c ON ccp.ContentId=c.Id " .
                    "LEFT OUTER JOIN SiteFrontendCategory sfc ON ccp.CategoryId=sfc.CategoryId " .
                    "WHERE (sfc.SiteId=%d) AND (c.Type IN (1, 3)) AND Published AND ((%s)) " .
                    #"AND (ccp.LanguageId=%d OR ccp.LanguageId IS NULL) " .
                    "ORDER BY sfc.Priority ASC LIMIT 1",
                    $site['id'],
                    #$langid,
                    implode(') OR (', $conditions));
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (empty($row))
  {
    throw new PageNotFoundException($uri);
  }

  $contentid = $row['Id'];
  $pagename =  $row['Name'];
  $type =      $row['Type'];
  $script =    $row['Script'];
  $params =    $row['Parameters'];
  $pathtype =  $row['PathType'];
  $http =      $row['Http'];

  // generate redirect if requested
  if ($pathtype == 2)
  {
    $uri = path($pagename, $langid);

    // redirect to https
    if ($https)
    {
      $url = $uri;
    }
    else
    {
      $url = "https://" . $environment->getHttpHost() . $uri;
    }

    throw new RedirectException($url);
  }

  // if HTTP cannot be used and it is used by this connection generate just redirect
  if (!$http && !$https)
  {
    $url = "https://" . $environment->getHttpHost() . $originalpath;
    throw new RedirectException($url);
  }

  // import script specified
  if ($script)
  {
    $parameters = $items;
    array_splice($parameters, 0, -$params);

    $scriptpath = __DIR__ . '/../content/' . $script;
    include_once($scriptpath);
  }

  switch ($type) {

  case 1:
    // obtain page title and template
    $select = sprintf("SELECT ct.Title, ct.Content, ABS(ct.LanguageId-%d) AS LangDiff, ft.Mime " .
                      "FROM ContentTemplate ct LEFT OUTER JOIN FileType ft ON ct.MimeTypeId=ft.Id " .
                      "WHERE ct.ContentId=%d " .
                      "ORDER BY LangDiff ASC LIMIT 1",
                      $langid,
                      $contentid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if ($row)
    {
      $title =    $row['Title'];
      $template = $row['Content'];
      $mime =     $row['Mime'];

      if (empty($mime))
      {
        if (empty($page))
        {
          $page = new Page();
        }
    
        $page->setTitleTemplate($title, $template);
      }
      else
      {
        $page = new ScriptOutput();
        $page->appendToOutput($template);
        $page->setHttpHeader("Content-type: $mime");
      }
    }
    else
    {
      if (empty($page))
      {
        $page = new Page();
      }
    }
    break;

  case 3:
    $select = sprintf("SELECT cr.Site, cr.ContentName, cr.Resource, ABS(cr.LanguageId-%d) AS LangDiff " .
                      "FROM ContentRedirect cr " .
                      "WHERE cr.ContentId=%d " .
                      "ORDER BY LangDiff ASC LIMIT 1",
                      $langid,
                      $contentid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if ($row)
    {
      $sitename = $row['Site'];
      $content =  $row['ContentName'];
      $resource = $row['Resource'];
    }
    else
    {
      // TODO: handle this in more generic way
      $sitename = 'www.activitymon.com';
      $content =  true;
      $resource = 'PageHome';
    }

    if (empty($page))
    {
      $page = new ScriptGo($sitename, $content, $resource, $langid);
    }

    break;
  }

  $request['content'] = $pagename;

  return $page;
}

pageProcess();
?>