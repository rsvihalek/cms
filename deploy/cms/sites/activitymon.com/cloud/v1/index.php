<?php
/*
 *  Cloud script
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

$loglevel = 0;

include_once(__DIR__ . '/../../../../script.php');
include_once(__DIR__ . '/processing.php');

class CloudScript extends Script
{
  public function invoke()
  {
    global $environment;
    global $request;

    // obtain posted data
    $act = $environment->getParam('act');
    $xml = $environment->getParam('distrib');

    if (!empty($xml))
    {
      // store the file as the failed one
      $failedFile = sprintf('%s%d.xml', $environment->getPathActivitiesFailed(), $request['id']);
      $file = fopen($failedFile, 'wt');
      fwrite($file, $xml);
      fclose($file);

      // parse obtained data
      $processed = processXml($act, $xml);

      // mark obtained XML as processed
      if ($processed)
      {
        $successFile = sprintf('%s%d.xml', $environment->getPathActivitiesSuccess(), $request['id']);
        rename($failedFile, $successFile);
      }
    }
  }
}
function scriptCreate()
{
  return new CloudScript();
}

scriptProcess();
?>
