<?php

include_once(__DIR__ . '/log.php');

function sqlConnect()
{
  global $dbcredentials;
  global $environment;

  // create connection
  $connection = mysqli_connect($dbcredentials['host'],
                               $dbcredentials['user'], $dbcredentials['password'],
                               $dbcredentials['database']);
  if (empty($connection))
  {
    echo('no db connection');
    $environment->exitScript(500);
  }

  $GLOBALS['db'] = $connection;
}

function sqlClose()
{
  global $db;
  mysqli_close($db);
}

function sqlConnection()
{
  global $db;
  return $db;
}

function sqlEscapeString($str)
{
  return mysqli_real_escape_string(sqlConnection(), $str);
}

function sqlFailed($sql)
{
  global $environment;
  
  $error = 'Error (' . mysqli_errno(sqlConnection()) . "): " . mysqli_error(sqlConnection());
  logCritical('SQL statement execution failed: ' . $sql);
  logCritical($error);
  $environment->exitScript(500);
}

function sqlExecute($sql)
{
  logDebug2($sql);
  $result = mysqli_query(sqlConnection(), $sql);
  if (!$result)
  {
    sqlFailed($sql);
  }

  // unusable: When using UPDATE, MySQL will not update columns where the new value is the same as the old value.
//  return mysqli_affected_rows(sqlConnection());
}

function sqlInsertId()
{
  return mysqli_insert_id(sqlConnection());
}

function sqlSelect($select)
{
  logDebug2($select);
  $result = mysqli_query(sqlConnection(), $select);
  if (empty($result))
  {
    sqlFailed($select);
  }

  return $result;
}

function sqlFreeResult($result)
{
  mysqli_free_result($result);
}

function sqlSelectColumn($select, $column)
{
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  $count = $row[$column];
  sqlFreeResult($result);

  return $count;
}

function sqlSelectCount($select)
{
  return sqlSelectColumn($select, 'Count');
}

function sqlSelectId($select)
{
  return sqlSelectColumn($select, 'Id');
}

function sqlFetchRow($result)
{
  return mysqli_fetch_assoc($result);
}

function sqlNull($value)
{
  if (isset($value))
  {
    if ($value != '')
    {
      return $value;
    }
  }
  return 'NULL';
//  return empty($value) ? "NULL" : $value;
}

function sqlNullString($string)
{
  return empty($string) ? "NULL" : ("'" . sqlEscapeString($string) . "'");
}

function sqlBeginTransaction()
{
  $sql = "START TRANSACTION";
  sqlExecute($sql);
}

function sqlCommitTransaction()
{
  $sql = "COMMIT";
  sqlExecute($sql);
}

function sqlRollbackTransaction()
{
  $sql = "ROLLBACK";
  sqlExecute($sql);
}

function scriptStart()
{
  global $site;
  global $db;
  global $environment;

  // create database connection
  if (empty($db))
  {
    sqlConnect();
  }

  if (empty($site))
  {
    $host = strtolower($environment->getHttpHost());
    if (substr($host, 0, 4) == 'www.')
    {
      $host = substr($host, 4);
    }

    $select = "SELECT HEX(s.Hash) AS Hash, sf.Label, sf.GoogleAnalyticsId FROM SiteFrontend sf " .
              "LEFT OUTER JOIN Site s ON sf.SiteHash=s.Hash " .
              "WHERE s.Dns='" . sqlEscapeString($host) . "'";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      logCritical("Unknown site: " . $host);
//      $insert = "INSERT INTO ";
      $environment->exitScript(500);
    }
    else
    {
      $site['id'] =    $row['Hash'];
      $site['label'] = $row['Label'];
      $site['gaid'] =  $row['GoogleAnalyticsId'];
    }
  }

  global $requestid;
  if (empty($requestid))
  {
    $schemeid = $environment->isHttps() ? 1 : 0;

    // obtain method
    $method = $environment->getRequestMethod();
    switch ($method) {
    case 'GET':  $methodid = 0; break;
    case 'POST': $methodid = 1; break;
    case 'PUT':  $methodid = 2; break;
    }

    // obtain id of the user-agent
    $useragent = $environment->getHttpUserAgent();
    if (!empty($useragent))
    {
      $useragentesc = sqlEscapeString($useragent);
      $select = "SELECT Id, Bot FROM UserAgent WHERE Name='" . $useragentesc . "'";
      $result = sqlSelect($select, sqlConnection());

      $row = sqlFetchRow($result);
      if (empty($row))
      {
        // TODO: send e-mail for new user agent?
        logInformation('New UserAgent found: ' . $useragent);

        $insert = "INSERT INTO UserAgent (Name) VALUES ('" . $useragentesc . "')";
        sqlExecute($insert);
        $useragentid = sqlInsertId();
        $bot = 0;
      }
      else
      {
        $useragentid = $row['Id'];
        $bot = $row['Bot'];
      }
      sqlFreeResult($result);
    }

    // create script request record
    $insert = "INSERT INTO SiteRequest (RemoteAddrId, MethodId, SchemeId, SiteHash, Resource, UserAgentId, QueryString, Post, " .
              "Cookies) VALUES(" .
              actmonRemoteAddrId() . ", " .
              $methodid . ", " .
              $schemeid . ", " .
              "UNHEX('" . $site['id'] . "'), " .
              "'" . $environment->getPhpSelf() . "', " .
              sqlNull($useragentid) . ", " .
              sqlNullString($environment->getQueryString()) . ", " .
              sqlNullString(sqlEscapeString($environment->getPostData())) . ", " .
              sqlNullString(sqlEscapeString($environment->getCookies())) . ")";
    mysqli_query(sqlConnection(), $insert);
//    sqlExecute($insert);

    $requestid = sqlInsertId();
    $GLOBALS['requestbot'] = $bot;
  }
}

function scriptStop()
{
  sqlClose();
}
?>
