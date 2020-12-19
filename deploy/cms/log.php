<?php
/*
 *  Logging implementation
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

function logEvent($severity, $text)
{
  global $db;
  global $environment;
  global $request;

  $loglevel = empty($request) ? $environment->getLogLevel() : $environment->getLogLevelRequest();
  if ($severity >= $loglevel)
  {
    $currentDateTime = $environment->getCurrentDateTime();
    $timestamp = $currentDateTime->format('Y-m-d H:i:s');

    if (empty($request))
    {
      $insert = 'INSERT INTO Log (Timestamp, Resource, RemoteAddr, Severity, Text) VALUES (' .
                '"' . $timestamp . '", ' .
                '"' . mysqli_real_escape_string($db, $environment->getRequestUri()) . '", ' .
                '"' . $environment->getRemoteAddr() . '", ' . $severity . ', ' .
                '"' . mysqli_real_escape_string($db, $text) . '")';
    }
    else
    {
      $insert = 'INSERT INTO SiteRequestLog (Timestamp, RequestId, Severity, Text) VALUES (' .
                '"' . $timestamp . '", ' .
                $request['id'] . ', ' .
                $severity . ', ' .
                '"' . mysqli_real_escape_string($db, $text) . '")';
    }
    mysqli_query($db, $insert);
  }
}

function logDebug2($debug)
{
  logEvent(0, $debug);
}

function logDebug($debug)
{
  logEvent(1, $debug);
}

function logInformation($info)
{
  logEvent(2, $info);
}

function logWarning($warn)
{
  logEvent(3, $warn);
}

function logError($error)
{
  logEvent(4, $error);
}

function logCritical($critical)
{
  logEvent(5, $critical);
}
?>
