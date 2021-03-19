<?php
/*
 *  Purchase encapsulation
 *
 *  (c) Copyright 2018 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/invoice.php');
include_once(__DIR__ . '/mail.php');
include_once(__DIR__ . '/actkey.php');
include_once(__DIR__ . '/sequence.php');
include_once(__DIR__ . '/accounting/FormFactory.php');

function purchasePayed($purchaseguid)
{
  global $environment;
  global $session;

  sqlBeginTransaction();

  // obtain purchase information
  $select = "SELECT Payed FROM Purchase WHERE Guid=UNHEX('" . $purchaseguid . "')";
  //$select = "SELECT Payed, SourceId FROM Purchase WHERE Guid=UNHEX('" . $purchaseguid . "')";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);
  if (empty($row))
  {
    sqlRollbackTransaction();
    logWarning('Purchase ' . $purchaseguid . ' not found');
    return;
  }
  $payed = $row['Payed'];
  //$sourceid = $row['SourceId'];

  // do nothing for already payed purchases
  if ($payed)
  {
    sqlRollbackTransaction();
    logWarning('Purchase ' . $purchaseguid . ' already marked as payed');
    return;
  }

  $to = [];
  $attachments = [];
  $params = [];

  // obtain proforma invoice guid
  $select = "SELECT HEX(Uuid) AS Uuid FROM Invoice " .
            "WHERE OrderUuid=UNHEX('" . $purchaseguid . "') AND Type=1";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  if (!empty($row))
  {
    $proformaguid = $row['Uuid'];

    $invoiceSequence = new SequenceInvoice();
    $invoiceId = $invoiceSequence->getCurrentAndIncrement();

    // invalidate affacted forms
    $invoiceguid = $environment->generateUuid();
    $currentdatetime = $environment->getCurrentDateTime();
    $currentDate = $currentdatetime->format('Y-m-d');
    formInvalidate($currentDate);

    // create invoice record
    $insert = "INSERT INTO Invoice (Uuid, OrderUuid, Id, VariableSymbol, Type, Payed, LanguageId, Accounted, IssueDate, " .
              "VatDate, DueDate, SubjectAccountUuid, CounterpartyUuid) " .
              "SELECT 0x" . $invoiceguid . ", OrderUuid, '" . $invoiceId . "', VariableSymbol, 2, 1, LanguageId, " .
              "'" . $currentDate . "', " .
              "'" . $currentDate . "', " .
              "'" . $currentDate . "', " .
              "'" . $currentDate . "', " .
              "SubjectAccountUuid, CounterpartyUuid " .
              "FROM Invoice " .
              "WHERE Uuid=0x" . $proformaguid;
    sqlExecute($insert);

    // create invoice record items from the proforma ones
    $insert = "INSERT INTO InvoiceItem (InvoiceUuid, Label, Quantity, Price, Vat) " .
              "SELECT UNHEX('" . $invoiceguid . "'), Label, Quantity, Price, Vat FROM InvoiceItem " .
              "WHERE InvoiceUuid=UNHEX('" . $proformaguid . "') ORDER BY Id ASC";
    sqlExecute($insert);

    $invoicepdf = new invoice($invoiceguid);
    $email = $invoicepdf->receiver['Email'];
    $to[$email] = $invoicepdf->receiver['FirstName'] . " " . $invoicepdf->receiver['LastName'];
    $params['email'] = $email;
    $params['symbol'] = $invoicepdf->variablesymbol;
    $params['price'] = frontendMoney($invoicepdf->pricetotalvat);

    // generate invoice PDF
    $pdf = $invoicepdf->updatePdf();
    $attachments[$pdf['name']] = $pdf['content'];
  }

  // process purchase items
  $select = "SELECT pur.AccountId, pi.Quantity, ps.Subscription, ps.Months, p.Type FROM " .
            "PurchaseItem pi LEFT OUTER JOIN Purchase pur ON pi.PurchaseGuid=pur.Guid " .
            "LEFT OUTER JOIN ProductShop ps ON pi.ProductShopGuid=ps.Guid " .
            "LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
            "WHERE PurchaseGuid=UNHEX('" . $purchaseguid . "')";
  $result = sqlSelect($select);

  $actkey = 1;
  while ($row = sqlFetchRow($result))
  {
    // obtain purchase item information
    $accountid =    $row['AccountId'];
    $quantity =     $row['Quantity'];
    $subscription = $row['Subscription'];
    $months =       $row['Months'];
    $type =         $row['Type'];

    // create purchase product
    if ($subscription)
    {
      $validuntil = $environment->getCurrentDateTime();
      $validuntil->add(DateInterval::createFromDateString($months . ' month'));

      $subscriptionguid = $environment->generateUuid();
      $insert = "INSERT INTO Subscription (Guid, PurchaseGuid, Licenses, AccountId, ValidUntil) VALUES (" .
                "UNHEX('" . $subscriptionguid . "'), " .
                "UNHEX('" . $purchaseguid . "'), " .
                $quantity . ", " .
                $accountid . ", " .
                "'" . $validuntil->format('Y-m-d') . "')";
      sqlExecute($insert);
    }
    else
    {
      $activationkeyguid = $environment->generateUuid();

      // find appropriate activation key
      $select = "SELECT Id, Full, CustomerNo, Hash, ValidUntil, UpdateUntil FROM ShopActivationKey " .
                "WHERE Type='" . $type . "' AND Licenses=" . $quantity . " " .
                "ORDER BY CustomerNo ASC " .
                "LIMIT 1";
      $keyresult = sqlSelect($select);

      $keyrow = sqlFetchRow($keyresult);
      if (empty($keyrow))
      {
        sqlRollbackTransaction();
        logError('No activation key is available for purchase for product '. $type . ' and ' . $quantity . 'licenses');
        $environment->exitScript(400);
      }

      // obtain activation key details
      $keyid =       $keyrow['Id'];
      $key =         $keyrow['Full'];
      $customerno =  $keyrow['CustomerNo'];
      $hash =        $keyrow['Hash'];
      $validuntil =  $keyrow['ValidUntil'];
      $updateuntil = $keyrow['UpdateUntil'];
      logDebug('Suitable activation key for ' . $type . ' product found: ' . $keyid . ', ' . $key);
      sqlFreeResult($keyresult);

      // store purchased activation key
      $insert = "INSERT INTO ActivationKey (Guid, Full, Type, CustomerNo, Licenses, Hash, ValidUntil, UpdateUntil, AccountId, " .
                "PurchaseGuid) VALUES(" .
                "UNHEX('" . $activationkeyguid . "'), " .
                "'" . $key . "', " .
                "'" . $type . "', " .
                $customerno . ", " .
                $quantity . ", " .
                sqlNull($hash) . ", " .
                sqlNullString($validuntil) . ", " .
                sqlNullString($updateuntil) . ", " .
                $accountid . ", " .
                "UNHEX('" . $purchaseguid . "'))";
      sqlExecute($insert);

      // delete activation key from the shop
      $delete = "DELETE FROM ShopActivationKey WHERE Id=" . $keyid;
      sqlExecute($delete);

      // generate activation key card
      $actkeypdf = new actkey($activationkeyguid);
      $attachments['aktivacni-klic-' . $actkey . '.pdf'] = $actkeypdf->generatePdf(); // TODO: make the file name localizable
      $actkey += 1;
    }
  }
  sqlFreeResult($result);

  $paymentdate = $environment->getCurrentDateTime();
  $update = "UPDATE Purchase SET Payed='" . $paymentdate->format('Y-m-d H:i:s') . "', Canceled=NULL WHERE Guid=UNHEX('" . $purchaseguid . "')";
  sqlExecute($update);
  sqlCommitTransaction();

  // send e-mail to the customer if requested
  if (count($to) > 0)
  {
    mailSendTemplate($to, 'MailPayment', $session['langid'], $params, $attachments);
  }
}

function purchaseCancel(string $purchaseguid, bool $sendmail): void
{
  global $environment;

  $canceldate = $environment->getCurrentDateTime();
  $update = "UPDATE Purchase SET Canceled='" . $canceldate->format('Y-m-d H:i:s') . "' WHERE Guid=UNHEX('" . $purchaseguid . "') AND Canceled IS NULL AND Payed IS NULL";
  sqlExecute($update);

  // black purchase activation keys
  $update = sprintf("UPDATE ActivationKey SET Blacklisted=1 WHERE PurchaseGuid=0x%s",
                    $purchaseguid);
  sqlExecute($update);

  // TODO: cancel purchase subscriptions

  // send e-mail to the customer if requested
  if ($sendmail)
  {
    $select = "SELECT ps.Name, ps.Url " .
              "FROM Purchase p LEFT OUTER JOIN PurchaseSource ps ON p.SourceId=ps.Id " .
              "WHERE p.Guid=0x" . $purchaseguid;
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);
    $args = [
      'shopname' => $row['Name'],
      'shopurl' =>  $row['Url']
    ];

    $select = sprintf("SELECT HEX(Uuid) AS Uuid " .
                      "FROM Invoice WHERE OrderUuid=0x%s AND Type=1",
                      $purchaseguid);
    //$select = "SELECT HEX(Guid) AS Guid, Pdf FROM Invoice WHERE PurchaseGuid=0x" . $purchaseguid . " AND Type=1";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (!empty($row))
    {
      // load invoice
      $invoiceguid = $row['Uuid'];
      $invoice = new invoice($invoiceguid);

      $attachments = $invoice->filesAsAttachments();

      $email = $invoice->receiver['Email'];
      $to[$email] = $invoice->receiver['FirstName'] . " " . $invoice->receiver['LastName'];

      $args['email'] =  $email;
      $args['symbol'] = $invoice->id;
      $args['price'] =  frontendMoney($invoice->pricetotalvat, $invoice->langid);
      mailSendTemplate($to, 'MailOrderCancel', $invoice->langid, $args, $attachments);
    }
  }
}

function purchaseNotifyNotPayed(string $purchaseguid): void
{
  $select = sprintf("SELECT HEX(Uuid) AS Uuid " .
                    "FROM Invoice WHERE OrderUuid=0x%s AND Type=1",
                    $purchaseguid);
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (empty($row))
  {
    return;
  }

  $invoiceguid = $row['Uuid'];

  $select = "SELECT ps.Name, ps.Url " .
            "FROM Purchase p LEFT OUTER JOIN PurchaseSource ps ON p.SourceId=ps.Id " .
            "WHERE p.Guid=0x" . $purchaseguid;
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);
  $args = [
    'shopname' => $row['Name'],
    'shopurl' =>  $row['Url']
  ];

  // load invoice
  $invoice = new invoice($invoiceguid);
  $attachments = $invoice->filesAsAttachments();

  $email = $invoice->receiver['Email'];
  $to[$email] = $invoice->receiver['FirstName'] . " " . $invoice->receiver['LastName'];
  $args['email'] =  $email;
  $args['symbol'] = $invoice->id;
  $args['price'] =  frontendMoney($invoice->pricetotalvat, $invoice->langid);
  mailSendTemplate($to, 'MailOrderNotPayed', $invoice->langid, $args, $attachments);
}
?>