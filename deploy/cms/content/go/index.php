<?php
/*
 *  Redirect script
 *
 *  (c) Copyright 2018 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../scriptoutput.php');

class RedirectScript extends ScriptOutput
{
  public function __construct()
  {
    parent::__construct();
  }

  public function invoke()
  {
    global $environment;
    
    // load redirect data from the query string
    $to =     $environment->getParam('to');
    $lang =   $environment->getParam('lang');
    $src =    $environment->getParam('src');
    $os =     $environment->getParam('os');
    $appver = $environment->getParam('appver');
    $guid =   $environment->getParam('guid');
    $cn =     $environment->getParam('cn');
    $akh =    $environment->getParam('akh');

    if (empty($to) && empty($lang))
    {
      $environment->exitScript(400);
    }

    // obtain language identifier, default is English
    $langid = 2;
    if (!empty($lang))
    {
      $select = sprintf("SELECT l.Id, l.AliasId, al.Name AS AliasName " .
                        "FROM Language l LEFT OUTER JOIN Language al ON l.AliasId=al.Id " .
                        "WHERE l.Name='%s'",
                        sqlEscapeString($lang));
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if ($row)
      {
        $aliasid = $row['AliasId'];
        if (empty($aliasid))
        {
          $langid = $row['Id'];
        }
        else
        {
          $langid = $aliasid;
          $lang = $row['AliasName'];
        }
      }
    }

    try
    {
      $uri = "/$lang/to/$to";
      $https = $environment->isHttps();
      $script = scriptByUri($uri, $https);

      $script->invoke();
      $this->appendToOutput($script->getOutput());
    }
    catch(PageNotFoundException $exception)
    {
      $url = "https://www.activitymon.com";

      $args = [
        'url' => $url
      ];
      $this->renderTemplateToOutput('go.html.twig', $args);
    }
  }
}
$page = new RedirectScript();
?>