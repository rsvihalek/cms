<?php
/*
 *  Redirect script
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include(__DIR__ . '/../../../script.php');

class RedirectScript extends Script
{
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

    // TODO: create database based support for destination aliases
    if ($to == "help")
    {
      $to = "support";
    }

    // obtain language identifier, default is English
    $langid = 2;
    if (!empty($lang))
    {
      $select = sprintf("SELECT Id, AliasId FROM Language " .
                        "WHERE (Name='%s')",
                        sqlEscapeString($lang));
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        $aliasid = $row['AliasId'];
        $langid = empty($aliasid) ? $row['Id'] : $aliasid;
      }
      sqlFreeResult($result);
    }

    // obtain destination URL, www.ActivityMon.com is the default
    $url = "https://www.activitymon.com";
    if (!empty($to))
    {
      // obtain destination id
      $select = "SELECT Id, AliasId FROM RedirectDestination WHERE Name='" . sqlEscapeString($to) . "'";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        $destinationid = $row['AliasId'];
        if (empty($destinationid))
        {
          $destinationid = $row['Id'];
        }
      }
      sqlFreeResult($result);

      if (!empty($destinationid))
      {
        // obtain destination URL
        $select = "SELECT Url FROM Redirect WHERE (DestinationId=" . $destinationid . ") AND (LanguageId=" . $langid . ")";
        $result = sqlSelect($select);

        $row = sqlFetchRow($result);
        if (!empty($row))
        {
          $url = $row['Url'];
        }
        sqlFreeResult($result);
      }
    }

    logInformation('Redirect ' . $to . '/' . $lang . ' request successfully handled: ' . $url);

    $args = [
      'url' => $url
    ];
    $this->renderTemplateToOutput('go.html.twig', $args);
  }
}
function scriptCreate()
{
  return new RedirectScript();
}

scriptProcess();
?>
