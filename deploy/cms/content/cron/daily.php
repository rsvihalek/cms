<?php
/*
 *  Daily cron task
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/cron.php');
include_once(__DIR__ . '/../../purchase.php');
include_once(__DIR__ . '/../../mail.php');
include_once(__DIR__ . '/../../notification.php');

class ScriptCronDaily extends ScriptCron
{
  public function invoke(): void
  {
    parent::invoke();

    logInformation('Starting daily cron actions...');

    $this->cleanupLogs();
    $this->cleanupShopLists();
  
    $this->notifyNotPayedOrders();
    $this->notifyActivationKeyUpdate();
    $this->notifyEndSubscriptions();
    $this->cancelOrders();
  
    $this->mailYesterdayIssues();
    $this->mailAccountingForms();
  
    logInformation('Daily cron actions successfully finished...');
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

    sqlCommitTransaction();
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

  private function notifyActivationKeyUpdate(): void
  {
    // near end of activation key update period
    $select = sprintf("SELECT HEX(ak.Guid) AS Uuid, au.Login AS Email, au.LanguageId, " .
                      "psi.EMAIL AS EmailShareIt, psi.LANGUAGE_ID " .
                      "FROM ActivationKey ak LEFT OUTER JOIN AccountUser au ON ak.AccountId=au.AccountId " .
                      "LEFT OUTER JOIN PurchaseShareIt psi ON ak.PurchaseGuid=psi.PurchaseGuid " .
                      "WHERE SUBDATE(ak.UpdateUntil, INTERVAL 14 DAY)='%s' AND NOT Blacklisted",
                      $this->nowDateString);
    $result = sqlSelect($select);

    while ($row = sqlFetchRow($result))
    {
      $uuid =       $row['Uuid'];
      $email =      $row['Email'];
      $languageid = $row['LanguageId'];

      if (empty($email))
      {
        $email = $row['EmailShareIt'];
      }
      if (empty($languageid))
      {
        $languageid = ($row['LANGUAGE_ID'] == 18) ? 1 : 2;
      }

      if (!empty($email))
      {
        logInformation("Notify near end of $uuid activation key update period...");

        $to = [
          $email => $email
        ];
        mailSendTemplate($to, 'MailEndActivationKeyNear', $languageid);
      }
    }
    sqlFreeResult($result);

    // just expired activation key update period
    $select = sprintf("SELECT HEX(ak.Guid) AS Uuid, au.Login AS Email, au.LanguageId, " .
                      "psi.EMAIL AS EmailShareIt, psi.LANGUAGE_ID " .
                      "FROM ActivationKey ak LEFT OUTER JOIN AccountUser au ON ak.AccountId=au.AccountId " .
                      "LEFT OUTER JOIN PurchaseShareIt psi ON ak.PurchaseGuid=psi.PurchaseGuid " .
                      "WHERE ak.UpdateUntil='%s' AND NOT Blacklisted",
                      $this->nowDateString);
    $result = sqlSelect($select);

    while ($row = sqlFetchRow($result))
    {
      $uuid =       $row['Uuid'];
      $email =      $row['Email'];
      $languageid = $row['LanguageId'];

      if (empty($email))
      {
        $email = $row['EmailShareIt'];
      }
      if (empty($languageid))
      {
        $languageid = ($row['LANGUAGE_ID'] == 18) ? 1 : 2;
      }

      if (!empty($email))
      {
        logInformation("Notify end of $uuid activation key update period...");

        $to = [
          $email => $email
        ];
        mailSendTemplate($to, 'MailEndActivationKey', $languageid);
      }
    }
    sqlFreeResult($result);
  }

  private function notifyEndSubscriptions(): void
  {
    // near end of subscription
    $select = sprintf("SELECT HEX(s.Guid) AS Uuid, au.Login AS Email, au.LanguageId " .
                      "FROM Subscription s LEFT OUTER JOIN AccountUser au ON s.AccountId=au.AccountId " .
                      "WHERE SUBDATE(s.ValidUntil, INTERVAL 14 DAY)='%s'",
                      $this->nowDateString);
    $result = sqlSelect($select);

    while ($row = sqlFetchRow($result))
    {
      $uuid =       $row['Uuid'];
      $email =      $row['Email'];
      $languageid = $row['LanguageId'];

      logInformation("Notify near end of $uuid subscription...");

      $to = [
        $email => $email
      ];
      mailSendTemplate($to, 'MailEndSubscriptionNear', $languageid);
    }
    sqlFreeResult($result);

    // just expired subscription
    $select = sprintf("SELECT HEX(s.Guid) AS Uuid, au.Login AS Email, au.LanguageId " .
                      "FROM Subscription s LEFT OUTER JOIN AccountUser au ON s.AccountId=au.AccountId " .
                      "WHERE ADDDATE(s.ValidUntil, INTERVAL 1 DAY)='%s'",
                      $this->nowDateString);
    $result = sqlSelect($select);

    while ($row = sqlFetchRow($result))
    {
      $uuid =       $row['Uuid'];
      $email =      $row['Email'];
      $languageid = $row['LanguageId'];

      logInformation("Notify end of $uuid subscription...");

      $to = [
        $email => $email
      ];
      mailSendTemplate($to, 'MailEndSubscription', $languageid);
    }
    sqlFreeResult($result);
  }

  private function notifyNotPayedOrders(): void
  {
    $select = sprintf("SELECT HEX(i.OrderUuid) AS OrderUuid " .
                      "FROM Invoice i LEFT OUTER JOIN Purchase p ON i.OrderUuid=p.Guid " .
                      "WHERE (i.Type=1) AND (p.Payed IS NULL) AND (p.Canceled IS NULL) AND (DATE(p.Timestamp) = '%s')",
                      $this->weekAgoDateString);
    $result = sqlSelect($select);

    while ($row = sqlFetchRow($result))
    {
      $orderUuid = $row['OrderUuid'];

      logInformation("Notify not payed $orderUuid order...");
      purchaseNotifyNotPayed($orderUuid);
    }
    sqlFreeResult($result);
  }

  private function cancelOrders(): void
  {
    $select = sprintf("SELECT HEX(i.OrderUuid) AS OrderUuid " .
                      "FROM Invoice i LEFT OUTER JOIN Purchase p ON i.OrderUuid=p.Guid " .
                      "WHERE (i.Type=1) AND (p.Payed IS NULL) AND (p.Canceled IS NULL) AND (i.DueDate < '%s')",
                      $this->nowDateString);
    $result = sqlSelect($select);

    while ($row = sqlFetchRow($result))
    {
      $orderUuid = $row['OrderUuid'];

      logInformation("Canceling $orderUuid order...");
      purchaseCancel($orderUuid, true);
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
      $form = formSummaryReport($accountId, $year, $month);
      if ($form->getTotal() > 0.0)
      {
        $attachments[$form->getPdfName()] = $form->getPdf();
      }

      # add annual forms into attachments
      if ($month == 1)
      {
        $reportYear = $year - 1;

        # add social report into the attachments
        $form = formSocialReport($accountId, $reportYear);
        $attachments[$form->getPdfName()] = $form->getPdf();

        # add health report into the attachments
        $form = formHealthReport($accountId, $reportYear);
        $attachments[$form->getPdfName()] = $form->getPdf();

        # add income tax report into the attachments
        $form = formIncomeReport($accountId, $reportYear);
        $attachments[$form->getPdfName()] = $form->getPdf();

        # add annual report into the attachments
        $form = formAnnualReport($accountId, $reportYear);
        $attachments[$form->getPdfName()] = $form->getPdf();
      }

      # add VAT forms into the attachments
      else if (($month == 3) || ($month == 6) || ($month == 9) || ($month == 12))
      {
        $quarter = intval(($month - 1) / 3) + 1;

        # add control report into the attachments
        $form = formControlReport($accountId, $year, $quarter);
        $attachments[$form->getPdfName()] = $form->getPdf();

        # add VAT report into the attachments
        $form = formVatReport($accountId, $year, $quarter);
        $attachments[$form->getPdfName()] = $form->getPdf();
      }

      if (count($attachments) > 0)
      {
        $to = [
          'svihalek@activitymon.com' => ''
        ];
        mailSendTemplate($to, 'MailAccountingForms', 1, [], $attachments);
      }
    }
  }
}
$page = new ScriptCronDaily();
?>