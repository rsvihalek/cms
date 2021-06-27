<?php
/*
 *  Account summary page
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../purchase.php');

class PageAccountSummary extends PageAccount
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['OrderCancel'] = '';
  }

  public function handleAction($action)
  {
    global $environment;

    if ($action == 'cancelorder')
    {
      $purchaseguid = $environment->getParam('purchase');
      purchaseCancel($purchaseguid, false);
      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }

  protected function generateAccountBody(): string
  {
    global $account;
    global $environment;
    global $session;

    // generate list of orders with no payment
    $select = "SELECT HEX(p.Guid) AS PurchaseGuid, DATE(Timestamp) AS Ordered, HEX(i.Uuid) AS InvoiceUuid, i.Id AS InvoiceId, " .
              "HEX(ifl.Uuid) AS InvoicePdfUuid " .
              "FROM Purchase p INNER JOIN Invoice i ON (i.OrderUuid=p.Guid AND i.Type=1) " .
              "LEFT OUTER JOIN InvoiceFile ifl ON (i.Uuid=ifl.InvoiceUuid AND ifl.Generated) " .
              "WHERE (AccountId=" . $account['id'] . ") AND (p.Payed IS NULL) AND (p.Canceled IS NULL) " .
              "ORDER BY Timestamp DESC";
    $result = sqlSelect($select);

    $orders = [];
    $row = sqlFetchRow($result);
    if (!empty($row))
    {
      do {
        // obtain orders information
        $purchaseguid =   $row['PurchaseGuid'];
        $ordered =        $row['Ordered'];
        $invoiceUuid =    $row['InvoiceUuid'];
        $invoiceid =      $row['InvoiceId'];
        $invoicePdfUuid = $row['InvoicePdfUuid'];

        $select = "SELECT Label, Quantity, Price, Vat FROM InvoiceItem " .
                  "WHERE InvoiceUuid=UNHEX('" . $invoiceUuid . "')";
        $itemresult = sqlSelect($select);

        $products = [];
        $pricetotalvat = 0;
        while ($itemrow = sqlFetchRow($itemresult))
        {
          $label =    $itemrow['Label'];
          $quantity = $itemrow['Quantity'];
          $price =    $itemrow['Price'];
          $vat =      $itemrow['Vat'];

          $product = [
            'label' => $label
          ];
          array_push($products, $product);

          $pricetotalvat += $quantity * $price * (1 + $vat);
        }
        sqlFreeResult($itemresult);

        $proforma = [
          'uuid' =>    $invoiceUuid,
          'pdfuuid' => $invoicePdfUuid,
          'id' =>      $invoiceid
        ];

        $order = [
          'uuid' => $purchaseguid,
          'proforma' => $proforma,
          'created' => frontendDate($ordered),
          'totalvat' => frontendMoney($pricetotalvat),
          'products' => $products,
        ];

        array_push($orders, $order);

      } while ($row = sqlFetchRow($result));
    }
    sqlFreeResult($result);

    // generate account subscriptions
    $accountid = $account['id'];
    $today = $environment->getCurrentDateTime();
    $today = $today->format('Y-m-d');
    $select = "SELECT s.Licenses, s.ValidUntil, p.Name AS ProductType, p.BoxUrl, p.SetupProductId " .
              "FROM Subscription s LEFT OUTER JOIN Product p ON s.ProductId=p.Id " .
              "WHERE AccountId=$accountid AND s.ValidUntil>='$today' " .
              'ORDER BY ValidUntil DESC';
    $result = sqlSelect($select);

    $subscriptions = [];
    while ($row = sqlFetchRow($result))
    {
      // obtain subscription information
      $licenses =       $row['Licenses'];
      $validuntil =     $row['ValidUntil'];
      $producttype =    $row['ProductType'];
      $boxurl =         $row['BoxUrl'];
      $setupproductid = $row['SetupProductId'];

      // obtain setup packages
      $setups = $this->productSetups($setupproductid, $validuntil);

      $subscription = [
        'licenses' =>    $licenses,
        'validuntil' =>  frontendDate($validuntil),
        'producttype' => $producttype,
        'boxurl' =>      $boxurl,
        'setups' =>      $setups
      ];
      array_push($subscriptions, $subscription);
    }
    sqlFreeResult($result);

    // generate table of account activation keys
    $select = "SELECT HEX(ak.Guid) AS Uuid, Full, p.Name AS ProductType, Licenses, ValidUntil, UpdateUntil, PurchaseGuid, " .
              "p.BoxUrl, p.SetupProductId " .
              "FROM ActivationKey ak LEFT OUTER JOIN Product p ON ak.Type=p.Type " .
              "WHERE AccountId=" .
              $account['id'] . " " .
              "ORDER BY UpdateUntil DESC";
    $result = sqlSelect($select);

    $actkeys = [];
    while ($row = sqlFetchRow($result))
    {
      // obtain activation key data
      $actkeyguid =     $row['Uuid'];
      $actkey =         $row['Full'];
      $producttype =    $row['ProductType'];
      $licenses =       $row['Licenses'];
      $validuntil =     $row['ValidUntil'];
      $updateuntil =    $row['UpdateUntil'];
      $purchaseguid =   $row['PurchaseGuid'];
      $boxurl =         $row['BoxUrl'];
      $setupproductid = $row['SetupProductId'];

      // generate table of downloads for the activation key
      $setups = [];
      $select = sprintf("SELECT sv.Label AS Build, DATE(sr.Released) AS Released, srf.SetupUrl " .
                        "FROM SetupReleaseFile srf LEFT OUTER JOIN SetupRelease sr ON srf.SetupReleaseId=sr.Id " .
                        "LEFT OUTER JOIN SetupVersion sv ON sr.SetupVersionId=sv.Id " .
                        "WHERE sr.Released<='%s' AND sr.Published AND sr.SetupProductId=%d AND srf.LanguageId=%d " .
                        "ORDER BY sr.Released DESC LIMIT 5",
                        $updateuntil,
                        $setupproductid,
                        $session['langid']);
      $setresult = sqlSelect($select);
      while ($setrow = sqlFetchRow($setresult))
      {
        $build =    $setrow['Build'];
        $released = $setrow['Released'];
        $url =      $setrow['SetupUrl'];

        $setup = [
          'build' =>    $build,
          'released' => frontendDate($released),
          'url' =>      $url
        ];
        array_push($setups, $setup);
      }
      sqlFreeResult($setresult);

      $actkey = [
        'uuid' =>        $actkeyguid,
        'full' =>        $actkey,
        'boxurl' =>      $boxurl,
        'producttype' => $producttype,
        'licenses' =>    $licenses,
        'updateuntil' => frontendDate($updateuntil),
        'validuntil' =>  empty($validuntil) ? null : frontendDate($validuntil),
        'setups' =>      $setups
      ];
      array_push($actkeys, $actkey);
    }
    sqlFreeResult($result);

    $args = [
      'orders' =>        $orders,
      'subscriptions' => $subscriptions,
      'actkeys' =>       $actkeys,
    ];
    return $this->renderTemplate('account/summary.html.twig', $args);
  }

  private function productSetups($setupproductid, $updateuntil)
  {
    global $session;

    $setups = [];

    // find out setup packages for the resource
    $select = sprintf("SELECT sv.Label AS Build, DATE(rf.Released) AS Released, rf.Url " .
                      "FROM ResourceFile rf LEFT OUTER JOIN Resource r ON rf.ResourceId=r.Id " .
                      "LEFT OUTER JOIN SetupVersion sv ON rf.VersionId=sv.Id " .
                      "WHERE rf.Published AND rf.ResourceId=%d " . //AND srf.LanguageId=%d " .
                      "ORDER BY rf.Released DESC LIMIT 5",
                      $setupproductid);
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $build =    $row['Build'];
      $released = $row['Released'];
      $url =      $row['Url'];

      $setup = [
        'build' =>    $build,
        'released' => frontendDate($released),
        'url' =>      $url
      ];
      array_push($setups, $setup);
    }
    sqlFreeResult($result);

    // find out setup packages from the legacy setup table
    $select = sprintf("SELECT sv.Label AS Build, DATE(sr.Released) AS Released, srf.SetupUrl " .
                      "FROM SetupReleaseFile srf LEFT OUTER JOIN SetupRelease sr ON srf.SetupReleaseId=sr.Id " .
                      "LEFT OUTER JOIN SetupVersion sv ON sr.SetupVersionId=sv.Id " .
                      "WHERE sr.Released<='%s' AND sr.Published AND sr.SetupProductId=%d AND srf.LanguageId=%d " .
                      "ORDER BY sr.Released DESC LIMIT 5",
                      $updateuntil,
                      $setupproductid,
                      $session['langid']);
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $build =    $row['Build'];
      $released = $row['Released'];
      $url =      $row['SetupUrl'];

      $setup = [
        'build' =>    $build,
        'released' => frontendDate($released),
        'url' =>      $url
      ];
      array_push($setups, $setup);
    }
    sqlFreeResult($result);

    return $setups;
  }
}
$page = new PageAccountSummary();
?>