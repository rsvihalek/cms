<?php
/*
 *  Shopping list implementation
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

class ShopList
{
  public $uuid = '';
  public $total = 0.0;
  public $totalvat = 0.0;
  public $items = 0;

  protected $priceListId = 0;

  public function __construct($uuid)
  {
    $this->uuid = $uuid;

    if (!empty($this->uuid))
    {
      $select = sprintf("SELECT Total, TotalVat, Items FROM ShopList " .
                        "WHERE Uuid=0x%s",
                        $this->uuid);
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        $this->total =    $row['Total'];
        $this->totalvat = $row['TotalVat'];
        $this->items =    $row['Items'];
      }
      sqlFreeResult($result);
    }
  }

  public function isEmpty()
  {
    return ($this->items == 0) ? true : false;
  }

  public function isCreated()
  {
    return !empty($this->uuid);
  }

  public function create(): void
  {
    global $environment;

    // insert shopping list
    $this->uuid = strtolower($environment->generateUuid());
    $insert = sprintf("INSERT INTO ShopList (Uuid) VALUES (" .
                      "0x%s)", // $this->uuid
                      $this->uuid);
    sqlExecute($insert);
  }

  public function getItems()
  {
    global $environment;

    $items = [];

    if ($this->isCreated())
    {
      // TODO: obtain pricelist in better way, shop.php it already has
      $currentdatetime = $environment->getCurrentDateTime();
      $select = sprintf("SELECT Id FROM Pricelist WHERE ValidFrom<='%s' " .
                        "ORDER BY ValidFrom DESC LIMIT 1",
                        $currentdatetime->format('Y-m-d'));
      $this->priceListId = sqlSelectId($select);

      $select = sprintf("SELECT HEX(sli.Uuid) AS Uuid, sli.Quantity AS Quantity, p.Name, p.BoxUrl, ps.Subscription, " .
                        "ps.Months AS Months, pp.Price, HEX(ps.Guid) AS ProductShopUuid FROM " .
                        "ShopListItem sli LEFT OUTER JOIN ProductShop ps ON sli.ProductShopGuid=ps.Guid " .
                        "LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
                        "LEFT OUTER JOIN ProductPrice pp ON (pp.PricelistId=%d AND ps.Guid=pp.ProductShopGuid AND pp.MinLicenses<=sli.Quantity AND pp.MaxLicenses>=sli.Quantity) " .
                        "WHERE sli.ShopListUuid=0x%s",
                        $this->priceListId,
                        $this->uuid);
      $result = sqlSelect($select);

      $pricetotal = 0;
      $pricetotalvat = 0;
      $couponRow = null;

      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        // obtain shop list item information
        $uuid =         $row['Uuid'];
        $quantity =     $row['Quantity'];
        $name =         $row['Name'];
        $boxurl =       $row['BoxUrl'];
        $subscription = $row['Subscription'];
        $months =       $row['Months'];
        $price =        $row['Price'];
        $productUuid =  strtolower($row['ProductShopUuid']);
    
        // check for discount coupon
        if (($productUuid == '87a5b7a4700b417394a78c32eb73b90a') ||
            ($productUuid == 'ed05aa7ed50943e9ba6a56dc1d2fd4db'))
        {
          $couponRow = $row;
        }
        else
        {
          $pricerow = $quantity * $price;
          $pricevat = $pricerow * (1 + VAT);
    
          $item = [
            'uuid' =>         $uuid,
            'productuuid' =>  $productUuid,
            'name' =>         $name,
            'subscription' => $subscription,
            'months' =>       $months,
            'boxurl' =>       $boxurl,
            'quantity' =>     $quantity,
            'rawprice' =>     $price,
            'price' =>        frontendMoney($price),
            'rawpricevat' =>  $pricevat,
            'pricevat' =>     frontendMoney($pricevat),
            'rawpricerow' =>  $pricerow,
            'pricerow' =>     frontendMoney($pricerow)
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

        $uuid =     $couponRow['Uuid'];
        $quantity = 1;
        $name =     $couponRow['Name'];
        $boxurl =   $couponRow['BoxUrl'];
        $price =    -$pricetotal * $discount;
        $pricerow = $quantity * $price;
        $pricevat = $pricerow * (1 + VAT);

        $item = [
          'uuid' =>         $uuid,
          'productuuid' =>  strtolower($couponRow['ProductShopUuid']),
          'name' =>         $name,
          'subscription' => $couponRow['Subscription'],
          'months' =>       $couponRow['Months'],
          'boxurl' =>       $boxurl,
          'quantity' =>     $quantity,
          'rawprice' =>     $price,
          'price' =>        frontendMoney($price),
          'rawpricevat' =>  $pricevat,
          'pricevat' =>     frontendMoney($pricevat),
          'rawpricerow' =>  $pricerow,
          'pricerow' =>     frontendMoney($pricerow)
        ];
        array_push($items, $item);
      }
    }

    return $items;
  }

  protected function update(): void
  {
    // obtain shop list items
    $items = $this->getItems();
    $this->items = count($items);

    // calculate shop list totals
    $this->total = 0.0;
    foreach($items as $item)
    {
      $this->total += $item['rawpricerow'];
    }
    $this->totalvat = $this->total * (1 + VAT);

    $this->updateRecord();
  }

  private function updateRecord(): void
  {
    // update shop list record
    $update = sprintf("UPDATE ShopList SET Total=%f, TotalVat=%f, Items=%u " .
                      "WHERE Uuid=0x%s",
                      $this->total,
                      $this->totalvat,
                      $this->items,
                      $this->uuid);
    sqlExecute($update);
  }

  public function addItem(string $productUuid, int $quantity = 1): void
  {
    global $environment;

    assert(!empty($this->uuid));

    // insert product into the shopping list
    $itemUuid = $environment->generateUuid();
    $insert = sprintf("INSERT INTO ShopListItem (Uuid, ShopListUuid, ProductShopGuid, Quantity) VALUES (" .
                      "0x%s, " . // $itemUuid
                      "0x%s, " . // $this->uuid
                      "0x%s, " . // $productUuid
                      "%u)", // $quantity
                      $itemUuid,
                      $this->uuid,
                      $productUuid,
                      $quantity);
    sqlExecute($insert);
    
    // update shopping list information
    $this->update();
  }

  public function removeItem(string $itemUuid): void
  {
    assert(!empty($this->uuid));

    $delete = sprintf("DELETE FROM ShopListItem " .
                      "WHERE Uuid=0x%s AND ShopListUuid=0x%s",
                      $itemUuid,
                      $this->uuid);
    sqlExecute($delete);

    $this->update();
  }

  public function remove(): void
  {
    $this->empty();

    $delete = sprintf("DELETE FROM ShopList WHERE Uuid=0x%s",
                      $this->uuid);
    sqlExecute($delete);

    $this->uuid = '';
  }

  public function empty(): void
  {
    assert(!empty($this->uuid));

    $delete = sprintf("DELETE FROM ShopListItem WHERE ShopListUuid=0x%s",
                      $this->uuid);
    sqlExecute($delete);

    $this->items = 0;
    $this->total = 0.0;
    $this->totalvat = 0.0;
    $this->updateRecord();
  }

  public function createCopy(): string
  {
    global $environment;

    // create copy of shopping list record
    $copyUuid = $environment->generateUuid();
    $insert = sprintf("INSERT INTO ShopList(Uuid, Items, Total, TotalVat) " .
                      "SELECT 0x%s, Items, Total, TotalVat FROM ShopList WHERE Uuid=0x%s",
                      $copyUuid,
                      $this->uuid);
    sqlExecute($insert);

    $select = sprintf("SELECT HEX(ProductShopGuid) AS ProductShopUuid, Quantity FROM ShopListItem " .
                      "WHERE ShopListUuid=0x%s",
                      $this->uuid);
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $productUuid = $row['ProductShopUuid'];
      $quantity =    $row['Quantity'];

      $itemUuid = $environment->generateUuid();
      $insert = sprintf("INSERT INTO ShopListItem(Uuid, ShopListUuid, ProductShopGuid, Quantity) " .
                        "VALUES (0x%s, 0x%s, 0x%s, %d)",
                        $itemUuid,
                        $copyUuid,
                        $productUuid,
                        $quantity);
      sqlExecute($insert);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    return $copyUuid;
  }
}
?>