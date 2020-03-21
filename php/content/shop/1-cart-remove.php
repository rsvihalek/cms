<?php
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
    // TODO: do not allow to access the cart of another account
    $delete = "DELETE FROM CartItem WHERE Guid=UNHEX('" . $this->itemuuid . "')";
    sqlExecute($delete);
    // TODO: generate action result

    // update cart total
    sessionUpdateCart();

    return parent::generateBody();
  }
}
$page = new PageShopCartRemove($parameters);
?>