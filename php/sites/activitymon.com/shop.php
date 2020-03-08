<?php
include_once '../../pageobsolete.php';
include_once '../../invoice.php';
include_once '../../confirmation.php';

class frontendShop extends PageObsoleteContact
{
  private $show = '';
  private $pricelistid = 0;
  private $invoiceguid = '';
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct(11);

    // obtain id of the current pricelist
    $select = 'SELECT Id FROM Pricelist WHERE ValidFrom<=CURDATE() ORDER BY ValidFrom DESC LIMIT 1';
    $this->pricelistid = sqlSelectId($select);

    $this->texts['AgreeTerms'] = '';
    $this->texts['ApplyCoupon'] = '';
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

  public function handleAction($action)
  {
    global $account;
    global $session;
    global $environment;

    // handle "add to cart" action
    if ($action == 'tocart')
    {
      // obtain request parameters
      $productUuid = $environment->getParam('product');
      $quantity = $environment->getParam('quantity');

      $this->addProductToCart($productUuid, $quantity);
      return;
    }

    // handle "remove from cart" action
    if ($action == 'delete')
    {
      // obtain request parameters
      $item = $environment->getParam('item');

      $delete = "DELETE FROM CartItem WHERE Guid=UNHEX('" . $item . "')";
      sqlExecute($delete);

      // update cart total
      sessionUpdateCart();
//      $this->updateCartTotal();

      $this->show = 'cart';
      return;
    }

    // handle account action
    if ($action == 'account')
    {
      if (sessionIsAnonymous())
      {
        $this->show = 'account';
      }
      else
      {
        $this->show = 'contact';
      }
      return;
    }

    // handle login action
    if ($action == 'login')
    {
      $user =     $environment->getParam('user');
      $password = $environment->getParam('password');

      if (sessionLogin($user, $password))
      {
        $this->show = 'contact';
      }
      else
      {
        $this->show = 'account';
      }
      return;
    }

    // handle register action
    if ($action == 'register')
    {
      $user =      $environment->getParam('user');
      $password =  $environment->getParam('password');
      $password2 = $environment->getParam('password2');

      $this->show = 'account';

      // check for already existing user
      $select = "SELECT Id FROM AccountUser WHERE Login='" . strtolower($user) . "'";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (empty($row))
      {
        if ($password == $password2)
        {
          confirmAccount($user, $password, 2, 'account-shop');

          $this->show = 'accountsent';
        }
        else
        {
          // TODO: show error to the user
        }
      }
      else
      {
//        echo('User already registered<br />');
      }
      sqlFreeResult($result);

      return;
    }

    // handle order action
    if ($action == 'invoice')
    {
      // obtain invoicing information
      $email =          $environment->getParam('email');
      $phone =          $environment->getParam('phone');
      $firstname =      $environment->getParam('firstname');
      $lastname =       $environment->getParam('lastname');
      $company =        $environment->getParam('company');
      $street =         $environment->getParam('street');
      $city =           $environment->getParam('city');
      $zip =            $environment->getParam('zip');
      $state =          $environment->getParam('state');
      $country =        $environment->getParam('country');
      $registrationid = $environment->getParam('registrationid');
      $vatid =          $environment->getParam('vatid');
      $terms =          $environment->getParam('terms');

      // update account invoice information
      $update = "UPDATE Account SET InvoiceEmail=" . sqlNullString($email) . ", " .
                "InvoiceEmail=" . sqlNullString($email) . ", " .
                "InvoicePhone=" . sqlNullString($phone) . ", " .
                "InvoiceFirstName=" . sqlNullString($firstname) . ", " .
                "InvoiceLastName=" . sqlNullString($lastname) . ", " .
                "InvoiceCompany=" . sqlNullString($company) . ", " .
                "InvoiceStreet=" . sqlNullString($street) . ", " .
                "InvoiceCity=" . sqlNullString($city) . ", " .
                "InvoiceZip=" . sqlNullString($zip) . ", " .
                "InvoiceState=" . sqlNullString($state) . ", " .
                "InvoiceCountry=" . sqlNullString($country) . ", " .
                "InvoiceRegistrationId=" . sqlNullString($registrationid) . ", " .
                "InvoiceVatId=" . sqlNullString($vatid) . " " .
                "WHERE Id=" . $account['id'];
      sqlExecute($update);

      // do nothing for empty cart
      if ($GLOBALS['session']['cartitems'] == 0)
      {
        $this->errormsg = frontendText('ErrorEmptyCart');
        $this->show = 'contact';
        return;
      }

      // check for the agreement with terms and conditions
      if (empty($terms))
      {
        $this->errormsg = frontendText('MustAgree');
        $this->show = 'contact';
        return;
      }

      // check for the required fields
      if (empty($email) || empty($firstname) || empty($lastname) || empty($street) || empty($city) || 
          empty($zip)   || empty($country))
      {
        $this->errormsg = frontendText('EmptyField');
        $this->show = 'contact';
        return;
      }

      // validate VAT Id, if provided
      if (!empty($vatid) && !actmonIsVatIdValid($vatid))
      {
        $this->errormsg = frontendText('InvalidVatId');
        $this->show = 'contact';
        return;
      }

      // create purchase record
      $purchaseguid = actmonPurchase('ActivityMon.com', 0, $account['id']);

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

      # calculate dates
      $issuedate = $environment->getCurrentDateTime();
      $expiredate = clone $issuedate;
      $expiredate->add(DateInterval::createFromDateString('14 day'));
      
      // create proforma invoice record
      $this->invoiceguid = $environment->generateUuid();
      $insert = "INSERT INTO Invoice (Guid, PurchaseGuid, Id, Type, LanguageId, IssueDate, ExpireDate, Email, Phone, FirstName, " .
                "LastName, Company, Street, City, Zip, State, Country, RegistrationId, VatId) VALUES (" .
                "UNHEX('" . $this->invoiceguid . "'), " .
                "UNHEX('" . $purchaseguid . "'), " .
                $invoiceid . ", " .
                "1, " . // proforma
                $session['langid'] . ", " .
                "'" . $issuedate->format('Y-m-d') . "', " .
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

      // obtain VAT to be used
      $vat = VAT;
      if (!empty($vatid) && (strtoupper(substr($vatid, 0, 2)) != 'CZ'))
      {
        $vat = 0.0;
      }

      // obtain cart items and their price
      $select = "SELECT ci.Quantity AS Quantity, HEX(ci.ProductShopGuid) AS ProductShopGuid, p.Name, p.BoxUrl, ps.Subscription, " .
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
      }

      // remove cart content
      $delete = "DELETE FROM CartItem WHERE UserSessionGuid=UNHEX('" . $session['id'] . "')";
      sqlExecute($delete);
      sessionUpdateCart();

      // generate invoice PDF
      $pdfgenerator = new invoice($this->invoiceguid);
      $pdf = $pdfgenerator->updatePdf();

      // send e-mail to the customer
      $to[$email] = $firstname . " " . $lastname;
      $params['%SYMBOL%'] = $invoiceid;
      $params['%PRICE%'] = frontendMoney($pricetotalvat);
      $attachments['proforma-' . $invoiceid . '.pdf'] = $pdf;
      mailSendTemplate($to, 'order', $session['langid'], $params, $attachments);
  
      $this->show = 'invoice';
      return;
    }

