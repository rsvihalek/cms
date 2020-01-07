<?php

// account.activitymon.com/summary.php
$scriptid = 2;

include_once(__DIR__ . '/../../frontend.php');
include_once(__DIR__ . '/../../purchase.php');

class frontendSummary extends frontendPage
{
  public function __construct()
  {
    $this->texts['OrderCancel'] = '';
  }

  function title()
  {
    return frontendText('Summary');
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

    frontendEchoText('Header');
      
    if (!sessionIsAnonymous())
    {
      // generate list of orders with no payment
      $select = "SELECT HEX(p.Guid) AS PurchaseGuid, DATE(Timestamp) AS Ordered, HEX(i.Guid) AS InvoiceGuid, i.Id AS InvoiceId " .
                "FROM Purchase p INNER JOIN Invoice i ON (i.PurchaseGuid=p.Guid AND i.Type=1) " .
                "WHERE (AccountId=" . $account['id'] . ") AND (p.Payed IS NULL) AND (p.Canceled IS NULL) " .
                "ORDER BY Timestamp DESC";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (!empty($row))
      {
?>
<script>
function cancelOrder(orderguid)
{
  if (confirm("Opravdu chcete zrušit objednávku?"))
  {
    //window.location.pathname = '/summary.php';
    window.location.search = 'action=cancelorder&purchase=' + orderguid;
  }
}
</script>
<table><caption><?php frontendEchoText('OrdersNoPayment'); ?></caption>
<tr><th width="8"><?php frontendEchoText('Details'); ?></th>
<th width="7"><?php frontendEchoText('Ordered'); ?></th>
<th width="70"><?php frontendEchoText('Products'); ?></th>
<th width="10"><?php frontendEchoText('Price'); ?></th>
<th width="5"><?php /*frontendEchoText('Ordered');*/ ?></th></tr>
<?php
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
        echo("</table>\n");
      }
      sqlFreeResult($result);

      // generate account subscriptions
      $select = "SELECT ValidUntil FROM Subscription " .
                "WHERE AccountId=" . $account['id'] . ' ' .
                'ORDER BY ValidUntil DESC';
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        echo("<table><caption>" . frontendText('AvailableSubscriptions') . "</caption>\n");

        do {
          // obtain subscription information
          $validuntil = $row['ValidUntil'];

          echo("<tr><td><img src='https://static.activitymon.com/img/boxes/subscription.png' /></td><td>" .
               $validuntil . "</td></tr>\n");

          $row = sqlFetchRow($result);
        } while (!empty($row));
        echo("</table>\n");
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

      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        echo("<table><caption>" . frontendText('AvailableActKeys') . "</caption>\n");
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
//          echo("<td>");

          // generate table of downloads for the activation key
          // TODO: implement this

//          echo("</td>\n");
          echo("</tr>\n");

          $row = sqlFetchRow($result);
        } while (!empty($row));
        echo("</table>\n");
      }
      sqlFreeResult($result);
    }

    frontendEchoText('Intro');
  }
}

$page = new frontendSummary();

include_once '../../frontend-session.php';
?>
