<?php
/*
 *  Shopping cart page
 *
 *  (c) Copyright 2019 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../confirmation.php');

class PageShopCart extends PageShopBase
{
  public function __construct()
  {
    parent::__construct();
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
      $currentdatetime = $environment->getCurrentDateTime();
      $select = sprintf("SELECT HEX(Uuid) AS Uuid FROM ShopCoupon " .
                        "WHERE (Coupon='%s') AND ((AccountId IS NULL) OR (AccountId=%d)) AND " .
                        "((ValidUntil IS NULL) OR (ValidUntil>'%s'))",
                        sqlEscapeString($coupon),
                        $accountid,
                        $currentdatetime->format('Y-m-d'));
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if (empty($row))
      {
        logWarning("Unknown or expired coupon: $coupon");

        $this->notify(Verbosity::Error, 'ErrorUnknownCoupon');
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