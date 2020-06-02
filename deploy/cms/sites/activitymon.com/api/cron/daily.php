<?php
include_once(__DIR__ . '/../../../../cron/daily.php');

function scriptCreate()
{
  return new ScriptCronDaily();
}

scriptProcess();
?>