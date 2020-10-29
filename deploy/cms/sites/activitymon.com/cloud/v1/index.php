<?php
$loglevel = 0;

include_once(__DIR__ . '/../../../../script.php');
include_once(__DIR__ . '/processing.php');

class CloudScript extends Script
{
  public function invoke()
  {
    global $environment;
    global $requestid;

    // obtain posted data
    $act = $environment->getParam('act');
    $xml = $environment->getParam('distrib');

    if (!empty($xml))
    {
      // store the file as the failed one
      $failedFile = sprintf('%s%d.xml', $environment->getPathActivitiesFailed(), $requestid);
      $file = fopen($failedFile, 'wt');
      fwrite($file, $xml);
      fclose($file);

      // parse obtained data
      $processed = processXml($act, $xml);

      // mark obtained XML as processed
      if ($processed)
      {
        $successFile = sprintf('%s%d.xml', $environment->getPathActivitiesSuccess(), $requestid);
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
