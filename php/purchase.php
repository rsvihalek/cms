<?php
include_once 'invoice.php';
include_once 'mail.php';
include_once 'actkey.php';

function purchasePayed($purchaseguid)
{
  global $environment;

  // TODO: use transaction

  // obtain proforma invoice guid
  $select = "SELECT HEX(i.Guid) AS Id, i.Type, i.Payed FROM Invoice i " .
            "LEFT OUTER JOIN Purchase p ON i.PurchaseGuid=p.Guid " .
            "WHERE (p.Guid=UNHEX('" . $purchaseguid . "')) AND (p.Payed IS NULL) " .
            "ORDER BY i.Type ASC";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  if (!empty($row))
  {
    $type =  $row['Type'];
//    $payed = $row['Payed'];

    switch ($type)
    {
    case 1:
      $proformaguid = $row['Id'];
      // TODO: failed for proforma marked as "payed"
      break;

    case 2:
/*      if ($payed != 0)
      {
        logWarning('Purchase ' . $purchaseguid . ' already marked as payed');
      }*/

      $paymentdate = $environment->getCurrentDateTime();
      $update = "UPDATE Purchase SET Payed='" . $paymentdate->format('Y-m-d H:i:s') . "', Canceled=NULL WHERE Guid=UNHEX('" . $purchaseguid . "')";
      sqlExecute($update);
      break;

    default:
      // TODO: handle unknown invoice type

    }

  }
  else
  {
    logWarning('Purchase ' . $purchaseguid . ' not found or already marked as payed');
  }
  sqlFreeResult($result);

  if (empty($proformaguid))
  {
    return;
  }

  // create invoice record
  $invoiceguid = $environment->generateUuid();
  $currentdatetime = $environment->getCurrentDateTime();
  $insert = "INSERT INTO Invoice (Guid, PurchaseGuid, Id, Type, Payed, LanguageId, IssueDate, VatDate, ExpireDate, Email, " .
            "Phone, FirstName, LastName, Company, Street, City, Zip, State, Country, RegistrationId, VatId) " .
            "SELECT UNHEX('" . $invoiceguid . "'), PurchaseGuid, Id, 2, 1, LanguageId, " .
            "'" . $currentdatetime->format('Y-m-d') . "', " .
            "'" . $currentdatetime->format('Y-m-d') . "', " .
            "'" . $currentdatetime->format('Y-m-d') . "', " .
            "Email, Phone, FirstName, LastName, Company, Street, City, Zip, State, Country, RegistrationId, VatId " .
            "FROM Invoice " .
            "WHERE Guid=UNHEX('" . $proformaguid . "')";
  sqlExecute($insert);

  // create invoice record items from the proforma ones
  $insert = "INSERT INTO InvoiceItem (InvoiceGuid, Label, Quantity, Price, Vat) " .
            "SELECT UNHEX('" . $invoiceguid . "'), Label, Quantity, Price, Vat FROM InvoiceItem " .
            "WHERE InvoiceGuid=UNHEX('" . $proformaguid . "')";
  sqlExecute($insert);

  // generate invoice PDF
  $invoicepdf = new invoice($invoiceguid);
  $attachments['faktura-' . $invoicepdf->id . '.pdf'] = $invoicepdf->updatePdf();

  // process purchase items
  $select = "SELECT pur.AccountId, pi.Quantity, ps.Subscription, ps.Months, p.Type FROM " .
            "PurchaseItem pi LEFT OUTER JOIN Purchase pur ON pi.PurchaseGuid=pur.Guid " .
            "LEFT OUTER JOIN ProductShop ps ON pi.ProductShopGuid=ps.Guid " .
            "LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
            "WHERE PurchaseGuid=UNHEX('" . $purchaseguid . "')";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  $actkey = 1;
  while (!empty($row))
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
      $select = "SELECT Id, Full, CustomerNo, Hash, ValidUntil, UpdateUntil FROM ActivationKeyShop " .
                "WHERE Type='" . $type . "' AND Licenses=" . $quantity . " " .
                "ORDER BY CustomerNo ASC " .
                "LIMIT 1";
      $keyresult = sqlSelect($select);

      $keyrow = sqlFetchRow($keyresult);
      if (empty($keyrow))
      {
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
      $delete = "DELETE FROM ActivationKeyShop WHERE Id=" . $keyid;
      sqlExecute($delete);

      // generate activation key card
      $actkeypdf = new actkey($activationkeyguid);
      $attachments['aktivacni-klic-' . $actkey . '.pdf'] = $actkeypdf->generatePdf(); // TODO: make the file name localizable
      $actkey += 1;
    }

    $row = sqlFetchRow($result);
  }
  sqlFreeResult($result);

  // mark purchase as the payed one
  $paymentdate = $environment->getCurrentDateTime();
  $update = "UPDATE Purchase SET Payed='" . $paymentdate->format('Y-m-d H:i:s') . "', Canceled=NULL WHERE Guid=UNHEX('" . $purchaseguid . "')";
  sqlExecute($update);

  // send e-mail to the customer
  $to[$invoicepdf->email] = $invoicepdf->firstname . " " . $invoicepdf->lastname;
  $params['%EMAIL%'] = $invoicepdf->email;
  $params['%SYMBOL%'] = $invoicepdf->id;
  $params['%PRICE%'] = frontendMoney($invoicepdf->pricetotalvat);
  mailSendTemplate($to, 'payment', $GLOBALS['sessionlangid'], $params, $attachments);
}

function purchaseCancel($purchaseguid, $sendmail)
{
  global $environment;

  $canceldate = $environment->getCurrentDateTime();
  $update = "UPDATE Purchase SET Canceled='" . $canceldate->format('Y-m-d H:i:s') . "' WHERE Guid=UNHEX('" . $purchaseguid . "') AND Canceled IS NULL AND Payed IS NULL";
  sqlExecute($update);

  // send e-mail to the customer if requested
  if ($sendmail)
  {
    $select = "SELECT HEX(Guid) AS Guid, Pdf FROM Invoice WHERE PurchaseGuid=0x" . $purchaseguid . " AND Type=1";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    if (!empty($row))
    {
      // load invoice
      $invoiceguid = $row['Guid'];
      $pdf =         $row['Pdf'];
      $invoicepdf = new invoice($invoiceguid);

      $attachments['proforma-' . $invoicepdf->id . '.pdf'] = $pdf;

      $to[$invoicepdf->email] = $invoicepdf->firstname . " " . $invoicepdf->lastname;
      $params['%EMAIL%'] = $invoicepdf->email;
      $params['%SYMBOL%'] = $invoicepdf->id;
      $params['%PRICE%'] = frontendMoney($invoicepdf->pricetotalvat, $invoicepdf->langid);
      mailSendTemplate($to, 'order-cancel', $invoicepdf->langid, $params, $attachments);
    }
    sqlFreeResult($result);
  }
}
?>
