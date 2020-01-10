<?php

// account.activitymon.com/shop.php
$scriptid = 11;

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

include_once '../../frontend.php';
include_once '../../invoice.php';
include_once '../../confirmation.php';

function licenseType($subscription, $months)
{
  if ($subscription)
  {
    switch ($months) {
    case 12: return frontendText('Subscription12');
    case 6:  return frontendText('Subscription6');
    case 3:  return frontendText('Subscription3');
    case 1:  return frontendText('Subscription1');
    }

    // TODO: terminate processing
    return "";
  }

  return frontendText('ActivationKey');
}

function productLabel($name, $subscription, $months)
{
  return $name . ", " . licenseType($subscription, $months);
}

class frontendShop extends frontendPage
{
  private $show = '';
  private $pricelistid = 0;
  private $invoiceguid = '';
  private $errormsg = '';

  public function initialize()
  {
    $this->texts['AgreeTerms'] = '';

    // obtain id of the current pricelist
    $select = 'SELECT Id FROM Pricelist WHERE ValidFrom<=CURDATE() ORDER BY ValidFrom DESC LIMIT 1';
    $this->pricelistid = sqlSelectId($select);

    frontendLoadHtml($this->texts);
  }

  public function title()
  {
    return frontendText('Shop');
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
      $product = $environment->getParam('product');
      $quantity = $environment->getParam('quantity');

      // insert record into the cart
      $guid = $environment->generateUuid();
      $insert = "INSERT INTO CartItem (Guid, UserSessionGuid, ProductShopGuid, Quantity) VALUES (" .
                "UNHEX('" . $guid . "'), " .
                "UNHEX('" . $session['id'] . "'), " .
                "UNHEX('" . $product . "'), " .
                $quantity . ")";
      sqlExecute($insert);

      // update cart total
      sessionUpdateCart();
//      $this->updateCartTotal();

      // TODO: redirect will be better
      $this->show = 'cart';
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
      $purchaseguid = actmonPurchase('activitymon.com', 0, $account['id']);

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
                $GLOBALS['sessionlangid'] . ", " .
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

      $pricetotal = 0;
      $pricetotalvat = 0;
      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        // obtain cart item information
        $quantity =     $row['Quantity'];
        $productguid =  $row['ProductShopGuid'];
        $name =         $row['Name'];
        $boxurl =       $row['BoxUrl'];
        $subscription = $row['Subscription'];
        $months =       $row['Months'];
        $price =        $row['Price'];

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
        $label = productLabel($name, $subscription, $months);

        // create proforma invoice item
        $insert = "INSERT INTO InvoiceItem (InvoiceGuid, Label, Quantity, Price, Vat) VALUES (" .
                  "UNHEX('" . $this->invoiceguid . "'), " .
                  "'" . $label . "', " .
                  $quantity . ", " .
                  $price . ", " .
                  $vat . ")";
        sqlExecute($insert);

        $row = sqlFetchRow($result);
      }
      sqlFreeResult($result);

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
      mailSendTemplate($to, 'order', $GLOBALS['sessionlangid'], $params, $attachments);
  
