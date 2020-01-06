<?php
include_once(__DIR__ . '/../actmon.php');
include_once(__DIR__ . '/../sql.php');
include_once(__DIR__ . '/../purchase.php');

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
  // TODO: take current time from the $environment
  $delete = "DELETE FROM ActivityXml WHERE (Received<DATE_SUB(CURDATE(), INTERVAL 7 DAY)) AND (Processed=1)";
  sqlExecute($delete);
}

function cleanupSessions()
{
  // delete session records
  // TODO: take current time from the $environment
  $delete = "DELETE FROM AccountUserSession WHERE LastAccess < CURDATE()";
  sqlExecute($delete);

  // delete cart items of deleted sessions
  // TODO: take current time from the $environment
  $delete = "DELETE FROM CartItem WHERE NOT UserSessionGuid IN (SELECT Guid FROM AccountUserSession)";
  sqlExecute($delete);
}

function cleanupLogs()
{
  global $environment;

  $currentdate = $environment->getCurrentDateTime();
  $monthago = clone $currentdate;
  $monthago->sub(DateInterval::createFromDateString('30 day'));

  // delete debug logs older than 1 month
  $delete = "DELETE FROM Log WHERE (DATE(Timestamp) < '" . $monthago->format('Y-m-d') . "') AND (Severity <= 1)";
  sqlExecute($delete);

  $delete = "DELETE FROM SiteRequestLog WHERE (DATE(Timestamp) < '" . $monthago->format('Y-m-d') . "') AND (Severity <= 1)";
  sqlExecute($delete);

  $yearago = clone $currentdate;
  $yearago->sub(DateInterval::createFromDateString('1 year'));

  // delete logs older than 1 year
  $delete = "DELETE FROM Log WHERE DATE(Timestamp) < '" . $yearago->format('Y-m-d') . "'";
  sqlExecute($delete);

  $delete = "DELETE FROM SiteRequestLog WHERE DATE(Timestamp) < '" . $yearago->format('Y-m-d') . "'";
  sqlExecute($delete);

  $delete = "DELETE FROM SiteRequest WHERE DATE(Timestamp) < '" . $yearago->format('Y-m-d') . "'";
  sqlExecute($delete);
}

function cancelOrders()
{
  global $environment;

  $curdatetime = $environment->getCurrentDateTime();
  $select = "SELECT HEX(i.PurchaseGuid) AS PurchaseGuid " .
            "FROM Invoice i LEFT OUTER JOIN Purchase p ON i.PurchaseGuid=p.Guid " .
            "WHERE (i.Type=1) AND (p.Payed IS NULL) AND (p.Canceled IS NULL) AND (i.ExpireDate < '" . $curdatetime->format('Y-m-d') . "')";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  while (!empty($row))
  {
    $purchaseguid = $row['PurchaseGuid'];

    logInformation('Canceling ' . $purchaseguid . ' purchase...');
    purchaseCancel($purchaseguid, true);

    $row = sqlFetchRow($result);
  }
  sqlFreeResult($result);
}

function mailIssues()
{

}

function cron()
{
  logInformation('Starting cron actions...');

//  updateOSLabels();
//  updateSetupVersion();

  cleanupActivities();
  cleanupLogs();
  cleanupSessions();

  cancelOrders();

  mailIssues();

  logInformation('Cron actions successfully finished...');
}
?>
