<?php
/*
 *  Shopping cart implementation
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/ShopList.php');

class Cart extends ShopList
{
  public function __construct($uuid)
  {
    parent::__construct($uuid);
  }

  private function ensureExists(): void
  {
    global $session;

    if (empty($this->uuid))
    {
      $this->create();

      $update = sprintf("UPDATE AccountUserSession SET CartUuid=0x%s " .
                        "WHERE Guid=0x%s",
                        $this->uuid,
                        $session['id']);
      sqlExecute($update);
    }
  }

  public function addItem(string $productUuid, int $quantity = 1): void
  {
    $this->ensureExists();
    parent::addItem($productUuid, $quantity);
  }

  public function removeItem(string $itemUuid): void
  {
    if ($this->isCreated())
    {
      parent::removeItem($itemUuid);
    }
  }

  public function remove(): void
  {
    if ($this->isCreated())
    {
        parent::remove();
    }
  }
}
?>