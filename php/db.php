<?php
include_once(__DIR__ . '/environment.php');

include_once(__DIR__ . '/actmon.php');
include_once(__DIR__ . '/constants.php');

class dbconn
{
  protected $dbconn = null;

  public function __construct($login, $password)
  {
    $this->createConnection($login, $password);
  }

  public function __destruct()
  {
    // destroy database connection
    if (isset($this->dbconn))
    {
      mysqli_close($this->dbconn);
    }
  }

  protected function createConnection($dbcredentials)
  {
    // create database connection
    $this->dbconn = mysqli_connect($dbcredentials['host'],
                                   $dbcredentials['user'], $dbcredentials['password'],
                                   $dbcredentials['database']);
    if (empty($this->dbconn))
    {
      logError('Unable to create database connection');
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
    $error = 'Error (' . mysqli_errno($this->dbconn) . "): " . mysqli_error($this->dbconn);
    logCritical('SQL statement execution failed: ' . $sql);
    logCritical($error);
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
