<?php
include_once(__DIR__ . '/../../db.php');
include_once(__DIR__ . '/../../cron/daily.php');

scriptStart();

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

scriptStop();
?>
