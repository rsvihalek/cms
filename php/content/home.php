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

    $args = [];
    if (!sessionIsAnonymous())
    {
      // generate list of orders with no payment
      $select = "SELECT HEX(p.Guid) AS PurchaseGuid, DATE(Timestamp) AS Ordered, HEX(i.Guid) AS InvoiceGuid, i.Id AS InvoiceId " .
                "FROM Purchase p INNER JOIN Invoice i ON (i.PurchaseGuid=p.Guid AND i.Type=1) " .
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
          $invoiceguid =  $row['InvoiceGuid'];
          $invoiceid =    $row['InvoiceId'];

          $select = "SELECT Label, Quantity, Price, Vat FROM InvoiceItem " .
                    "WHERE InvoiceGuid=UNHEX('" . $invoiceguid . "')";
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
            'uuid' => $invoiceguid,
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
                "p.BoxUrl " .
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
          $actkeyguid =   $row['Uuid'];
          $actkey =       $row['Full'];
          $producttype =  $row['ProductType'];
          $licenses =     $row['Licenses'];
          $validuntil =   $row['ValidUntil'];
          $updateuntil =  $row['UpdateUntil'];
          $purchaseguid = $row['PurchaseGuid'];
          $boxurl =       $row['BoxUrl'];

          if (empty($validuntil))
          {
            $validuntil = $this->texts['NeverExpires'];
          }
          else
          {
            $validuntil = frontendDate($validuntil);
          }

          // generate table of downloads for the activation key
          // TODO: implement this

          $actkey = [
            'uuid' => $actkeyguid,
            'full' => $actkey,
            'boxurl' => $boxurl,
            'producttype' => $producttype,
            'licenses' => $licenses,
            'updateuntil' => frontendDate($updateuntil),
            'validuntil' => $validuntil,
          ];
          array_push($actkeys, $actkey);

          $row = sqlFetchRow($result);
        } while (!empty($row));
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