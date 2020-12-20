<?php
/*
 *  URI handling script
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../page.php');

define('MAX_SUPPORTED_PARAMS', 2);

class PageNotFoundException extends Exception
{
  public function __construct($pathNotFound)
  {
    parent::__construct('Requested page not found: '. $pathNotFound);
  }
}

function pageCreate()
{
  global $environment;
  global $request;
  global $session;
  global $site;

  try
  {
    // obtain page URI
    $uri = $environment->getRequestUri();
    $originalpath = strtok($uri, '?');

    // TODO: check path for invalid characters

    $path = ltrim($originalpath, '/');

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

    switch ($langid) {
      case 1: $request['lang'] = 'cs'; break;
      case 2: $request['lang'] = 'en'; break;
    }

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
    $select = sprintf("SELECT c.Id, c.Name, ccp.PathType, ccp.Http " .
                      "FROM ContentCategoryPath ccp LEFT OUTER JOIN Content c ON ccp.ContentId=c.Id " .
                      "LEFT OUTER JOIN SiteFrontendCategory sfc ON ccp.CategoryId=sfc.CategoryId " .
                      "WHERE (sfc.SiteId=%d) AND c.Type=%d AND ((%s)) " .
                      #"AND (ccp.LanguageId=%d OR ccp.LanguageId IS NULL) " .
                      "ORDER BY sfc.Priority ASC LIMIT 1",
                      $site['id'],
                      1, # content
                      #$langid,
                      implode(') OR (', $conditions));
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      throw new PageNotFoundException($uri);
    }

    $pagename = $row['Name'];
    $pathtype = $row['PathType'];
    $http =     $row['Http'];

    // generate redirect if requested
    if ($pathtype == 2)
    {
      $links = [
        $pagename => ''
      ];
      frontendResolveLinks($links, $langid);

      // redirect to https
      if ($environment->isHttps())
      {
        $url = $links[$pagename];
      }
      else
      {
        $url = "https://" . $environment->getHttpHost() . $links[$pagename];
      }

      throw new RedirectException($url);
    }

    // if HTTP cannot be used and it is used by thic connection generate just redirect
    if (!$http && !$environment->isHttps())
    {
      $url = "https://" . $environment->getHttpHost() . $originalpath;
      throw new RedirectException($url);
    }

    // obtain page definition
    // TODO: use content id
    $select = "SELECT c.Script, c.Parameters, ct.Title, ct.Content, ABS(ct.LanguageId-$langid) AS LangDiff FROM " .
              "Content c LEFT OUTER JOIN ContentTemplate ct ON c.Id=ct.ContentId " .
              "WHERE c.Name='$pagename' " .
              "ORDER BY LangDiff ASC LIMIT 1";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      // TODO: handle this case
    }

    $title =    $row['Title'];
    $template = $row['Content'];
    $script =   $row['Script'];

    if (empty($script))
    {
      $page = new Page($title, $template);
    }
    else
    {
      $params = $row['Parameters'];
      $parameters = $items;
      array_splice($parameters, 0, -$params);

      $scriptpath = __DIR__ . '/../content/' . $script;
      include_once($scriptpath);

      $page->setTitleTemplate($title, $template);
    }
  }
  catch(PageNotFoundException $exception)
  {
    // load unknown page
    $pagename = 'PageNotFound';
    $select = "SELECT ct.Title, ct.Content FROM ContentTemplate ct LEFT OUTER JOIN Content c ON ct.ContentId=c.Id " .
              "WHERE c.Name='" . $pagename . "' AND ct.LanguageId=" . sqlEscapeString($langid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $title =    $row['Title'];
    $template = $row['Content'];

    $page = new Page($title, $template);
    $page->setHttpStatus(404);
  }

  $request['content'] = $pagename;
  $request['items'] =   $items;

  // update session language
  if ($langid != $session['langid'])
  {
    $update = sprintf("UPDATE AccountUserSession SET LanguageId=%d WHERE Guid=0x%s",
                      $langid,
                      $session['id']);
    sqlExecute($update);

    $session['lang'] = $request['lang'];
    $session['langid'] = $langid;
  }

  return $page;
}

pageProcess();
?>