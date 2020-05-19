<?php
include_once(__DIR__ . '/cron.php');
include_once(__DIR__ . '/../purchase.php');
include_once(__DIR__ . '/../mail.php');
include_once(__DIR__ . '/../notification.php');

class ScriptCronDaily extends ScriptCron
{
  public function invoke(): void
  {
    parent::invoke();

    logInformation('Starting daily cron actions...');

//  updateOSLabels();
//  updateSetupVersion();
    
    $this->cleanupActivities();
    $this->cleanupLogs();
    $this->cleanupSessions();
    $this->cleanupShopLists();
  
    $this->cancelOrders();
  
    $this->mailYesterdayIssues();
    $this->mailAccountingForms();
  
    logInformation('Daily cron actions successfully finished...');
  }

  private function cleanupActivities(): void
  {
    // delete processed older activities XML
    // TODO: take current time from the $environment
    $delete = sprintf("DELETE FROM ActivityXml WHERE (Received<'%s') AND (Processed=1)",
                      $this->weekAgoDateString);
    sqlExecute($delete);
  }

  private function cleanupLogs(): void
  {
    global $environment;

    sqlBeginTransaction();

    // delete debug logs older than 1 month
    $delete = sprintf("DELETE FROM Log WHERE (DATE(Timestamp) < '%s') AND (Severity <= 1)",
                      $this->monthAgoDateString);
    sqlExecute($delete);

    $delete = sprintf("DELETE FROM SiteRequestLog WHERE (DATE(Timestamp) < '%s') AND (Severity <= 1)",
                      $this->monthAgoDateString);
    sqlExecute($delete);

    // delete logs older than 1 year
    $delete = sprintf("DELETE FROM Log WHERE DATE(Timestamp) < '%s'",
                      $this->yearAgoDateString);
    sqlExecute($delete);

    $delete = sprintf("DELETE FROM SiteRequestLog WHERE DATE(Timestamp) < '%s'",
                      $this->yearAgoDateString);
    sqlExecute($delete);

    $delete = sprintf("DELETE FROM SiteRequest WHERE DATE(Timestamp) < '%s'",
                      $this->yearAgoDateString);
    sqlExecute($delete);

    // delete scripts' output older than 1 week
    $delete = sprintf("DELETE sro FROM SiteRequestOutput sro LEFT OUTER JOIN SiteRequest sr ON sro.RequestId=sr.Id " .
                      "WHERE (sr.Timestamp IS NULL) OR (DATE(sr.Timestamp) < '%s')",
                      $this->weekAgoDateString);
    sqlExecute($delete);

    sqlCommitTransaction();
  }

  private function cleanupSessions(): void
  {
    // delete session records
    $delete = sprintf("DELETE FROM AccountUserSession WHERE DATE(LastAccess) < '%s'",
                      $this->nowDateString);
    sqlExecute($delete);
  }

  private function cleanupShopLists(): void
  {
    sqlBeginTransaction();

    $delete = "DELETE FROM ShopList WHERE NOT Uuid IN (SELECT CartUuid FROM AccountUserSession)";
    sqlExecute($delete);

    // delete cart items of deleted sessions
    $delete = "DELETE FROM ShopListItem WHERE NOT ShopListUuid IN (SELECT Uuid FROM ShopList)";
    sqlExecute($delete);

    sqlCommitTransaction();
  }

  private function cancelOrders(): void
  {
    $select = sprintf("SELECT HEX(i.OrderUuid) AS OrderUuid " .
                      "FROM Invoice2 i LEFT OUTER JOIN Purchase p ON i.OrderUuid=p.Guid " .
                      "WHERE (i.Type=1) AND (p.Payed IS NULL) AND (p.Canceled IS NULL) AND (i.DueDate < '%s')",
                      $this->nowDateString);
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $orderUuid = $row['OrderUuid'];

      logInformation('Canceling ' . $orderUuid . ' purchase...');
      purchaseCancel($orderUuid, true);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
  }

  private function mailYesterdayIssues(): void
  {
    $issues = '';
    $sql = sprintf("SELECT * FROM Log WHERE (DATE(Timestamp)='%s') AND (Severity >= 3) ORDER BY Timestamp",
                   $this->yesterdayDateString);
    $this->appendIssues($sql, $issues);

    $sql = sprintf("SELECT Severity, Timestamp, Text FROM SiteRequestLog WHERE (DATE(Timestamp)='%s') AND (Severity >= 3) ORDER BY Id",
                   $this->yesterdayDateString);
    $this->appendIssues($sql, $issues);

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

  private function appendIssues($sql, &$issues): void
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

  private function mailAccountingForms(): void
  {
    $accountId = 1;

    $day = intval($this->now->format('d'));
    if ($day == 11)
    {
      $dateToHandle = $this->monthAgo;
      $year =  intval($dateToHandle->format('Y'));
      $month = intval($dateToHandle->format('m'));

      $attachments = [];

      # add summary report into the attachments
      $form = new FormSummaryReport($accountId, $year, $month);
      if ($form->getTotal() > 0.0)
      {
        $attachments['souhrnne-hlaseni.pdf'] = $form->generatePdf();
      }

      # add VAT forms into the attachments
      if (($month == 3) || ($month == 6) || ($month == 9) || ($month == 12))
      {
        $quarter = intval(($month - 1) / 3) + 1;

        # add control report into the attachments
        $form = new FormControlReport($accountId, $year, $quarter);
        $attachments['kontrolni-hlaseni.pdf'] = $form->generatePdf();

        # add VAT report into the attachments
        $form = new FormVatReport($accountId, $year, $quarter);
        $attachments['priznani-k-dph.pdf'] = $form->generatePdf();
      }

      if (count($attachments) > 0)
      {
        $to = [
          'svihalek@activitymon.com' => ''
        ];
        mailSendTemplate($to, 'accounting-forms', 1, [], $attachments);
      }
    }
  }
}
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
?>