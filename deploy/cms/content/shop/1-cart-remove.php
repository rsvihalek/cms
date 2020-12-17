<?php
/*
 *  Remove item from the cart action
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/1-cart.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../confirmation.php');

class PageShopCartRemove extends PageShopCart
{
  private $itemuuid = '';
  private $errormsg = '';

  public function __construct($parameters)
  {
    parent::__construct();

    $this->itemuuid = $parameters[0];
  }

  protected function generateBody(): string
  {
    global $cart;

    // TODO: do not allow to access the cart of another account
    $cart->removeItem($this->itemuuid);
    // TODO: generate action result

    return parent::generateBody();
  }
}
$page = new PageShopCartRemove($parameters);
?>