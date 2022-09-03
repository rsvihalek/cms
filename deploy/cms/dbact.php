<?php
/*
 *  ActivityMon database connection
 *
 *  (c) Copyright 2019 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/db.php');

class dbact extends dbconn
{
  public function __construct($activitydbid = 1) // TODO: replace by real account identifier when multiple activities databases will be available
  {
    global $environment;
  
    // obtain login name and password of the activities database
    $select = "SELECT Name, Password FROM ActivityDatabase WHERE Id=$activitydbid";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      logError('No login information');
      return;
    }

    // call parent implementation
    $database = $row['Name'];
    $password = $row['Password'];
    $dbCredentials = $environment->createDatabaseCredentials($database, $password);
    $this->createConnection($dbCredentials);
    
    if (!empty($this->dbconn))
    {
      logInformation("Activities database: $database");
    }
  }

  public function __destruct()
  {
    // destroy database connection
    if (isset($this->dbconn))
    {
      mysqli_close($this->dbconn);
    }
  }

  protected function guidExists($guid, $entity)
  {
    $select = "SELECT Guid FROM " . $entity . " WHERE Guid=UNHEX('" . $guid . "')";
    $result = $this->select($select);
    $row = $this->fetchAssoc($result);
    $this->freeResult($result);

    return !empty($row);
  }

/*  public function updateApplicationUsage($accountid)
  {
    $execute = "CALL updateApplicationUsage(" . $accountid . ")";
    $result = $this->execute($execute);
  }*/
}
?>