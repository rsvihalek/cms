<?php
include_once(__DIR__ . '/../actmon.php');
include_once(__DIR__ . '/../sql.php');
include_once(__DIR__ . '/../purchase.php');
include_once(__DIR__ . '/../notification.php');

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

function cleanupScriptsOutput()
{
  global $environment;

  $currentdate = $environment->getCurrentDateTime();
  $weekago = clone $currentdate;
  $weekago->sub(DateInterval::createFromDateString('7 day'));

  // delete scripts' output older than 1 week
  // TODO: implement this
  $delete = "DELETE FROM ScriptRequestOutput WHERE (DATE(Timestamp) < '" . $weekago->format('Y-m-d') . "') AND (Severity <= 1)";
  #sqlExecute($delete);
}

function cleanupLogs()
{
  global $environment;

  $currentdate = $environment->getCurrentDateTime();
  $monthago = clone $currentdate;
  $monthago->sub(DateInterval::createFromDateString('1 month'));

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

function appendIssues($sql, &$issues)
{
  $result = sqlSelect($sql);
  $row = sqlFetchRow($result);
  if (!empty($row))
  {
    // generate table header
    $issues .= "<table>\n";
    // TODO: generate header row

    // generate issues as table
    do {
      $issues .= "<tr>";
      foreach ($row as $name => $value)
      {
        $issues .= "<td>";
        $issues .= $value;
        $issues .= "</td>";
      }
      $issues .= "</tr>\n";

      $row = sqlFetchRow($result);
    } while (!empty($row));
    sqlFreeResult($result);

    // generate end of table
    $issues .= "</table>\n";
  }
}

function mailIssues()
{
  global $environment;

  $issues = '';

  $yesterday = $environment->getCurrentDateTime();
  $yesterday->sub(DateInterval::createFromDateString('1 day'));

  $sql = "SELECT * FROM Log WHERE (DATE(Timestamp) = '" . $yesterday->format('Y-m-d') . "') AND (Severity >= 3) ORDER BY Timestamp";
  appendIssues($sql, $issues);

  $sql = "SELECT Severity, Timestamp, Text FROM SiteRequestLog WHERE (DATE(Timestamp) = '" . $yesterday->format('Y-m-d') . "') AND (Severity >= 3) ORDER BY Id";
  appendIssues($sql, $issues);

  // send e-mail when issued were found
  if (!empty($issues))
  {
    $mail = "<!DOCTYPE html>\n" .
            "<html>\n" .
            "<head><meta http-equiv=\"Content-Type\" content=\"text/html; charset=utf-8\" /></head>\n" .
            "<body>\n" .
            $issues .
            "</body>\n" .
            "</html>\n";
     notificationMail('Cron: issues found', $mail);
  }
}

function cron()
{
  logInformation('Starting cron actions...');

//  updateOSLabels();
//  updateSetupVersion();

  cleanupActivities();
  cleanupLogs();
  cleanupScriptsOutput();
  cleanupSessions();

  cancelOrders();

  mailIssues();

  logInformation('Cron actions successfully finished...');
}
?>
