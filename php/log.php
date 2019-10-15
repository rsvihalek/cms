<?php

function logEvent($severity, $text)
{
  global $environment;
  global $loglevel;
  if (empty($loglevel))
  {
    $loglevel = 0;
  }

  global $db;
  if ($severity >= $loglevel)
  {
    global $requestid;
    if (empty($requestid))
    {
      $insert = 'INSERT INTO Log (Script, RemoteAddr, Severity, Text) VALUES (' .
                '"' . $environment->getPhpSelf() . '", "' . $environment->getRemoteAddr() . '", ' . $severity . ', ' .
                '"' . mysqli_real_escape_string($db, $text) . '")';
    }
    else
    {
      $insert = 'INSERT INTO SiteRequestLog (RequestId, Severity, Text) VALUES (' .
                $requestid . ', ' .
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
