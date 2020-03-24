<?php
include_once('../../page.php');

class PageNotFoundException extends Exception
{
  public function __construct($pathNotFound)
  {
    parent::__construct('Requested page not found: '. $pathNotFound);
  }
}

class PageStatic extends Page
{
  private $title = '';
  private $body = '';

  public function __construct($title, $body)
  {
    parent::__construct();

    $this->title = $title;
    $this->body =  $body;
  }

  protected function title(): string
  {
    return $this->title;
  }
  
  protected function generateBody(): string
  {
    $output = "<h1 class='page-title'>" . $this->title . "</h1>\n";
    $output .= $this->body;
    return $output;
  }
}

class PageStaticInternal extends PageStatic
{
  public function __construct($name, $langid)
  {
    $select = "SELECT sph.Title, sph.Html FROM SitePageHtml sph LEFT OUTER JOIN SitePage sp ON sph.PageId=sp.Id " .
              "WHERE sp.Name='" . $name . "' AND sph.LanguageId=" . sqlEscapeString($langid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    if (empty($row))
    {
      logCritical('Internal page not found: ' . $name);
      // TODO: throw exception
    }
    sqlFreeResult($result);

    // call parent implementation
    parent::__construct($row['Title'], $row['Html']);
  }
}

function pageCreate()
{
  global $environment;

  try
  {
    $path = $environment->getParam('path');
    if (empty($path))
    {
      $uri = $environment->getRequestUri();
      logDebug('Uri: ' . $uri);
      $path = strtok($uri, '?');
    }
    $path = ltrim($path, '/');
    // TODO: check path for invalid characters

    // check for language in the path
    $langid = 1; // default language is Czech
    $items = explode('/', $path);
    if (count($items) > 0)
    {
      $languages = [
        'cs' => '',
        'en' => ''
      ];
      $language = $items[0];
      if (array_key_exists($language, $languages))
      {
        //logDebug('Language path: ' . $language);

        // TODO: obtain identifier from the language
        array_splice($items, 0, 1);
      }
    }

    // obtain name of page 
    $count = count($items);
    if ($count > 0)
    {
      $conditions = [];
      $maxparams = ($count > 1) ? 1 : ($count - 1);
      for ($params = 0; $params <= $maxparams; ++$params)
      {
        // create page path without parameters
        $pathitems = $items;
        if ($params > 0)
        {
          array_splice($pathitems, -$params);
        }
        $path = implode('/', $pathitems);

        $condition = "sph.Path='" . sqlEscapeString($path) . "' AND sp.Parameters=" . $params;
        array_push($conditions, $condition);
      }
      $select = "SELECT sp.Name FROM SitePath sph LEFT OUTER JOIN SitePage sp ON sph.PageId=sp.Id " .
                "WHERE (sph.LanguageId=" . $langid . ") AND ((" . implode(') OR (', $conditions) . "))";
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      $pagename = empty($row) ? 'PageNotFound' : $row['Name'];
    }
    else
    {
      $pagename = 'PageHome';
    }

    // obtain page definition
    $select = "SELECT spg.Script, spg.Parameters, sph.Title, sph.Html FROM " .
              "SitePage spg LEFT OUTER JOIN SitePageHtml sph ON (spg.Id=sph.PageId AND sph.LanguageId=" . $langid . ") " .
              "WHERE spg.Name='" . $pagename . "'";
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
        $params = $row['Parameters'];
        $parameters = $items;
        array_splice($parameters, 0, -$params);

        $scriptpath = '../../content/' . $script;
        include_once($scriptpath);
      }
    }
  }
  catch(PageNotFoundException $exception)
  {
    // load unknown page
    $name = 'UnknownPage';
    $select = "SELECT sph.Title, sph.Html FROM SitePageHtml sph LEFT OUTER JOIN SitePage sp ON sph.PageId=sp.Id " .
              "WHERE sp.Name='" . $name . "' AND sph.LanguageId=" . sqlEscapeString($langid);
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
