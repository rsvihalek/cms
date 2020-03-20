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

  protected function handleAdminAction($action)
  {
    global $account;
    global $environment;
    global $session;

    // handle "create purchase" action
    if ($action == 'purchase')
    {
      // TODO: use some shared code, this is copy of shop.php

      sqlBeginTransaction();

      // obtain request parameters
      $customerguid = $environment->getParam('customer');
      $quantity =     $environment->getParam('quantity');

      // obtain customer data
      $select = "SELECT Email, Phone, FirstName, LastName, Company, Street, City, Zip, State, Country, RegistrationId, VatId " .
                "FROM AccountCustomer " .
                "WHERE Guid=UNHEX('" . $customerguid . "')";
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        $email =          $row['Email'];
        $phone =          $row['Phone'];
        $firstname =      $row['FirstName'];
        $lastname =       $row['LastName'];
        $company =        $row['Company'];
        $street =         $row['Street'];
        $city =           $row['City'];
        $zip =            $row['Zip'];
        $state =          $row['State'];
        $country =        $row['Country'];
        $registrationid = $row['RegistrationId'];
        $vatid =          $row['VatId'];
      }
      // TODO: handle not found customer
      sqlFreeResult($result);

      # calculate dates
      $issuedate = $environment->getCurrentDateTime();
      $vatdate = clone $issuedate;
      $day = intval($issuedate->format('d'));
      $vatdate->sub(DateInterval::createFromDateString($day . ' day'));
      $expiredate = clone $issuedate;
      $expiredate->add(DateInterval::createFromDateString('30 day'));

      // create purchase record
      // TODO: rework purchase source concept and do not use any hardcoded values
      $purchaseguid = actmonPurchase('Roman Švihálek', 0, $account['id']);

      // obtain invoice identifier from the sequence
      $invoiceSequence = new SequenceInvoice();
      $invoiceId = $invoiceSequence->getCurrentAndIncrement();

      // create invoice record
      $invoiceUuid = $environment->generateUuid();
      $insert = "INSERT INTO Invoice (Guid, PurchaseGuid, Id, VariableSymbol, Type, LanguageId, IssueDate, VatDate, ExpireDate, " .
                "Email, Phone, FirstName, LastName, Company, Street, City, Zip, State, Country, RegistrationId, VatId) VALUES (" .
                "UNHEX('" . $invoiceUuid . "'), " .
                "UNHEX('" . $purchaseguid . "'), " .
                "'" . $invoiceId . "', " .
                "'" . $invoiceId . "', " .
                "2, " . // invoice
                $session['langid'] . ", " .
                "'" . $issuedate->format('Y-m-d') . "', " .
                "'" . $vatdate->format('Y-m-d') . "', " .
                "'" . $expiredate->format('Y-m-d') . "', " .
                sqlNullString($email) . ", " .
                sqlNullString($phone) . ", " .
                sqlNullString($firstname) . ", " .
                sqlNullString($lastname) . ", " .
                sqlNullString($company) . ", " .
                sqlNullString($street) . ", " .
                sqlNullString($city) . ", " .
                sqlNullString($zip) . ", " .
                sqlNullString($state) . ", " .
                sqlNullString($country) . ", " .
                sqlNullString($registrationid) . ", " .
                sqlNullString($vatid) . ")";
      sqlExecute($insert);

      // create hardcoded invoice item
      $label = "CoolPeople.cz, programování C++";
      $price = 9500;
      $vat = 0.21;
      $insert = "INSERT INTO InvoiceItem (InvoiceGuid, Label, Quantity, Price, Vat) VALUES (" .
                "UNHEX('" . $invoiceUuid . "'), " .
                sqlNullString($label) . ", " .
                $quantity . ", " .
                $price . ", " .
                $vat . ")";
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
  
      sqlCommitTransaction();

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
      $purchaseguid = $environment->getParam('purchase');

      $select = "SELECT HEX(Guid) AS Guid FROM Invoice " .
                "WHERE PurchaseGuid=UNHEX('" . $purchaseguid . "')";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        $invoiceguid = $row['Guid'];

        $invoicepdf = new invoice($invoiceguid);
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
    global $account;

    // call parent implementation
    $header = parent::generateAdminBody();

    // obtain list of customers
    $customers = [];
    $select = "SELECT HEX(Guid) AS Guid, Email, Company, FirstName, LastName FROM AccountCustomer " .
              "WHERE AccountId=" . $account['id'] . " ORDER BY Email DESC";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $guid =      $row['Guid'];
      $email =     $row['Email'];
      $firstname = $row['FirstName'];
      $lastname =  $row['LastName'];

      $label = $email;

      $customer = [
        'uuid' => $guid,
        'label' => $label
      ];
      array_push($customers, $customer);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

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

      $invoices = [];
      $invoiceguid = null;

      // obtain purchase invoices
      $select = "SELECT HEX(Guid) AS Guid, Id, Type FROM Invoice " .
                "WHERE PurchaseGuid=UNHEX('" . $purchaseguid . "') " .
                "ORDER BY Type ASC";
      $invresult = sqlSelect($select);
      $invrow = sqlFetchRow($invresult);
      while (!empty($invrow))
      {
        $invoiceguid = $invrow['Guid'];
        $invoiceid =   $invrow['Id'];
        $invoicetype = $invrow['Type'];

        switch ($invoicetype) {
        case 1:   $label = $this->texts['Proforma']; break;
        case 2:   $label = $this->texts['Invoice'];  break;
        }

        $invoice = [
          'uuid' => $invoiceguid,
          'id' => $invoiceid,
          'label' => $label
        ];
        array_push($invoices, $invoice);

        $invrow = sqlFetchRow($invresult);
        $genspaces = 1;
      }
      sqlFreeResult($invresult);

      // generate available actions
      $actions = [];
/*      $params = array(
        'purchase' => $purchaseguid
      );*/
      if (empty($payed) && empty($canceled))
      {
        $action = [
          'label' => $this->texts['OrderPayed'],
          'name' => 'payed'
        ];
        array_push($actions, $action);
/*        $params['action'] = 'payed';
        $link = $this->generateALink('AdminOrders', $this->texts['OrderPayed'], $params);*/

        $action = [
          'label' => $this->texts['OrderCancel'],
          'name' => 'cancel'
        ];
        array_push($actions, $action);
/*        $params['action'] = 'cancel';
        $link = $this->generateALink('AdminOrders', $this->texts['OrderCancel'], $params) . "&nbsp;&nbsp;";*/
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
/*        $params['action'] = 'marktest';
        $link = $this->generateALink('AdminOrders', $this->texts['MarkTest'], $params) . "&nbsp;&nbsp;";*/
      }
      if (isset($invoiceguid))
      {
        $action = [
          'label' => $this->texts['UpdatePdf'],
          'name' => 'updatepdf'
        ];
        array_push($actions, $action);
/*        $params['action'] = 'updatepdf';
        $link = $this->generateALink('AdminOrders', $this->texts['UpdatePdf'], $params) . "&nbsp;&nbsp;";*/
      }

      $purchase = [
        'uuid' =>     $purchaseguid,
        'test' =>     $test,
        'created' =>  $timestamp,
        'canceled' => $canceled,
        'payed' =>    $payed,
        'invoices' => $invoices,
        'source' =>   $source,
        'actions' =>  $actions
      ];
      array_push($purchases, $purchase);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    // souhrnna hlaseni
/*    $output .= "<table><caption>Souhrnné hlášení</caption>\n";
    $output .= "<tr><th>Měsíc</th>\n";
    $output .= "<th>Objem za měsíc</th></tr>\n";

    $select = "SELECT (YEAR(i.VatDate) * 12 + MONTH(i.VatDate) - 1) AS Month, SUM(ii.Quantity * ii.Price) AS Price " .
              "FROM InvoiceItem ii LEFT OUTER JOIN Invoice i ON ii.InvoiceGuid=i.Guid " .
              "WHERE i.Type=2 AND ii.Vat=0 " .
              "GROUP BY (YEAR(i.VatDate) * 12 + MONTH(i.VatDate)) " .
              "ORDER BY Month DESC";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $months = $row['Month'];
      $price = $row['Price'];

      $month = $months % 12;
      $year = ($months - $month) / 12;
      $month += 1;

      $output .= "<tr><td>" . $year . "-" . $month . "</td>";
      $output .= "<td>" . frontendMoney($price) . "</td></tr>\n";

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $output .= "</table>\n";*/

    $args = [
      'header' => $header,
      'customers' => $customers,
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