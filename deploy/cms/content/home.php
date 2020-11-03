<?php
include_once(__DIR__ . '/../page.php');
include_once(__DIR__ . '/../purchase.php');

class PageHome extends Page
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['Intro'] = '';
    $this->texts['IntroHeader'] = '';
    $this->texts['OrderCancel'] = '';
    $this->texts['Summary'] = '';

    $this->links['DownloadActKey'] = '';
    $this->links['DownloadInvoice'] = '';
  }

  protected function title(): string
  {
    return $this->texts['Summary'];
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

  protected function generateBody(): string
  {
    global $account;
    global $session;

    $args = [];
    if (!sessionIsAnonymous())
    {
      // generate list of orders with no payment
      $select = "SELECT HEX(p.Guid) AS PurchaseGuid, DATE(Timestamp) AS Ordered, HEX(i.Uuid) AS InvoiceUuid, i.Id AS InvoiceId " .
                "FROM Purchase p INNER JOIN Invoice2 i ON (i.OrderUuid=p.Guid AND i.Type=1) " .
                "WHERE (AccountId=" . $account['id'] . ") AND (p.Payed IS NULL) AND (p.Canceled IS NULL) " .
                "ORDER BY Timestamp DESC";
      $result = sqlSelect($select);

      $orders = [];
      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        do {
          // obtain orders information
          $purchaseguid = $row['PurchaseGuid'];
          $ordered =      $row['Ordered'];
          $invoiceUuid =  $row['InvoiceUuid'];
          $invoiceid =    $row['InvoiceId'];

          $select = "SELECT Label, Quantity, Price, Vat FROM Invoice2Item " .
                    "WHERE InvoiceUuid=UNHEX('" . $invoiceUuid . "')";
          $itemresult = sqlSelect($select);

          $products = [];
          $pricetotalvat = 0;
          $itemrow = sqlFetchRow($itemresult);
          while (!empty($itemrow))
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

            $itemrow = sqlFetchRow($itemresult);
          }
          sqlFreeResult($itemresult);

          $proforma = [
            'uuid' => $invoiceUuid,
            'id' => $invoiceid
          ];

          $order = [
            'uuid' => $purchaseguid,
            'proforma' => $proforma,
            'created' => frontendDate($ordered),
            'totalvat' => frontendMoney($pricetotalvat),
            'products' => $products,
          ];

          array_push($orders, $order);

          $row = sqlFetchRow($result);
        } while (!empty($row));
      }
      sqlFreeResult($result);

      // generate account subscriptions
      $select = "SELECT ValidUntil FROM Subscription " .
                "WHERE AccountId=" . $account['id'] . ' ' .
                'ORDER BY ValidUntil DESC';
      $result = sqlSelect($select);

      $subscriptions = [];
      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        do {
          // obtain subscription information
          $validuntil = $row['ValidUntil'];

          $subscription = [
            'validuntil' => frontendDate($validuntil)
          ];
          array_push($subscriptions, $subscription);

          $row = sqlFetchRow($result);
        } while (!empty($row));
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
      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        do {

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

          if (empty($validuntil))
          {
            $validuntil = $this->texts['NeverExpires'];
          }
          else
          {
            $validuntil = frontendDate($validuntil);
          }

          // generate table of downloads for the activation key
          $setups = [];
          $select = sprintf("SELECT sv.Label AS Build, DATE(sr.Released) AS Released, srf.SetupUrl " .
                            "FROM SetupReleaseFile srf LEFT OUTER JOIN SetupRelease sr ON srf.SetupReleaseId=sr.Id " .
                            "LEFT OUTER JOIN SetupVersion sv ON sr.SetupVersionId=sv.Id " .
                            "WHERE sr.Released<='%s' AND sr.Published AND sr.SetupProductId=%d AND srf.LanguageId=%d " .
                            "ORDER BY sr.Released DESC LIMIT 4",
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
            'validuntil' =>  $validuntil,
            'setups' =>      $setups
          ];
          array_push($actkeys, $actkey);

        } while ($row = sqlFetchRow($result));
      }
      sqlFreeResult($result);

      $args['orders'] =        $orders;
      $args['subscriptions'] = $subscriptions;
      $args['actkeys'] =       $actkeys;
    }

    return $this->renderTemplate('home.html.twig', $args);
  }
}
$page = new PageHome();
?>