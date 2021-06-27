<?php
/*
 *  Order page
 *
 *  (c) Copyright 2019 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../confirmation.php');
include_once(__DIR__ . '/../../sequence.php');

class PageShopOrder extends PageShopBase
{
  private $invoiceUuid = '';
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

//    'Invoice'         => '',
    $this->texts['InvoiceProforma'] = '';
    $this->texts['Provider'] = '';
    $this->texts['Customer'] = '';
    $this->texts['PaymentTransfer'] = '';
    $this->texts['BankAccountCZ'] = '';
    $this->texts['BankAccountSK'] = '';
    $this->texts['VariableSymbol'] = '';
    $this->texts['IssueDate'] = '';
//    'VatDate'         => '',
    $this->texts['ExpireDate'] = '';

    $this->templateName = 'shop/3-order.html.twig';
  }

  protected function generateArgs(array &$args): void
  {
    global $account;
    global $cart;
    global $session;
    global $environment;

    // TODO: implement some better handling for the form re-submitting
    if ($cart->isEmpty())
    {
      // TODO: show some error message
      return;
    }

    // create purchase record
    sqlBeginTransaction();
    $purchaseguid = actmonPurchase('ActivityMon.com', 0, $account['id']);

    // obtain proforma invoice identifier
    $orderSequence = new SequenceOrder();
    $orderId = $orderSequence->getCurrentAndIncrement();

    # calculate dates
    $issuedate = $environment->getCurrentDateTime();
    $duedate = clone $issuedate;
    $duedate->add(DateInterval::createFromDateString('14 day'));
    
    $subjectAccount = $this->subjectBilling(1);
    $counterparty = $this->subjectBilling($account['id']);

    // create proforma invoice record
    $this->invoiceUuid = $environment->generateUuid();
    $insert = sprintf("INSERT INTO Invoice (Uuid, OrderUuid, Id, VariableSymbol, Type, LanguageId, Accounted, IssueDate, " .
                      "DueDate, SubjectAccountUuid, CounterpartyUuid) " .
                      "VALUES(0x%s, 0x%s, %s, %s, %d, %d, '%s', '%s', '%s', 0x%s, 0x%s)",
                      $this->invoiceUuid,
                      $purchaseguid,
                      sqlNullString($orderId),
                      sqlNullString($orderId),
                      1, // proforma
                      $session['langid'],
                      $issuedate->format('Y-m-d'),
                      $issuedate->format('Y-m-d'),
                      $duedate->format('Y-m-d'),
                      $subjectAccount['Uuid'],
                      $counterparty['Uuid']);
    sqlExecute($insert);

    // obtain VAT to be used
    $vatid = $counterparty['VatId'];
    if (!empty($vatid) && (strtoupper(substr($vatid, 0, 2)) != 'CZ'))
    {
      $vat = 0.0;
    }
    else
    {
      $vat = VAT;
    }

    // obtain cart items and their price
    $items = $cart->getItems();
    $pricetotal = 0;
    $pricetotalvat = 0;
    foreach($items as $item)
    {
      $productuuid =  $item['productuuid'];
      $name =         $item['name'];
      $subscription = $item['subscription'];
      $months =       $item['months'];
      $quantity =     $item['quantity'];
      $price =        $item['rawprice'];
      $rowprice =     $item['rawpricerow'];

      $pricetotal += $rowprice;
      $pricetotalvat += $rowprice * (1 + $vat);

      if (empty($months))
      {
        $label = $name;
      }
      else
      {
        // create invoice item label
        $label = $this->productLabel($name, $subscription, $months);

        // create purchase item
        $insert = "INSERT INTO PurchaseItem (PurchaseGuid, ProductShopGuid, Quantity) VALUES (" .
                  "UNHEX('" . $purchaseguid . "'), " .
                  "UNHEX('" . $productuuid . "'), " .
                  $quantity . ")";
        sqlExecute($insert);
      }

      // create proforma invoice item
      $insert = "INSERT INTO InvoiceItem (InvoiceUuid, Label, Quantity, Price, Vat) VALUES (" .
                "UNHEX('" . $this->invoiceUuid . "'), " .
                "'" . $label . "', " .
                $quantity . ", " .
                $price . ", " .
                $vat . ")";
      sqlExecute($insert);
    }

    // remove cart content
    $cart->empty();
    sqlCommitTransaction();

    // generate invoice PDF
    $invoice = new invoice($this->invoiceUuid);
    $email = $invoice->receiver['Email'];
    $firstname = $invoice->receiver['FirstName'];
    $lastname = $invoice->receiver['LastName'];
    $pdf = $invoice->updatePdf();

    // send e-mail to the customer
    $to[$email] = $firstname . " " . $lastname;
    $params['symbol'] = $orderId;
    $params['price'] =  frontendMoney($pricetotalvat);
    $attachments[$pdf['name']] = $pdf['content'];
    mailSendTemplate($to, 'MailOrder', $session['langid'], $params, $attachments);

    $issuer = $invoice->issuer;
    $issuer['AccountCZ'] = ACCOUNT_CZ;
    $issuer['IBAN'] = IBAN;
    $issuer['BIC'] = BIC;
    
    $url = path('DownloadInvoice') . '/' . strtolower($pdf['fileuuid']);
    $this->download = [
      'name' => $pdf['name'],
      'url' =>  $url
    ];

    $items = [];
    foreach($invoice->items as $invoiceItem)
    {
      $item = [
        'Label' =>    $invoiceItem['Label'],
        'Quantity' => frontendQuantity($invoiceItem['Quantity']),
        'Price' =>    frontendMoney($invoiceItem['Price']),
      ];
      array_push($items, $item);
    }

    $invoiceArg = [
      'id' =>        $invoice->id,
      'varsym' =>    $invoice->variablesymbol,
      'issuedate' => frontendDate($invoice->issuedate),
      'duedate' =>   frontendDate($invoice->duedate),
      'total' =>     frontendMoney($invoice->pricetotal),
      'totalvat' =>  frontendMoney($invoice->pricetotalvat),
      'items' =>     $items,
      'url' =>       $url
    ];

    // call parent implementation
    parent::generateArgs($args);

    $args['invoice'] =  $invoiceArg;
    $args['issuer'] =   $issuer;
    $args['receiver'] = $invoice->receiver;
  }

  private function subjectBilling(int $accountId): array
  {
    $select = sprintf("SELECT HEX(sb.Uuid) AS Uuid, sb.VatId " .
                      "FROM SubjectBilling sb LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                      "WHERE s.AccountId=%d AND s.Type=0 AND sb.Invalidated IS NULL",
                      $accountId);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    return $row;
  }
}
$page = new PageShopOrder();
?>