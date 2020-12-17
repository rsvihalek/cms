<?php
/*
 *  SQL helper functions
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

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
      return strval($value);
    }
  }
  return 'NULL';
//  return empty($value) ? "NULL" : $value;
}

function sqlNullString($string)
{
  return empty($string) ? "NULL" : ("'" . sqlEscapeString($string) . "'");
}

function sqlNullUuid($uuid)
{
  return empty($uuid) ? "NULL" : ("0x" . sqlEscapeString($uuid));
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
?>
