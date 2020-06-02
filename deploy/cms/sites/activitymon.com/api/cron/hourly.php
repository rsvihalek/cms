<?php
include_once(__DIR__ . '/../../../../cron/hourly.php');

function scriptCreate()
{
  return new ScriptCronHourly();
}

scriptProcess();
?>