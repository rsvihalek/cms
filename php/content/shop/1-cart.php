<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../confirmation.php');

class PageShopCart extends PageShopBase
{
  private $invoiceguid = '';
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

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

  protected function generateBody(): string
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
}
$page = new PageShopCart();
?>