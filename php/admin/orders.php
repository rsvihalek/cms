<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../invoice.php');
include_once(__DIR__ . '/../purchase.php');

class PageAdminOrders extends frontendAdminPage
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

  public function handleAdminAction($action)
  {
    global $account;
    global $environment;

    // handle "create purchase" action
    if ($action == 'purchase')
    {
      // TODO: create transaction
      // TODO: use some shared code, this is copy of shop.php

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

      // obtain invoice identifier
      $invoiceid = sqlSelectCount("SELECT MAX(Id) AS Count FROM Invoice");
      if (empty($invoiceid))
      {
        $invoiceid = 10000;
      }
      else
      {
        $invoiceid += 1;
      }

      // create invoice record
      $invoiceguid = $environment->generateUuid();
      $insert = "INSERT INTO Invoice (Guid, PurchaseGuid, Id, Type, LanguageId, IssueDate, VatDate, ExpireDate, Email, Phone, FirstName, " .
                "LastName, Company, Street, City, Zip, State, Country, RegistrationId, VatId) VALUES (" .
                "UNHEX('" . $invoiceguid . "'), " .
                "UNHEX('" . $purchaseguid . "'), " .
                $invoiceid . ", " .
                "2, " . // invoice
                $GLOBALS['sessionlangid'] . ", " .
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
                "UNHEX('" . $invoiceguid . "'), " .
                sqlNullString($label) . ", " .
                $quantity . ", " .
                $price . ", " .
                $vat . ")";
      sqlExecute($insert);
      $pricetotalvat = $quantity * $price * (1 + $vat);

      // generate invoice PDF
      $pdfgenerator = new invoice($invoiceguid);
      $pdf = $pdfgenerator->updatePdf();

      // send e-mail to the customer
      $to[$email] = (empty($firstname) && empty($lastname)) ? '' : $firstname . ' ' . $lastname;
      $params['%SYMBOL%'] = $invoiceid;
      $params['%PRICE%'] = frontendMoney($pricetotalvat);
      $attachments[$invoiceid . '-faktura.pdf'] = $pdf;
      mailSendTemplate($to, 'custom-invoice', $GLOBALS['sessionlangid'], $params, $attachments);
  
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
  
  function title()
  {
    return $this->texts['Orders'];
  }

  function generateAdminBody()
  {
    global $account;

    // call parent implementation
    $output = parent::generateAdminBody();

    // generate form to allow create custom purchases
    $output .= "<form method='post'>\n";
    $output .= "<input type='hidden' id='action' name='action' value='purchase' />\n";

    $output .= "<input type='number' id='quantity' name='quantity' value='20' />\n";
    $output .= "<select id='customer' name='customer' >\n";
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

      $output .= "<option value='" . $guid . "'>" . $label . "</option>\n";

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
    $output .= "</select>\n";

    $output .= "<input type='submit' value='" . $this->texts['CreatePurchase'] . "' />\n";
    $output .= "</form>\n";

    // generate table with purchases
    $output .= "<table>\n";
    $output .= "<tr><th>" . $this->texts['Timestamp'] . "</th>\n";
    //$output .= "<th>" . $this->texts['OrderPayed'] . "</th>\n";
    $output .= "<th>" . $this->texts['OrderInvoices'] . "</th>\n";
    $output .= "<th>" . $this->texts['OrderOperations'] . "</th></tr>\n";

    $select = "SELECT HEX(Guid) AS Guid, Timestamp, Payed, Canceled, SourceId, Test FROM Purchase " .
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

      $cell = $this->texts['OrderCreated'] . ": " . $timestamp . "<br />";
      if (!empty($canceled))
      {
        $cell = "<p><img src='https://static.activitymon.com/img/na/32.png' align='left' />" . $cell .
                $this->texts['OrderCanceled'] . ": " . $canceled . "</p>";
      }
      else if (!empty($payed))
      {
        $cell = "<p><img src='https://static.activitymon.com/img/check/32.png' align='left' />" . $cell .
                $this->texts['OrderPayed'] . ": " . $payed . "</p>";
      }
      else
      {
        $cell .= $this->texts['OrderNotPayed'];
      }
      $output .= "<tr><td>" . $cell . "</td><td>";

      $invoiceguid = null;
      if ($sourceid == 1) // ShareIt.com
      {
        $output .= 'ShareIt.com';
      }
      else
      {
        // generate links to download invoices when available
        $select = "SELECT HEX(Guid) AS Guid, Id, Type FROM Invoice " .
                  "WHERE PurchaseGuid=UNHEX('" . $purchaseguid . "') " .
                  "ORDER BY Type ASC";
        $invresult = sqlSelect($select);
        $invrow = sqlFetchRow($invresult);
        $genspaces = 0;
        while (!empty($invrow))
        {
          $invoiceguid = $invrow['Guid'];
          $invoiceid =   $invrow['Id'];
          $invoicetype = $invrow['Type'];

          switch ($invoicetype) {
          case 1:   $label = $this->texts['Proforma']; break;
          case 2:   $label = $this->texts['Invoice'];  break;
          }
          if ($genspaces)
          {
            $output .= "&nbsp;&nbsp;";
          }
          $output .= "<a href='/generator.php?action=invoice&guid=" . $invoiceguid . "'>" . $invoiceid . "-" . $label . "</a>";

          $invrow = sqlFetchRow($invresult);
          $genspaces = 1;
        }
        sqlFreeResult($invresult);
      }

      $output .= "</td><td>\n";

      // generate available actions
      $params = array(
        'purchase' => $purchaseguid
      );
      if (empty($payed) && empty($canceled))
      {
        $params['action'] = 'payed';
        $output .= $this->generateALink('AdminOrders', $this->texts['OrderPayed'], $params) . "&nbsp;&nbsp;";

        $params['action'] = 'cancel';
        $output .= $this->generateALink('AdminOrders', $this->texts['OrderCancel'], $params) . "&nbsp;&nbsp;";
      }
      if ($test)
      {
//        $params['action'] = 'deltest';
//        $output .= $this->generateALink('AdminOrders', $this->texts['DeleteTest'], $params) . "&nbsp;&nbsp;";
      }
      else
      {
        $params['action'] = 'marktest';
        $output .= $this->generateALink('AdminOrders', $this->texts['MarkTest'], $params) . "&nbsp;&nbsp;";
      }
      if (isset($invoiceguid))
      {
        $params['action'] = 'updatepdf';
        $output .= $this->generateALink('AdminOrders', $this->texts['UpdatePdf'], $params) . "&nbsp;&nbsp;";
      }

      $output .= "</td></tr>\n";

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
    $output .= "</table>\n";
    $output .= "<form action='" . $this->linkUrl('AdminOrders') . "' method='post'>\n";
    $output .= "  <input type='hidden' id='action' name='action' value='deltests' />\n";
    $output .= "  <input type='submit' value='" . $this->texts['DeleteTests'] . "' />\n";
    $output .= "</form>";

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

    return $output;
  }

  private function deleteTestPurchases()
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
    $insert = "INSERT INTO ActivationKeyShop (Full, Type, CustomerNo, Licenses, Hash, ValidUntil, UpdateUntil, Expiration) " .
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
