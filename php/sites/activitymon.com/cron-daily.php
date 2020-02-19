<?php
include_once(__DIR__ . '/../../script.php');
include_once(__DIR__ . '/../../cron/daily.php');

class CronScript extends Script
{
  public function invoke()
  {
    global $environment;
    
    // validate passed key
    $key = $environment->getParam('key');
    $cronkey = actmonGetProperty('CronKey');
    if ($key == $cronkey)
    {
      // invoke cleanup actions
      cron();
    }
    else
    {
      logWarning('No actions invoked, invalid key: ' . $key);
      $environment->exitScript(400);
    }
  }
}
function scriptCreate()
{
  return new CronScript();
}

scriptProcess();
?>
