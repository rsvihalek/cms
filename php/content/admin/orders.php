<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../purchase.php');
include_once(__DIR__ . '/../../sequence.php');

class PageAdminOrders extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['Timestamp'] = '';
    $this->texts['OrderCreated'] = '';
    $this->texts['OrderPayed'] = '';
    $this->texts['OrderCanceled'] = '';
    $this->texts['OrderCancel'] = '';
    $this->texts['OrderInvoices'] = '';
    $this->texts['OrderOperations'] = '';
    $this->texts['OrderNotPayed'] = '';
    $this->texts['Proforma'] = '';
    $this->texts['Invoice'] = '';
    $this->texts['DeleteTests'] = '';
    $this->texts['MarkTest'] = '';
    $this->texts['UpdatePdf'] = '';
    $this->texts['CreatePurchase'] = '';
  }

  protected function handleAdminAction(string $action): bool
  {
    global $account;
    global $environment;
    global $session;

    // handle "create purchase" action
    if ($action == 'purchase')
    {
      // TODO: use some shared code, this is copy of shop.php

      //sqlBeginTransaction();

      // obtain e-shop subject billing
      $select = sprintf("SELECT HEX(sb.Uuid) AS Uuid " .
                        "FROM SubjectBilling sb LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                        "WHERE s.AccountId=%d AND Type=0",
                        $account['id']);
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);
      $subjectAccountUuid = $row['Uuid'];

      // obtain request parameters
      $customeruuid = $environment->getParam('customer');
      $quantity =     $environment->getParam('quantity');

      // obtain customer data
      $select = sprintf("SELECT HEX(Uuid) AS Uuid, Email FROM SubjectBilling " .
                        "WHERE SubjectUuid=0x%s AND Invalidated IS NULL",
                        $customeruuid);
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);
      if (empty($row))
      {
        // TODO: handle not found customer
      }
      $counterpartyUuid = $row['Uuid'];
      $email =            $row['Email'];

      # calculate dates
      $issuedate = $environment->getCurrentDateTime();
      $vatdate = clone $issuedate;
      $day = intval($issuedate->format('d'));
      $vatdate->sub(DateInterval::createFromDateString($day . ' day'));
      $duedate = clone $issuedate;
      $duedate->add(DateInterval::createFromDateString('30 day'));

      // create purchase record
      // TODO: rework purchase source concept and do not use any hardcoded values
      $orderUuid = actmonPurchase('Roman Švihálek', 0, $account['id']);

      // obtain invoice identifier from the sequence
      $invoiceSequence = new SequenceInvoice();
      $invoiceId = $invoiceSequence->getCurrentAndIncrement();

      // create invoice record
      $invoiceUuid = $environment->generateUuid();
      $insert = sprintf("INSERT INTO Invoice2 (Uuid, OrderUuid, Id, VariableSymbol, Type, LanguageId, CurrencyId, IssueDate, " .
                        "VatDate, DueDate, SubjectAccountUuid, CounterpartyUuid) " .
                        "VALUES (0x%s, 0x%s, '%s', '%s', %d, %d, %d, '%s', '%s', '%s', 0x%s, 0x%s)",
                        $invoiceUuid,
                        $orderUuid,
                        $invoiceId,
                        $invoiceId,
                        2, // invoice
                        $session['langid'],
                        1, // CZK
                        $issuedate->format('Y-m-d'),
                        $vatdate->format('Y-m-d'),
                        $duedate->format('Y-m-d'),
                        $subjectAccountUuid,
                        $counterpartyUuid);
      sqlExecute($insert);

      // create hardcoded invoice item
      $label = "CoolPeople.cz, programování C++";
      $price = 9500;
      $vat = 0.21;
      $insert = sprintf("INSERT INTO Invoice2Item (InvoiceUuid, Label, Quantity, Price, Vat) " .
                        "VALUES (0x%s, %s, %f, %f, %f)",
                        $invoiceUuid,
                        sqlNullString($label),
                        $quantity,
                        $price,
                        $vat);
      sqlExecute($insert);
      $pricetotalvat = $quantity * $price * (1 + $vat);

      // generate invoice PDF
      $pdfgenerator = new invoice($invoiceUuid);
      $pdf = $pdfgenerator->updatePdf();

      // send e-mail to the customer
      $to[$email] = (empty($firstname) && empty($lastname)) ? '' : $firstname . ' ' . $lastname;
      $params['%SYMBOL%'] = $invoiceId;
      $params['%PRICE%'] = frontendMoney($pricetotalvat);
      $attachments[$invoiceId . '-faktura.pdf'] = $pdf;
      mailSendTemplate($to, 'custom-invoice', $session['langid'], $params, $attachments);
  
      //sqlCommitTransaction();

      return true;
    }

    // handle "purchase payment received" action
    if ($action == 'payed')
    {
      // obtain request parameters
      $purchaseguid = $environment->getParam('purchase');

      purchasePayed($purchaseguid);
      return true;
    }

    // handle "cancel purchase" action
    if ($action == 'cancel')
    {
      // obtain request parameters
      $purchaseguid = $environment->getParam('purchase');

      purchaseCancel($purchaseguid, true);
      return true;
    }

    // handle "mark purchase as the testing one" action
    if ($action == 'marktest')
    {
      // obtain request parameters
      $purchaseguid = $environment->getParam('purchase');

      $update = "UPDATE Purchase SET Test=1 WHERE Guid=UNHEX('" . $purchaseguid . "')";
      sqlExecute($update);

      return true;
    }

    // handle "delete test purchases" action
    if ($action == 'deltests')
    {
      $this->deleteTestPurchases();
      return true;
    }

    // handle "re-generate purchase invoices" action
    if ($action == 'updatepdf')
    {
      // obtain request parameters
      $orderUuid = $environment->getParam('purchase');

      $select = sprintf("SELECT HEX(Uuid) AS Uuid FROM Invoice2 i " .
                        "WHERE OrderUuid=0x%s",
                        $orderUuid);
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        $invoiceUuid = $row['Uuid'];

        $invoicepdf = new invoice($invoiceUuid);
        $invoicepdf->updatePdf();

        $row = sqlFetchRow($result);
      }
      sqlFreeResult($result);

      return true;
    }

    return parent::handleAdminAction($action);
  }
  
  protected function title(): string
  {
    return $this->texts['Orders'];
  }

  protected function generateAdminBody(): string
  {
    // call parent implementation
    $header = parent::generateAdminBody();

    // obtain purchases
    $purchases = [];
    $select = "SELECT HEX(Guid) AS Guid, Timestamp, Payed, Canceled, SourceId, Test, ps.Name AS Source " .
              "FROM Purchase p LEFT OUTER JOIN PurchaseSource ps ON p.SourceId=ps.Id " .
              "ORDER BY Timestamp DESC";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      // obtain purchase information
      $purchaseguid = $row['Guid'];
      $timestamp =    $row['Timestamp'];
      $payed =        $row['Payed'];
      $canceled =     $row['Canceled'];
      $sourceid =     $row['SourceId'];
      $test =         $row['Test'];
      $source =       $row['Source'];

      $files = [];
      $invoiceguid = null;

      // obtain files of purchase invoices
      $select = sprintf("SELECT HEX(invf.Uuid) AS Uuid, fn.Name " .
                        "FROM Invoice2File invf LEFT OUTER JOIN Invoice2 i ON invf.InvoiceUuid=i.Uuid " .
                        "LEFT OUTER JOIN FileNamed fn ON invf.FileNamedId=fn.Id " .
                        "WHERE i.OrderUuid=0x%s " .
                        "ORDER BY i.Type ASC",
                        $purchaseguid);
      $invresult = sqlSelect($select);
      $invrow = sqlFetchRow($invresult);
      while (!empty($invrow))
      {
        $fileUuid = $invrow['Uuid'];
        $fileName = $invrow['Name'];

        $file = [
          'uuid' =>  $fileUuid,
          'label' => $fileName
        ];
        array_push($files, $file);

        $invrow = sqlFetchRow($invresult);
        $genspaces = 1;
      }
      sqlFreeResult($invresult);

      // generate available actions
      $actions = [];
      if (empty($payed) && empty($canceled))
      {
        $action = [
          'label' => $this->texts['OrderPayed'],
          'name' => 'payed'
        ];
        array_push($actions, $action);

        $action = [
          'label' => $this->texts['OrderCancel'],
          'name' => 'cancel'
        ];
        array_push($actions, $action);
      }
      if ($test)
      {
      }
      else
      {
        $action = [
          'label' => $this->texts['MarkTest'],
          'name' => 'marktest'
        ];
        array_push($actions, $action);
      }
      if (count($files) > 0)
      {
        $action = [
          'label' => $this->texts['UpdatePdf'],
          'name' => 'updatepdf'
        ];
        array_push($actions, $action);
      }

      $purchase = [
        'uuid' =>     $purchaseguid,
        'test' =>     $test,
        'created' =>  $timestamp,
        'canceled' => $canceled,
        'payed' =>    $payed,
        'files' =>    $files,
        'source' =>   $source,
        'actions' =>  $actions
      ];
      array_push($purchases, $purchase);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $args = [
      'header' =>    $header,
      'customers' => $this->subjectsList(1),
      'purchases' => $purchases
    ];
    return $this->renderTemplate('admin/orders.html.twig', $args);
  }

  private function deleteTestPurchases(): void
  {
    global $environment;

    // delete subscriptions
    // TODO: implement this

    // obtain expiration date
    $expiration = $environment->getCurrentDateTime();
    $expiration->add(DateInterval::createFromDateString('1 month'));
    $day = intval($expiration->format('d')) - 1;
    if ($day > 0)
    {
      $expiration->sub(DateInterval::createFromDateString($day . ' day'));
    }

    // copy test purchases activation keys back into the shop
    $insert = "INSERT INTO ShopActivationKey (Full, Type, CustomerNo, Licenses, Hash, ValidUntil, UpdateUntil, Expiration) " .
              "SELECT Full, Type, CustomerNo, Licenses, Hash, ValidUntil, UpdateUntil, '" . $expiration->format('Y-m-d') . "' FROM ActivationKey " .
              "WHERE PurchaseGuid IN (SELECT Guid FROM Purchase WHERE NOT Test=0)";
    sqlExecute($insert);

    // delete invoices items
    $delete = 'DELETE FROM Invoice2Item WHERE InvoiceUuid IN (SELECT Uuid FROM Invoice2 WHERE OrderUuid IN (SELECT Guid FROM Purchase WHERE NOT Test=0))';
    sqlExecute($delete);

    // delete order invoices
    $delete = 'DELETE FROM Invoice2 WHERE OrderUuid IN (SELECT Guid FROM Purchase WHERE NOT Test=0)';
    sqlExecute($delete);

    // delete invoices items
    $delete = 'DELETE FROM InvoiceItem WHERE InvoiceGuid IN (SELECT Guid FROM Invoice WHERE PurchaseGuid IN (SELECT Guid FROM Purchase WHERE NOT Test=0))';
    sqlExecute($delete);

    // delete purchase invoices
    $delete = 'DELETE FROM Invoice WHERE PurchaseGuid IN (SELECT Guid FROM Purchase WHERE NOT Test=0)';
    sqlExecute($delete);

    // delete test purchases activation keys
    $delete = 'DELETE FROM ActivationKey WHERE PurchaseGuid IN (SELECT Guid FROM Purchase WHERE NOT Test=0)';
    sqlExecute($delete);

    // delete ShareIt test purchases
    $delete = 'DELETE FROM PurchaseShareIt WHERE PurchaseGuid IN (SELECT Guid FROM Purchase WHERE NOT Test=0)';
    sqlExecute($delete);

    // delete purchase items
    $delete = "DELETE FROM PurchaseItem WHERE PurchaseGuid IN (SELECT Guid FROM Purchase WHERE NOT Test=0)";
    sqlExecute($delete);

    // delete test purchases
    $delete = 'DELETE FROM Purchase WHERE NOT Test=0';
    sqlExecute($delete);
  }
}
$page =  new PageAdminOrders();
?>