    if ($action == 'coupon')
    {
      $coupon = $environment->getParam('coupon');

      $accountid = sessionIsAnonymous() ? 0 : $account['id'];
      $select = "SELECT HEX(Uuid) AS Uuid FROM ShopCoupon WHERE " .
                "(Coupon='" . sqlEscapeString($coupon) . "') AND ((AccountId=" . $accountid . ") OR (AccountId IS NULL))";
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if (empty($row))
      {
        logWarning('Unknown coupon applied: ' . $coupon);
        $this->show = 'cart';
      }
      else
      {
        $couponUuid = $row['Uuid'];
        $this->addProductToCart($couponUuid, 1);
      }
      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }

  private function addProductToCart(string $productUuid, int $quantity): void
  {
    global $environment;
    global $session;

    // insert record into the cart
    $guid = $environment->generateUuid();
    $insert = "INSERT INTO CartItem (Guid, UserSessionGuid, ProductShopGuid, Quantity) VALUES (" .
              "UNHEX('" . $guid . "'), " .
              "UNHEX('" . $session['id'] . "'), " .
              "UNHEX('" . $productUuid . "'), " .
              ((string) $quantity) . ")";
    sqlExecute($insert);

    // update cart total
    sessionUpdateCart();

    $this->show = 'cart';
  }

  private function licenseType($subscription, $months): string
  {
    if ($subscription)
    {
      switch ($months) {
      case 12: return $this->texts['Subscription12'];
      case 6:  return $this->texts['Subscription6'];
      case 3:  return $this->texts['Subscription3'];
      case 1:  return $this->texts['Subscription1'];
      }
  
      // TODO: terminate processing
      return "";
    }
  
    return $this->texts['ActivationKey'];
  }
  
