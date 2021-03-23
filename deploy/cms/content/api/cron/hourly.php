<?php
/*
 *  Hourly cron script
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../../../cron/hourly.php');

function scriptCreate()
{
  return new ScriptCronHourly();
}

scriptProcess();
?>