      $this->show = 'invoice';
      return;
    }

    // call parent implementation
    frontendPage::handleAction($action);
  }

  public function generateBody()
  {
    global $environment;

    if ($this->show == '')
    {
      $this->show = $environment->getParam('show');
    }

    switch ($this->show) {

    case 'cart':
      $this->cartContent();
      break;

    case 'account':
      $this->account();
      break;

    case 'accountsent':
      frontendEchoText('ConfirmationSent');
      break;

    case 'contact':
      $this->contact();
      break;

    case 'invoice':
      $this->invoice();
      break;

    default:
      frontendEchoText('ShareIt');
      $this->productCategory(1);
      $this->productCategory(2);
//      $this->productCategory(3);
      break;

    }
  }

  private function generateprice($price, $langid)
  {
    $pricevat = round($price * (1 + VAT), 2, PHP_ROUND_HALF_UP);
    return "<td>" . frontendMoney($pricevat, $langid) . " " . frontendText('WithVat') . "<br />" .
    frontendMoney($price, $langid) . " " . frontendText('WithoutVat') . "</td>";
  }
  
  private function productCategory($category)
  {
?>
<table class="invisible"><tr>
<?php

    // show available products
    $select = "SELECT HEX(Guid) AS Guid, p.Name AS Name, ps.Subscription, ps.Months, p.ProductUnitId, p.BoxUrl AS BoxUrl " .
              "FROM ProductShop ps LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
//              "LEFT OUTER JOIN SetupProduct sp ON p.SetupProductId=sp.Id " .
              "WHERE ps.Enabled=1 AND p.ProductCategoryId=" . $category . " " .
              "ORDER BY Subscription DESC, Months DESC";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    if (!empty($row))
    {
      $count = 0;
      do {

        // obtain product data
        $guid = $row['Guid'];
        $name = $row['Name'];
        $subscription = $row['Subscription'];
        $months = $row['Months'];
        $unitid = $row['ProductUnitId'];
        $boxurl = $row['BoxUrl'];

        // obtain name of the product
        $label = productLabel($name, $subscription, $months);

        // obtain product updates
        $params['%MONTHS%'] = $months;
        $params['%UPDATES%'] = frontendText('Months', $params);

        // obtain product validity
        if ($subscription)
        {
          $params['%VALIDITY%'] = $params['%UPDATES%'];
        }
        else
        {
          $params['%VALIDITY%'] = frontendText('NeverExpires');
        }
?>
<td class="invisible"><table class="product">
<tr><th><?php echo($label); ?></th></tr>
<tr><td><img src="<?php echo($boxurl); ?>" /></td></tr>
<tr><td><?php frontendEchoText('Validity', $params); ?></td></tr>
<tr><td><?php frontendEchoText('Updates', $params); ?></td></tr>
<?php
        // generate product prices table
        $select = "SELECT Price, MinLicenses, MaxLicenses FROM ProductPrice " .
                  "WHERE PricelistId=" . $this->pricelistid . " AND ProductShopGuid=UNHEX('" . $guid . "') " .
                  "ORDER BY MinLicenses ASC";
        $priceresult = sqlSelect($select);

        $pricelist = "";
        $min = NULL;
        $max = NULL;

        $pricerow = sqlFetchRow($priceresult);
        while (!empty($pricerow))
        {
          // obtain price details
          $price = $pricerow['Price'];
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

          $pricelist .= "<tr><td>" . $minlicenses;
          if ($minlicenses != $maxlicenses)
          {
            $pricelist .= " - " . $maxlicenses;
          }
          $pricelist .= " " . frontendUnits($maxlicenses, $unitid) . "</td>";

          $pricelist .= $this->generateprice($price, $GLOBALS['sessionlangid']);
/*          if ($GLOBALS['sessiondiscount'] > 0)
          {
            $pricelist .= $this->generateprice($price * (1 - $GLOBALS['sessiondiscount']), $GLOBALS['sessionlangid']);
          }*/
          $pricelist .= "</tr>\n";

          $pricerow = sqlFetchRow($priceresult);
        }
?>
<tr><td>
<form action="/shop.php" method="post">
  <input type="hidden" id="action" name="action" value="tocart" />
  <input type="hidden" id="product" name="product" value="<?php echo($guid); ?>" />
  <input type="number" id="quantity" name="quantity" min="<?php echo($min); ?>" max="<?php echo($max); ?>" value="<?php echo($min); ?>" />
  <input type="submit" value="<?php frontendEchoText('ToCart'); ?>" />
</form>
</td></tr>
<tr><td><table><caption><?php frontendEchoText('PricePerLicense'); ?></caption>
<?php
     echo($pricelist);
?>
</table></td></tr>
</table></td>
<?php
        // just 3 products on the line
        $count = $count + 1;
        if (($count % 3) == 0)
        {
          echo("</tr><tr>\n");
        }

        $row = sqlFetchRow($result);
      } while (!empty($row));
    }
    sqlFreeResult($result);

    echo("</tr></table>\n");
  }

  private function cartContent()
  {
    global $session;

    frontendEchoText('ShareIt');

    $select = "SELECT HEX(ci.Guid) AS Guid, ci.Quantity AS Quantity, p.Name, p.BoxUrl, ps.Subscription, ps.Months AS Months, " .
              "pp.Price FROM " .
              "CartItem ci LEFT OUTER JOIN ProductShop ps ON ci.ProductShopGuid=ps.Guid " .
              "LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
              "LEFT OUTER JOIN ProductPrice pp ON (pp.PricelistId=" . $this->pricelistid . " AND ps.Guid=pp.ProductShopGuid AND pp.MinLicenses<=ci.Quantity AND pp.MaxLicenses>=ci.Quantity) " .
              "WHERE ci.UserSessionGuid=UNHEX('" . $session['id'] . "')";
    $result = sqlSelect($select);

    $pricetotal = 0;
    $pricetotalvat = 0;
    $row = sqlFetchRow($result);

    echo("<img src='https://static.activitymon.com/img/cart/128.png' align='left' width='60' />");
    if (empty($row))
    {
      echo("<h3>" . frontendText('EmptyCart') . "</h3>\n");
    }
    else
    {
      echo("<h3>" . frontendMoney($GLOBALS['session']['carttotal'] * (1 + VAT)) . " " . frontendText('WithVat') . "<br />" .
      frontendMoney($GLOBALS['session']['carttotal']) . " " . frontendText('WithoutVat') . "</h3><br />\n");

      echo("<div class='cart'><table class='cart'>\n");

      do {
        // obtain cart item information
        $guid =         $row['Guid'];
        $quantity =     $row['Quantity'];
        $name =         $row['Name'];
        $boxurl =       $row['BoxUrl'];
        $subscription = $row['Subscription'];
        $months =       $row['Months'];
        $price =        $row['Price'];
  
        echo("<tr class='cart'><td><div class='delcart'><a href='/shop.php?action=delete&item=" . $guid . "'>");
        echo("<img src='https://static.activitymon.com/img/delete.png' alt='" . $name . "' /></a></td></div>\n");
        echo("<td><img class='cart' src='" . $boxurl . "' /></td>\n");
        echo("<td>" . $name . "</td><td>" . $quantity . "</td>\n");
  
        $pricerow = $quantity * $price;
        $pricevat = $pricerow * (1 + VAT);
        echo("<td>" . frontendMoney($price) . "</td><td>" . frontendMoney($pricerow) . "</td><td>" . frontendMoney($pricevat) . "</td></tr>\n");
  
        $pricetotal += $pricerow;
        $pricetotalvat += $pricevat;
  
        $row = sqlFetchRow($result);
      } while (!empty($row));
?>
    </table></div>

    <table class="invisible"><tr class="invisible"><td class="invisible" width="10"><form action="/shop.php" method="get">
      <input type="submit" value="<?php frontendEchoText('BackToShop'); ?>" />
    </form></td>
    <td class="invisible" width="800"></td>
    <td class="invisible" width="10"><form action="/shop.php" method="get">
      <input type="hidden" name="action" id="action" value="account" />
      <input type="submit" value="<?php frontendEchoText('InvoiceContacts'); ?>" />
    </form></td></tr></table>
<?php
    }
    sqlFreeResult($result);
  }

  private function account()
  {
?>
<form action="/shop.php?action=login" method="post"><table class="invisible"><tr class="invisible">

<td class="invisible"><img src="<?php echo(STATIC_ROOT); ?>login.png" width="92" height="92" /></td>

<td class="invisible">
  <table class="invisible">
    <tr class="invisible"><td class="invisible"><?php frontendEchoText('LoginName'); ?>:</td><td class="invisible"><input type="text" name="user" /></td></tr>
    <tr class="invisible"><td class="invisible"><?php frontendEchoText('Password'); ?>:</td><td class="invisible"><input type="password" name="password" /></td></tr>
  </table>

</td></tr></table>

<table class="invisible"><tr class="invisible"><td class="invisible" width="10"><input type="submit" value="<?php frontendEchoText('BackToCart'); ?>" formaction="/shop.php?show=cart" /></td>
<td class="invisible" width="800"></td>
<td class="invisible" width="10"><input type="submit" value="<?php frontendEchoText('Login'); ?>" /></td></tr></table>
</form>

<br /><br />
<?php frontendEchoText('RegisterDescription'); ?>

<form action="/shop.php?action=register" method="post"><table class="invisible"><tr class="invisible">

<td class="invisible"><img src="<?php echo(STATIC_ROOT); ?>login.png" width="92" height="92" /></td>

<td class="invisible">
  <table class="invisible">
    <tr class="invisible"><td class="invisible"><table class="invisible">
      <tr class="invisible"><td class="invisible"><?php frontendEchoText('LoginName'); ?>:</td><td class="invisible"><input type="text" name="user" /></td></tr>
      <tr class="invisible"><td class="invisible"><?php frontendEchoText('Password'); ?>:</td><td class="invisible"><input type="password" name="password" /></td></tr>
      <tr class="invisible"><td class="invisible"><?php frontendEchoText('Password2'); ?>:</td><td class="invisible"><input type="password" name="password2" /></td></tr>
    </table></td></tr>

    <tr><td class="invisible"><input type="submit" value="<?php frontendEchoText('Register'); ?>" /></td></tr>
  </table>

</td></tr></table>
<?php
  }

  private function contact()
  {
    global $account;

    frontendEchoText('EnterContacts');

    if (!empty($this->errormsg))
    {
      // TODO: mark the text as the error
      echo($this->errormsg);
    }

    $select = "SELECT InvoiceEmail, InvoicePhone, InvoiceFirstName, InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, " .
              "InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId, InvoiceVatId " .
              "FROM Account WHERE Id=" . $account['id'];
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    if (!empty($row))
    {
      // obtain account invoicing information
      $email =          $row['InvoiceEmail'];
      $phone =          $row['InvoicePhone'];
      $firstname =      $row['InvoiceFirstName'];
      $lastname =       $row['InvoiceLastName'];
      $company =        $row['InvoiceCompany'];
      $street =         $row['InvoiceStreet'];
      $city =           $row['InvoiceCity'];
      $zip =            $row['InvoiceZip'];
      $state =          $row['InvoiceState'];
      $country =        $row['InvoiceCountry'];
      $registrationid = $row['InvoiceRegistrationId'];
      $vatid =          $row['InvoiceVatId'];
?>
<form action="/shop.php?action=invoice" method="post">
<?php
      $this->invoiceContact($row, ' *');
      echo("<input type='checkbox' name='terms' id='terms' value='agree' /><a href='/page.php?path=obchod/obchodni-podminky' target='_blank'>" . $this->texts['AgreeTerms'] . "</a>*<br />\n");
      frontendEchoText('FieldRequired');
?>
<table class="invisible"><tr class="invisible"><td class="invisible" width="10"><input type="submit" value="<?php frontendEchoText('BackToCart'); ?>" formaction="/shop.php?show=cart" /></td>
<td class="invisible" width="800"></td>
<td class="invisible" width="10"><input type="submit" value="<?php frontendEchoText('Order'); ?>" /></td></tr></table>
<!-- <input type="hidden" name="action" id="action" value="invoice" /> -->
</form>
<?php
      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
  }

  private function invoice()
  {
    // obtain invoice contact
    $select = "SELECT Id, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State, Country, " .
              "IssueDate, VatDate, ExpireDate, " .
              "RegistrationId, VatId " .
              "FROM Invoice " .
              "WHERE Guid=UNHEX('" . $this->invoiceguid . "')";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    if (empty($row))
    {
      // TODO: end processing
    }

    // obtain invoice contact information
    $invoiceid =      $row['Id'];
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
    $issuedate =      $row['IssueDate'];
    $vatdate =        $row['VatDate'];
    $expiredate =     $row['ExpireDate'];
    sqlFreeResult($result);

    $texts = array (
//      'Invoice'         => '',
      'InvoiceProforma' => '',
      'Provider'        => '',
      'Customer'        => '',
      'PaymentTransfer' => '',
      'BankAccountCZ'   => '',
      'BankAccountSK'   => '',
      'VariableSymbol'  => '',
      'IssueDate'       => '',
//      'VatDate'         => '',
      'ExpireDate'      => ''
    );
    frontendLoadHtml($texts/*, $this->langid*/);

    // generate invoice header
    echo($texts['InvoiceProforma'] . " " . $invoiceid . "<br />\n");
?>
<table>

<tr><td width="50">
<?php
    echo($texts['Provider'] . "<br />\n");
    echo(E_MAIL . "<br />\n");
    echo(PHONE . "<br />\n");
    echo(FIRST_NAME . " " . LAST_NAME . ", " . COMPANY . "<br />\n");
    echo("<br />\n");
    echo(STREET . "<br />\n");
    echo(ZIP . " " . CITY . "<br />\n");
    echo("<br />\n");
    echo(COUNTRY . "<br />\n");
?>
</td>

<td width="50">
<?php
    echo($texts['Customer'] . "<br />\n");
    echo($email . "<br />\n");
    echo($phone . "<br />\n");
    echo($firstname . " " . $lastname . "<br />\n");
    echo($company . "<br />\n");
    echo($street . "<br />\n");
    echo($zip . " " . $city . "<br />\n");
    echo($state . "<br />\n");
    echo($country . "<br />\n");
//    echo($registrationid . "<br />\n");
//    echo($vatid . "<br />\n");
?> 
</td></tr>

<tr><td width="50">
<?php
    echo($texts['PaymentTransfer'] . "<br />\n");
    echo($texts['BankAccountCZ'] . ": " . ACCOUNT_CZ . "<br />\n");
//    echo($texts['BankAccountSK'] . ": " . ACCOUNT_SK . "<br />\n");
    echo("IBAN: " . IBAN . "<br />\n");
    echo("BIC: " . BIC . "<br />\n");
    echo($texts['VariableSymbol'] . ": " . $invoiceid . "\n");
?>
</td>

<td width="50">
<?php
    echo($texts['IssueDate'] . ": " . frontendDate($issuedate) . "<br />\n");
    echo(/*$texts['VatDate'] . ": " . frontendDate($issuedate) .*/ "<br />\n");
    echo($texts['ExpireDate'] . ": " . frontendDate($expiredate) . "<br />\n");
?>
</td></tr>

</table>
<?php
    // show invoice items
    $select = "SELECT Label, Quantity, Price, Vat FROM InvoiceItem WHERE InvoiceGuid=UNHEX('" . $this->invoiceguid . "')";
    $result = sqlSelect($select);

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
      echo($label . " " . frontendQuantity($quantity) . " " . frontendMoney($price) . "<br />\n");

      $pricetotal += $pricerow;
      $pricetotalvat += $pricerow * (1 + $vat);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    echo(frontendMoney($pricetotal) . " " . frontendMoney($pricetotalvat) . "<br />\n");

    $url = '/generator.php?action=invoice&guid=' . $this->invoiceguid;
    echo("<a href='" . $url . "'>" . frontendText('DownloadPdf') . "</a>");
    $this->downloadurl = $url;
  }
}

$page = new frontendShop();

include_once '../../frontend-session.php';
?>
