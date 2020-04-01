<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../confirmation.php');
include_once(__DIR__ . '/../../sequence.php');

class PageShopOrder extends PageShopBase
{
  private $invoiceguid = '';
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

//    'Invoice'         => '',
    $this->texts['InvoiceProforma'] = '';
    $this->texts['Provider'] = '';
    $this->texts['Customer'] = '';
    $this->texts['PaymentTransfer'] = '';
    $this->texts['BankAccountCZ'] = '';
    $this->texts['BankAccountSK'] = '';
    $this->texts['VariableSymbol'] = '';
    $this->texts['IssueDate'] = '';
//    'VatDate'         => '',
    $this->texts['ExpireDate'] = '';

    $this->links['DownloadInvoice'] = '';
    $this->links['TermsConditions'] = '';
  }

  protected function title(): string
  {
    return $this->texts['Shop'];
  }

  protected function generateBody(): string
  {
    global $account;
    global $cart;
    global $session;
    global $environment;

    // TODO: implement some better handling for the form re-submitting
    if ($cart->isEmpty())
    {
      // TODO: show some error message
      return '';
    }

    // create purchase record
    sqlBeginTransaction();
    $purchaseguid = actmonPurchase('ActivityMon.com', 0, $account['id']);

    // obtain proforma invoice identifier
    $orderSequence = new SequenceOrder();
    $orderId = $orderSequence->getCurrentAndIncrement();

    # calculate dates
    $issuedate = $environment->getCurrentDateTime();
    $expiredate = clone $issuedate;
    $expiredate->add(DateInterval::createFromDateString('14 day'));
    
    // create proforma invoice record
    $this->invoiceguid = $environment->generateUuid();
    $insert = "INSERT INTO Invoice (Guid, PurchaseGuid, Id, VariableSymbol, Type, LanguageId, IssueDate, ExpireDate, Email, " .
              "Phone, FirstName, LastName, Company, Street, City, Zip, State, Country, RegistrationId, VatId) " .
              "SELECT 0x" . $this->invoiceguid . ", " .
              "0x" . $purchaseguid . ", " .
              "'" . $orderId . "', " .
              "'" . $orderId . "', " .
              "1, " . // proforma
              $session['langid'] . ", " .
              "'" . $issuedate->format('Y-m-d') . "', " .
              "'" . $expiredate->format('Y-m-d') . "', " .
              "InvoiceEmail, InvoicePhone, InvoiceFirstName, InvoiceLastName, InvoiceCompany, InvoiceStreet, " .
              "InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId, InvoiceVatId " .
              "FROM Account WHERE Id=" . $account['id'];
    sqlExecute($insert);

    // obtain VAT to be used
    $vat = VAT;
    if (!empty($vatid) && (strtoupper(substr($vatid, 0, 2)) != 'CZ'))
    {
      $vat = 0.0;
    }

    // obtain cart items and their price
    $items = $cart->getItems();
    $pricetotal = 0;
    $pricetotalvat = 0;
    foreach($items as $item)
    {
      $productuuid =  $item['productuuid'];
      $name =         $item['name'];
      $subscription = $item['subscription'];
      $months =       $item['months'];
      $quantity =     $item['quantity'];
      $price =        $item['rawprice'];
      $rowprice =     $item['rawpricerow'];

      $pricetotal += $rowprice;
      $pricetotalvat += $rowprice * (1 + $vat);

      if (empty($months))
      {
        $label = $name;
      }
      else
      {
        // create invoice item label
        $label = $this->productLabel($name, $subscription, $months);

        // create purchase item
        $insert = "INSERT INTO PurchaseItem (PurchaseGuid, ProductShopGuid, Quantity) VALUES (" .
                  "UNHEX('" . $purchaseguid . "'), " .
                  "UNHEX('" . $productuuid . "'), " .
                  $quantity . ")";
        sqlExecute($insert);
      }

      // create proforma invoice item
      $insert = "INSERT INTO InvoiceItem (InvoiceGuid, Label, Quantity, Price, Vat) VALUES (" .
                "UNHEX('" . $this->invoiceguid . "'), " .
                "'" . $label . "', " .
                $quantity . ", " .
                $price . ", " .
                $vat . ")";
      sqlExecute($insert);
  }
/*    $select = "SELECT ci.Quantity AS Quantity, HEX(ci.ProductShopGuid) AS ProductShopGuid, p.Name, p.BoxUrl, ps.Subscription, " .
              "ps.Months AS Months, pp.Price FROM " .
              "CartItem ci LEFT OUTER JOIN ProductShop ps ON ci.ProductShopGuid=ps.Guid " .
              "LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
              "LEFT OUTER JOIN ProductPrice pp ON (pp.PricelistId=" . $this->pricelistid . " AND ps.Guid=pp.ProductShopGuid AND pp.MinLicenses<=ci.Quantity AND pp.MaxLicenses>=ci.Quantity) " .
              "WHERE ci.UserSessionGuid=UNHEX('" . $session['id'] . "')";
    $result = sqlSelect($select);

    $couponRow = null;
    $pricetotal = 0;
    $pricetotalvat = 0;
    $row = sqlFetchRow($result);

    // TODO: implement some better handling for the form re-submitting
    if (empty($row))
    {
      sqlFreeResult($result);
      sqlRollbackTransaction();

      // TODO: show some error message
      return '';
    }

    while (!empty($row))
    {
      // obtain cart item information
      $quantity =     $row['Quantity'];
      $productguid =  strtolower($row['ProductShopGuid']);
      $name =         $row['Name'];
      $boxurl =       $row['BoxUrl'];
      $subscription = $row['Subscription'];
      $months =       $row['Months'];
      $price =        $row['Price'];

      if ($productguid == '87a5b7a4700b417394a78c32eb73b90a')
      {
        $couponRow = $row;
      }
      else
      {
        $rowprice = $quantity * $price;
        $pricetotal += $rowprice;
        $pricetotalvat += $rowprice * (1 + $vat);

        // create purchase item
        $insert = "INSERT INTO PurchaseItem (PurchaseGuid, ProductShopGuid, Quantity) VALUES (" .
                  "UNHEX('" . $purchaseguid . "'), " .
                  "UNHEX('" . $productguid . "'), " .
                  $quantity . ")";
        sqlExecute($insert);

        // create invoice item label
        $label = $this->productLabel($name, $subscription, $months);

        // create proforma invoice item
        $insert = "INSERT INTO InvoiceItem (InvoiceGuid, Label, Quantity, Price, Vat) VALUES (" .
                  "UNHEX('" . $this->invoiceguid . "'), " .
                  "'" . $label . "', " .
                  $quantity . ", " .
                  $price . ", " .
                  $vat . ")";
        sqlExecute($insert);
      }

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    // insert discount item
    if (!empty($couponRow))
    {
      $discount = 0.3;

      $label =    $couponRow['Name'];
      $quantity = 1;
      $price =    -$discount * $pricetotal;

      $insert = "INSERT INTO InvoiceItem (InvoiceGuid, Label, Quantity, Price, Vat) VALUES (" .
                "UNHEX('" . $this->invoiceguid . "'), " .
                "'" . $label . "', " .
                $quantity . ", " .
                $price . ", " .
                $vat . ")";
      sqlExecute($insert);

      $pricetotal += $price;
      $pricetotalvat += $price * (1 + $vat);
    }*/

    // remove cart content
    $cart->empty();
    sqlCommitTransaction();

    // generate invoice PDF
    $pdfgenerator = new invoice($this->invoiceguid);
    $email = $pdfgenerator->receiver['Email'];
    $firstname = $pdfgenerator->receiver['FirstName'];
    $lastname = $pdfgenerator->receiver['LastName'];
    $pdf = $pdfgenerator->updatePdf();

    // send e-mail to the customer
    $to[$email] = $firstname . " " . $lastname;
    $params['%SYMBOL%'] = $orderId;
    $params['%PRICE%'] = frontendMoney($pricetotalvat);
    $attachments['proforma-' . $orderId . '.pdf'] = $pdf;
    mailSendTemplate($to, 'order', $session['langid'], $params, $attachments);

    return $this->invoice();
  }

  private function invoice(): string
  {
    // obtain invoice contact
    $select = "SELECT Id, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State, Country, " .
              "IssueDate, VatDate, ExpireDate, " .
              "RegistrationId, VatId " .
              "FROM Invoice " .
              "WHERE Guid=UNHEX('" . $this->invoiceguid . "')";
    $result = sqlSelect($select);

    $contact = sqlFetchRow($result);
    if (empty($contact))
    {
      // TODO: end processing
    }

    // obtain invoice contact information
    $invoiceid =      $contact['Id'];
    $email =          $contact['Email'];
    $phone =          $contact['Phone'];
    $firstname =      $contact['FirstName'];
    $lastname =       $contact['LastName'];
    $company =        $contact['Company'];
    $street =         $contact['Street'];
    $city =           $contact['City'];
    $zip =            $contact['Zip'];
    $state =          $contact['State'];
    $country =        $contact['Country'];
    $registrationid = $contact['RegistrationId'];
    $vatid =          $contact['VatId'];
    $issuedate =      $contact['IssueDate'];
    $vatdate =        $contact['VatDate'];
    $expiredate =     $contact['ExpireDate'];
    sqlFreeResult($result);

    $issuer = [
      'Email' => E_MAIL,
      'Phone' => PHONE,
      'FirstName' => FIRST_NAME,
      'LastName' => LAST_NAME,
      'Company' => COMPANY,
      'Street' => STREET,
      'Zip' => ZIP,
      'City' => CITY,
      'Country' => COUNTRY,
      'AccountCZ' => ACCOUNT_CZ,
//      'AccountSK' => ACCOUNT_SK,
      'IBAN' => IBAN,
      'BIC' => BIC,
    ];

    // show invoice items
    $select = "SELECT Label, Quantity, Price, Vat FROM InvoiceItem WHERE " .
              "InvoiceGuid=UNHEX('" . $this->invoiceguid . "') ORDER BY Id ASC";
    $result = sqlSelect($select);

    $items = [];
    $pricetotal = 0;
    $pricetotalvat = 0;
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      // obtain item information
      $label =    $row['Label'];
      $quantity = $row['Quantity'];
      $price =    $row['Price'];
      $vat =      $row['Vat'];

      $pricerow = $quantity * $price;
      $pricetotal += $pricerow;
      $pricetotalvat += $pricerow * (1 + $vat);

      $item =[
        'label' => $label,
        'quantity' => frontendQuantity($quantity),
        'price' => frontendMoney($price),
      ];
      array_push($items, $item);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $url = $this->links['DownloadInvoice'] . '/' . strtolower($this->invoiceguid);
    $this->downloadurl = $url;

    $invoice = [
      'id' =>         $invoiceid,
      'issuedate' =>  frontendDate($issuedate),
      'expiredate' => frontendDate($expiredate),
      'total' =>      frontendMoney($pricetotal),
      'totalvat' =>   frontendMoney($pricetotalvat),
      'items' =>      $items,
      'url' =>        $url
    ];

    $args = [
      'invoice' => $invoice,
      'issuer' => $issuer,
      'contact' => $contact
    ];

    return $this->renderTemplate('shop/3-order.html.twig', $args);
  }
}
$page = new PageShopOrder();
?>