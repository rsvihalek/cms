<?php
/*
 *  Weekly cron script
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../../../cron/weekly.php');

function scriptCreate()
{
  return new ScriptCronWeekly();
}

scriptProcess();
?>