  private function productLabel($name, $subscription, $months): string
  {
    return $name . ", " . $this->licenseType($subscription, $months);
  }
  
  protected function generateBody(): string
  {
    global $environment;

    if ($this->show == '')
    {
      $this->show = $environment->getParam('show');
    }

    switch ($this->show) {

    case 'cart':
      $output = $this->cartContent();
      break;

    case 'account':
      $output = $this->account();
      break;

    case 'accountsent':
      $output = $this->texts['ConfirmationSent'];
      break;

    case 'contact':
      $output = $this->contact();
      break;

    case 'invoice':
      $output = $this->invoice();
      break;

    default:
      $output = $this->products();
      break;

    }

    return $output;
  }

  private function products(): string
  {
    $categories = [
      $this->productCategory(1),
      $this->productCategory(2),
  //    $this->productCategory(3)
    ];

    $args = [
      'categories' => $categories
    ];

    return $this->renderTemplate('shop/products.html.twig', $args);
  }

  private function generatePrice($price, $langid): string
  {
    $pricevat = round($price * (1 + VAT), 2, PHP_ROUND_HALF_UP);
    return frontendMoney($pricevat, $langid) . " " . $this->texts['WithVat'] . "<br />" .
           frontendMoney($price, $langid) . " " . $this->texts['WithoutVat'];
  }
  
  private function productCategory(int $categoryid)
  {
    global $session;

    $categoryrows = [];
    
    // show available products
    $select = "SELECT HEX(Guid) AS Guid, p.Name AS Name, ps.Subscription, ps.Months, p.ProductUnitId, p.BoxUrl AS BoxUrl " .
              "FROM ProductShop ps LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
//              "LEFT OUTER JOIN SetupProduct sp ON p.SetupProductId=sp.Id " .
              "WHERE ps.Enabled=1 AND p.ProductCategoryId=" . $categoryid . " " .
              "ORDER BY Subscription DESC, Months DESC, ProductId ASC";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    if (!empty($row))
    {
      $categoryrow = [];
      do {

        // obtain product data
        $guid = $row['Guid'];
        $name = $row['Name'];
        $subscription = $row['Subscription'];
        $months = $row['Months'];
        $unitid = $row['ProductUnitId'];
        $boxurl = $row['BoxUrl'];

        // obtain name of the product
        $label = $this->productLabel($name, $subscription, $months);

        // obtain product updates
        $params['%MONTHS%'] = $months;
        $months = $this->texts['Months'];
        actmonReplace($months, $params);
        $params['%UPDATES%'] = $months;

        // obtain product validity
        if ($subscription)
        {
          $params['%VALIDITY%'] = $params['%UPDATES%'];
        }
        else
        {
          $params['%VALIDITY%'] = $this->texts['NeverExpires'];
        }

        $validity = $this->texts['Validity'];
        actmonReplace($validity, $params);

        $updates = $this->texts['Updates'];
        actmonReplace($updates, $params);

        // generate product prices table
        $select = "SELECT Price, MinLicenses, MaxLicenses FROM ProductPrice " .
                  "WHERE PricelistId=" . $this->pricelistid . " AND ProductShopGuid=UNHEX('" . $guid . "') " .
                  "ORDER BY MinLicenses ASC";
        $priceresult = sqlSelect($select);

        $pricelist = [];
        $min = null;
        $max = null;

        $pricerow = sqlFetchRow($priceresult);
        while (!empty($pricerow))
        {
          // obtain price details
          $price =       $pricerow['Price'];
          $minlicenses = $pricerow['MinLicenses'];
          $maxlicenses = $pricerow['MaxLicenses'];

          if (empty($min) || ($min > $minlicenses))
          {
            $min = $minlicenses;
          }
          if (empty($max) || ($max < $maxlicenses))
          {
            $max = $maxlicenses;
          }

          $pricelistrow = [
            'min' => $minlicenses,
            'max' => $maxlicenses,
            'units' => $this->texts[frontendUnits($maxlicenses, $unitid)],
            'amount' => $this->generatePrice($price, $session['langid'])
          ];
          array_push($pricelist, $pricelistrow);

          $pricerow = sqlFetchRow($priceresult);
        }

        // just 3 products on the line
        if (count($categoryrow) >= 3)
        {
          array_push($categoryrows, $categoryrow);
          $categoryrow = [];
        }

        $product = [
          'label' =>     $label,
          'boxurl' =>    $boxurl,
          'guid' =>      $guid,
          'min' =>       $min,
          'max' =>       $max,
          'validity' =>  $validity,
          'updates' =>   $updates,
          'pricelist' => $pricelist
        ];
        array_push($categoryrow, $product);

        $row = sqlFetchRow($result);
      } while (!empty($row));

      array_push($categoryrows, $categoryrow);
    }
    sqlFreeResult($result);

    $category = [
      'rows' => $categoryrows
    ];
    return $category;
  }

