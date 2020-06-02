<?php
include_once(__DIR__ . '/../../../../cron/weekly.php');

function scriptCreate()
{
  return new ScriptCronWeekly();
}

scriptProcess();
?>