<?php

// cloud.activitymon.com/v1/index.php
$scriptid = 20;
$loglevel = 0;

include_once(__DIR__ . '/../../../environment.php');
include_once(__DIR__ . '/processing.php');

scriptStart($scriptid);

// obtain posted data
$act = $environment->getParam('act');
$xml = $environment->getParam('distrib');

// store obtained data to be able to debug the distribution and processing
$insert = "INSERT INTO ActivityXml (RemoteAddrId, ActivationGuid, Xml) VALUES (" .
          actmonRemoteAddrId() . ", " .
          "UNHEX(REPLACE('" . $act . "', '-', '')), " .
          "'" . sqlEscapeString($xml) . "')";
sqlExecute($insert);
$xmlid = sqlInsertId();

// parse obtained data
$processed = processXml($act, $xml);

// mark obtained XML as processed
if ($processed)
{
  $update = "UPDATE ActivityXml SET Processed=1 WHERE Id=" . $xmlid;
  sqlExecute($update);
}

scriptStop();
?>
