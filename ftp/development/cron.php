<?php
include_once 'actmon.php';
include_once 'sql.php';

/*function updateOSLabels()
{
  $select = 'SELECT osv.Id, os.Name AS OSName, osa.Name AS Architecture, osr.Name AS Role, Major, Minor, Build FROM ' .
            'OSVersion osv LEFT OUTER JOIN OS os ON osv.OSId=os.Id ' .
            'LEFT OUTER JOIN OSArchitecture osa ON osv.ArchitectureId=osa.Id ' .
            'LEFT OUTER JOIN OSRole osr ON osv.RoleId=osr.Id';
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  while (!empty($row))
  {
    // obtain operating system data
    $id = $row['Id'];
    $os = $row['OSName'];
    $architecture = $row['Architecture'];
    $role = $row['Role'];
    $major = $row['Major'];
    $minor = $row['Minor'];
    $build = $row['Build'];

    // create label for the operating system version
    $label = actmonOSLabel($os, $architecture, $role, $major, $minor, $build);

    $update = "UPDATE OSVersion SET Label='" . $label . "' WHERE Id=" . $id;
    sqlExecute($update);

    $row = sqlFetchRow($result);
  }
  sqlFreeResult($result);
}*/

/*function updateSetupVersion()
{
  $select = "SELECT Id, Label FROM SetupVersion";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  while (!empty($row))
  {
    $id = $row['Id'];
    $version = $row['Label'];

    $update = "UPDATE SetupVersion SET Serialized=" . actmonSerializeVersion($version) . " WHERE Id=" . $id;
    sqlExecute($update);

    $row = sqlFetchRow($result);
  }
  sqlFreeResult($result);
}*/

function cleanupActivities()
{
  // delete processed older activities XML
  $delete = "DELETE FROM ActivityXml WHERE (Received<DATE_SUB(CURDATE(), INTERVAL 7 DAY)) AND (Processed=1)";
  sqlExecute($delete);
}

function cleanupSessions()
{
  // delete session records
  $delete = "DELETE FROM AccountUserSession WHERE LastAccess < CURDATE()";
  sqlExecute($delete);

  // delete cart items of deleted sessions
  $delete = "DELETE FROM CartItem WHERE NOT UserSessionGuid IN (SELECT Guid FROM AccountUserSession)";
  sqlExecute($delete);
}

function cleanupLogs()
{
  $delete = "DELETE FROM Log WHERE (DATE(Timestamp) < DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AND (Severity = 0)";
  sqlExecute($delete);

  $delete = "DELETE FROM SiteRequestLog WHERE (DATE(Timestamp) < DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AND (Severity = 0)";
  sqlExecute($delete);

  $delete = "DELETE FROM ScriptRequestLog WHERE (DATE(Timestamp) < DATE_SUB(CURDATE(), INTERVAL 30 DAY)) AND (Severity = 0)";
  sqlExecute($delete);
}

function cron()
{
  logInformation('Starting cron actions...');

//  updateOSLabels();
//  updateSetupVersion();

  cleanupActivities();
  cleanupLogs();
  cleanupSessions();

  logInformation('Cron actions successfully finished...');
}
?>
