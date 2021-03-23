<?php
/*
 *  Daily cron script
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../../../cron/daily.php');

function scriptCreate()
{
  return new ScriptCronDaily();
}

scriptProcess();
?>