<?php
/*
 *  Database connection encapsulation
 *
 *  (c) Copyright 2019 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/actmon.php');
include_once(__DIR__ . '/constants.php');

class dbconn
{
  protected $dbconn = null;

  public function __construct(string $database, string $password)
  {
    global $environment;

    $dbCredentials = $environment->createDatabaseCredentials($database, $password);
    $this->createConnection($dbCredentials);
  }

  public function __destruct()
  {
    // destroy database connection
    if (isset($this->dbconn))
    {
      mysqli_close($this->dbconn);
    }
  }

  public function isValid(): bool
  {
    return $this->dbconn != null;
  }

  protected function createConnection($dbcredentials)
  {
    $host =     $dbcredentials['host'];
    $user =     $dbcredentials['user'];
    $password = $dbcredentials['password'];
    $database = $dbcredentials['database'];

    // create database connection
    $this->dbconn = mysqli_connect($host, $user, $password, $database);
    if (!$this->dbconn)
    {
      logError("Unable to create database connection (host=$host, user=$user, password=$password, database=$database)");
      return;
    }

    // select database
/*    if (!mysqli_select_db($this->dbconn, $login))
    {
      logError("Unable to select " . $login . " database");
      return;
    }*/
  }

  /*
   *  helper functions
   */
  public function escapeString($string)
  {
    return mysqli_real_escape_string($this->dbconn, $string);
  }

  protected function dumpError($sql)
  {
    $errno = mysqli_errno($this->dbconn);
    $error = mysqli_error($this->dbconn);

    logCritical("SQL statement execution failed: $sql");
    logCritical("Error ($errno): $error");
  }

  protected function errorHandler($sql)
  {
    $this->dumpError($sql);
  }

  /*
   *  SQL functions
   */
  public function select($sql)
  {
    logDebug2($sql);
    $result = mysqli_query($this->dbconn, $sql);
    if (empty($result))
    {
      $this->errorHandler($sql);
    }
    return $result;
  }

  public function execute ($sql)
  {
    logDebug2($sql);
    $result = mysqli_query($this->dbconn, $sql);
    if (empty($result))
    {
      $this->errorHandler($sql);
    }
    return $result;
  }

  public function fetchRow($result)
  {
    if (empty($result))
    {
      logError("mysqli_fetch_assoc: empty result");
    }
    return mysqli_fetch_assoc($result);
  }

  public function freeResult($result)
  {
    if (empty($result))
    {
      logError("mysqli_free_result: empty result");
    }
    mysqli_free_result($result);
  }

  public function insertId()
  {
    return mysqli_insert_id($this->dbconn);
  }

  /*
   *  transaction support
   */
  public function beginTransaction()
  {
    $sql = "START TRANSACTION";
    $this->execute($sql);
  }

  public function commitTransaction()
  {
    $sql = "COMMIT";
    $this->execute($sql);
  }

  public function rollbackTransaction()
  {
    $sql = "ROLLBACK";
    $this->execute($sql);
  }
}
?>
