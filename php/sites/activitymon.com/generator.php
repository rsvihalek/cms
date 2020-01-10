<?php

// account.activitymon.com/generator.php
$scriptid = 21;

include_once '../../frontend.php';
include_once '../../actkey.php';
include_once '../../session.php';

scriptStart($scriptid);

// handle session related stuff
sessionHandle();

$action = $environment->getParam('action');
$guid =   $environment->getParam('guid');

if ($action == 'actkey')
{
  $actkey = new actkey($guid);

  $content = $actkey->generatePdf();
  $filename = 'activation-key.pdf';
}

else if ($action == 'invoice')
{
  $select = "SELECT Id, Type, Pdf FROM Invoice WHERE Guid=UNHEX('" . $guid . "')";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  if (!empty($row))
  {
    $id =      $row['Id'];
    $type =    $row['Type'];
    $content = $row['Pdf'];
  }
  sqlFreeResult($result);

  // prepare name of the downloaded file
  if ($type == 2)
  {
    $filename = "faktura"; // TODO: make this string localizable
  }
  else
  {
    $filename = "proforma"; // TODO: make this string localizable
  }
  $filename .= "-";
  $filename .= $id;
  $filename .= ".pdf";
}

// set HTTP headers
header('Content-type: application/pdf');
header("content-disposition: attachment; filename=\"" . $filename . "\"");

echo($content);

scriptStop();
?>
