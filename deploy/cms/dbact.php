<?php
include_once 'db.php';

class dbact extends dbconn
{
  public function __construct($activitydbid = 1) // TODO: replace by real account identifier when multiple activities databases will be available
  {
    // obtain login name and password of the activities database
    $select = "SELECT Name, Password FROM ActivityDatabase WHERE Id=" . $activitydbid;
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
    parent::__construct($database, $password);

    if (!empty($this->dbconn))
    {
      logInformation("Activities database: " . $database);
    }
  }

  protected function guidExists($guid, $entity)
  {
    $select = "SELECT Guid FROM " . $entity . " WHERE Guid=UNHEX('" . $guid . "')";
    $result = $this->select($select);
    $row = $this->fetchRow($result);
    $this->freeResult($result);

    return !empty($row);
  }

  public function updateApplicationUsage($accountid)
  {
    $execute = "CALL updateApplicationUsage(" . $accountid . ")";
    $result = $this->execute($execute);
/*    if (!empty($result))
    {
      $row = $this->fetchRow($result);
      $this->freeResult($result);
    }*/
  }
}
?>
