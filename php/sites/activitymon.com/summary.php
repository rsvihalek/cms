<?php
include_once(__DIR__ . '/../../pageobsolete.php');
include_once(__DIR__ . '/../../purchase.php');

class frontendSummary extends PageObsolete
{
  public function __construct()
  {
    parent::__construct(2);

    $this->texts['OrderCancel'] = '';
    $this->texts['Summary'] = '';
  }

  function title()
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

  function generateBody()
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

      $orders = array();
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

          $products = '';
          $pricetotalvat = 0;
          $itemrow = sqlFetchRow($itemresult);
          while (!empty($itemrow))
          {
            $label =    $itemrow['Label'];
            $quantity = $itemrow['Quantity'];
            $price =    $itemrow['Price'];
            $vat =      $itemrow['Vat'];

            if (!empty($products))
            {
              $products .= "<br />";
            }
            $products .= $label;

            $pricetotalvat += $quantity * $price * (1 + $vat);

            $itemrow = sqlFetchRow($itemresult);
          }
          sqlFreeResult($itemresult);

          echo("<tr><td><a href='/generator.php?action=invoice&guid=" . $invoiceguid . "'><img src='https://static.activitymon.com/img/pdf/64.png' width='32' />" . $invoiceid . "</a></td>\n" .
               "<td>" . frontendDate($ordered) . "</td>\n" .
               "<td>" . $products . "</td>\n" .
               "<td>" . frontendMoney($pricetotalvat) . "</td>\n" .
               "<td><button type='button' onclick=\"cancelOrder('" . $purchaseguid . "')\">" . $this->texts['OrderCancel'] . "</button></td></tr>\n");

          $row = sqlFetchRow($result);
        } while (!empty($row));
      }
      sqlFreeResult($result);

      // generate account subscriptions
      $select = "SELECT ValidUntil FROM Subscription " .
                "WHERE AccountId=" . $account['id'] . ' ' .
                'ORDER BY ValidUntil DESC';
      $result = sqlSelect($select);

      $subscriptions = array();
      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        do {
          // obtain subscription information
          $validuntil = $row['ValidUntil'];

          echo("<tr><td><img src='https://static.activitymon.com/img/boxes/subscription.png' /></td><td>" .
               $validuntil . "</td></tr>\n");

          $row = sqlFetchRow($result);
        } while (!empty($row));
      }
      sqlFreeResult($result);

      // generate table of account activation keys
      $select = "SELECT HEX(ak.Guid) AS Guid, Full, p.Name AS ProductType, Licenses, ValidUntil, UpdateUntil, PurchaseGuid, " .
                "p.BoxUrl " .
                "FROM ActivationKey ak LEFT OUTER JOIN Product p ON ak.Type=p.Type " .
                "WHERE AccountId=" .
                $account['id'] . " " .
                "ORDER BY UpdateUntil DESC";
      $result = sqlSelect($select);

      $actkeys = array();
      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        do {

          // obtain activation key data
          $actkeyguid =   $row['Guid'];
          $actkey =       $row['Full'];
          $producttype =  $row['ProductType'];
          $licenses =     $row['Licenses'];
          $validuntil =   $row['ValidUntil'];
          $updateuntil =  $row['UpdateUntil'];
          $purchaseguid = $row['PurchaseGuid'];
          $boxurl =       $row['BoxUrl'];

          if (empty($validuntil))
          {
            $validuntil = frontendText('NeverExpires');
          }
          else
          {
            $validuntil = frontendDate($validuntil);
          }

          echo("<tr><td><img src='" . $boxurl . "' width='80' align='left' /></td>\n" . 
               "<td>" . $producttype . "<br />\n" .
               "Počet licencí:" . $licenses . "<br />\n" .
               "Aktualizace: do " . frontendDate($updateuntil) . "<br />\n" .
               "Platnost: " . $validuntil . "</td>\n" .
               "<td><a href='/generator.php?action=actkey&guid=" . $actkeyguid . "'>" . $actkey . "</a></td>\n");

          // generate table of downloads for the activation key
          // TODO: implement this

          echo("</tr>\n");

          $row = sqlFetchRow($result);
        } while (!empty($row));
      }
      sqlFreeResult($result);

      $args['orders'] =        $orders;
      $args['subscriptions'] = $subscriptions;
      $args['actkeys'] =       $actkeys;
    }

    return $this->renderTemplate('summary.html.twig', $args);
  }
}
function pageCreate()
{
  return new frontendSummary();
}

pageProcess();
?>
