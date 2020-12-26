<?php
/*
 *  Site map
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

class SiteMap
{
  private static $sitemap = null;

  private $map = [];

  private function __construct()
  {
  }

  public static function instance()
  {
    if (empty(self::$sitemap))
    {
        self::$sitemap = new SiteMap();
    }
    return self::$sitemap;
  }

  public function getUrl(string $site, string $content, $langid=null): string
  {
    $resource = $this->getSiteContentPath($site, $content, $langid);

    return "https://$site$resource";
  }

  public function getSiteContentPath(string $site, string $content, $langid=null): string
  {
    global $session;

    if (empty($content))
    {
      return '';
    }

    if (empty($langid))
    {
      $langid = $session['langid'];
    }

    $sitemap = $this->getSiteMap($site);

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

  private function getSiteMap($site)
  {
    global $environment;
    global $request;
    global $twig;
  
    // check for already loaded site map file
    $sitekey = $this->siteIndex($site);
    if (array_key_exists($sitekey, $this->map))
    {
      return $this->map[$sitekey];
    }

    // generate site map file if needed
    $sitefile = $environment->getPathCacheSites() . str_replace('.', '-', $sitekey) . '.php';
    if (!file_exists($sitefile))
    {
      $select = sprintf("SELECT ccp.Path, ccp.LanguageId, c.Name AS Content, l.Name AS Language " .
                        "FROM ContentCategoryPath ccp LEFT OUTER JOIN SiteFrontendCategory sfc ON ccp.CategoryId=sfc.CategoryId " .
                        "LEFT OUTER JOIN Content c ON ccp.ContentId=c.Id " .
                        "LEFT OUTER JOIN Language l ON ccp.LanguageId=l.Id " .
                        "LEFT OUTER JOIN Site s ON sfc.SiteId=s.Id " .
                        "WHERE s.Dns='%s' AND ccp.PathType=%d " .
                        "ORDER BY sfc.Priority ASC, Language ASC, Path ASC",
                        $sitekey,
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

    include_once($sitefile);
    $this->map[$sitekey] = $sitemap;

    return $this->map[$sitekey];
  }

  private function siteIndex(string $site): string
  {
    $index = strtolower($site);

    // check for 'www.' prefix
    if (substr($index, 0, 4) == 'www.')
    {
      return substr($index, 4);
    }

    return $index;
  }
}
?>