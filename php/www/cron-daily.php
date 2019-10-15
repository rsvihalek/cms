<?php

// account.activitymon.com/cron-daily.php
$scriptid = 15;

include_once '../db.php';
include_once '../cron.php';

scriptStart($scriptid);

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
  logError('No actions invoked, invalid key: ' . $key);
}

scriptStop();
?>