  private function cartContent(): string
  {
    global $session;

    $items = [];

    $select = "SELECT HEX(ci.Guid) AS Guid, ci.Quantity AS Quantity, p.Name, p.BoxUrl, ps.Subscription, ps.Months AS Months, " .
              "pp.Price, HEX(ps.Guid) AS ProductShopUuid FROM " .
              "CartItem ci LEFT OUTER JOIN ProductShop ps ON ci.ProductShopGuid=ps.Guid " .
              "LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
              "LEFT OUTER JOIN ProductPrice pp ON (pp.PricelistId=" . $this->pricelistid . " AND ps.Guid=pp.ProductShopGuid AND pp.MinLicenses<=ci.Quantity AND pp.MaxLicenses>=ci.Quantity) " .
              "WHERE ci.UserSessionGuid=UNHEX('" . $session['id'] . "')";
    $result = sqlSelect($select);

    $pricetotal = 0;
    $pricetotalvat = 0;
    $row = sqlFetchRow($result);

    $couponRow = null;
    while (!empty($row))
    {
      // obtain cart item information
      $guid =         $row['Guid'];
      $quantity =     $row['Quantity'];
      $name =         $row['Name'];
      $boxurl =       $row['BoxUrl'];
      $subscription = $row['Subscription'];
      $months =       $row['Months'];
      $price =        $row['Price'];
      $productUuid =  strtolower($row['ProductShopUuid']);
  
      // check for discount coupon
      if ($productUuid == '87a5b7a4700b417394a78c32eb73b90a')
      {
        $couponRow = $row;
      }
      else
      {
        $pricerow = $quantity * $price;
        $pricevat = $pricerow * (1 + VAT);
  
        $item = [
          'name' =>     $name,
          'guid' =>     $guid,
          'boxurl' =>   $boxurl,
          'quantity' => $quantity,
          'price' =>    frontendMoney($price),
          'pricevat' => frontendMoney($pricevat),
          'pricerow' => frontendMoney($pricerow)
        ];
        array_push($items, $item);
  
        $pricetotal += $pricerow;
        $pricetotalvat += $pricevat;
      }

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    // show applied discount
    if (!empty($couponRow))
    {
      $discount = 0.3;

      $guid =     $couponRow['Guid'];
      $quantity = 1;
      $name =     $couponRow['Name'];
      $boxurl =   $couponRow['BoxUrl'];
      $price =    -$pricetotal * $discount;
      $pricerow = $quantity * $price;
      $pricevat = $pricerow * (1 + VAT);

      $item = [
        'name' =>     $name,
        'guid' =>     $guid,
        'boxurl' =>   $boxurl,
        'quantity' => $quantity,
        'price' =>    frontendMoney($price),
        'pricevat' => frontendMoney($pricevat),
        'pricerow' => frontendMoney($pricerow)
      ];
      array_push($items, $item);
    }

    $cart = [
      'totalvat' => frontendMoney($session['carttotal'] * (1 + VAT)),
      'total' =>    frontendMoney($session['carttotal']),
      'items' =>    $items
    ];

    $args = [
      'cart' => $cart
    ];
    return $this->renderTemplate('shop/cart.html.twig', $args);
  }

  private function account(): string
  {
    $args = [];
    return $this->renderTemplate('shop/account.html.twig', $args);
  }

  private function contact(): string
  {
    global $account;

    $select = "SELECT InvoiceEmail, InvoicePhone, InvoiceFirstName, InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, " .
              "InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId, InvoiceVatId " .
              "FROM Account WHERE Id=" . $account['id'];
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $args = [
      'errormsg' => $this->errormsg, // TODO: mark the text as the error
      'contact' => $this->invoiceContact($row, ' *')
    ];
    return $this->renderTemplate('shop/contact.html.twig', $args);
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

    return $this->renderTemplate('shop/invoice.html.twig', $args);
  }
}
function pageCreate()
{
  return new frontendShop();
}

pageProcess();
?>
