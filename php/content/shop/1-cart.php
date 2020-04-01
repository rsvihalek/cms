<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../confirmation.php');

class PageShopCart extends PageShopBase
{
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

    $this->links['Shop'] = '';
    $this->links['ShopCartRemove'] = '';
    $this->links['ShopContact'] = '';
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
    global $cart;
    global $session;
    global $environment;

    // handle "add to cart" action
    if ($action == 'tocart')
    {
      // obtain request parameters
      $productUuid = $environment->getParam('product');
      $quantity = $environment->getParam('quantity');

      $cart->addItem($productUuid, $quantity);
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
      }
      else
      {
        $couponUuid = $row['Uuid'];
        $cart->addItem($couponUuid);
      }
      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }

  protected function generateBody(): string
  {
    global $cart;

    $cartargs = [
      'totalvat' => frontendMoney($cart->totalvat),
      'total' =>    frontendMoney($cart->total),
      'items' =>    $cart->getItems()
    ];

    $args = [
      'cart' => $cartargs
    ];
    return $this->renderTemplate('shop/1-cart.html.twig', $args);
  }
}
$page = new PageShopCart();
?>