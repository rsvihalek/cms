<?php
/*
 *  Invoices page base class
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAccountingInvoices extends PageAccounting
{
  protected $type =    0;
  protected $year =    0;
  protected $quarter = 0;
  protected $month =   0;

  protected $minDate = null;
  protected $maxDate = null;

  public function __construct($type, $portion)
  {
    parent::__construct();

    $this->type = $type;

    $parsedPortion = $this->yearPortion($portion);
    $this->year =    $parsedPortion['year'];
    $this->quarter = $parsedPortion['quarter'];
    $this->month =   $parsedPortion['month'];

    $month = $this->month;
    if (empty($month))
    {
      $month = (($this->quarter - 1) * 3) + 1;
      $this->minDate = new DateTime("$this->year-$month-01");
      $this->maxDate = clone $this->minDate;
      $this->maxDate->add(DateInterval::createFromDateString('3 month'));
    }
    else
    {
      $this->minDate = new DateTime("$this->year-$month-01");
      $this->maxDate = clone $this->minDate;
      $this->maxDate->add(DateInterval::createFromDateString('1 month'));
    }

    $this->links['AccountingInvoicesNew'] = '';
    $this->links['DownloadInvoice'] = '';
  }

/*  protected function handleAdminAction(string $action): bool
  {
    return parent::handleAdminAction($action);
  }*/
  
  protected function title(): string
  {
    return $this->texts['AdminReceived'];
  }

  protected function generateAdminBody(): string
  {
    global $account;

    $invoices = [];
    $select = sprintf("SELECT HEX(i.Uuid) AS Uuid, i.Id AS InvoiceId, cp.Name AS Counterparty, cpb.FirstName AS CounterpartyFirstName, " .
                      "cpb.LastName AS CounterpartyLastName, cpb.Company AS CounterpartyCompany, i.Accounted, i.VatDate, " .
                      "ii.Label, ii.Quantity, ii.Price, ii.Vat, i.CurrencyId " .
                      "FROM InvoiceItem ii LEFT OUTER JOIN Invoice i ON ii.InvoiceUuid=i.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling sb ON i.SubjectAccountUuid=sb.Uuid " .
                      "LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling cpb ON i.CounterpartyUuid=cpb.Uuid " .
                      "LEFT OUTER JOIN Subject cp ON cpb.SubjectUuid=cp.Uuid " .
                      "WHERE s.AccountId=%d AND i.Type=%d AND i.Accounted>='%s' AND i.Accounted<'%s' " .
                      "ORDER BY i.Accounted DESC, i.Uuid, ii.`Order` ASC, ii.Label ASC",
                      $account['id'],
                      $this->type,
                      $this->minDate->format('Y-m-d'),
                      $this->maxDate->format('Y-m-d'));
    $result = sqlSelect($select);

    $prevInvoiceUuid = null;
    $invoice = null;
    $items = [];
    $total = 0;
    $supertotal = 0;

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $invoiceuuid = $row['Uuid'];
      $invoiceid =   $row['InvoiceId'];
      $label =       $row['Label'];
      $quantity =    $row['Quantity'];
      $price =       $row['Price'];
      $vat =         $row['Vat'];
      $currencyid =  $row['CurrencyId'];

      if ($invoiceuuid != $prevInvoiceUuid)
      {
        $counterparty = $row['Counterparty'];
        $firstName =    $row['CounterpartyFirstName'];
        $lastName =     $row['CounterpartyLastName'];
        $company =      $row['CounterpartyCompany'];
        $accounted =    $row['Accounted'];
        $vatdate =      $row['VatDate'];

        if (!empty($invoice))
        {
          $invoice['items'] =    $items;
          $invoice['rawtotal'] = $total;
          $invoice['total'] =    frontendMoney($total, null, $invoice['currencyid']);
          $invoice['files'] =    $this->invoiceFiles($invoice['uuid']);

          array_push($invoices, $invoice);
        }

        if (empty($counterparty))
        {
          $name = $firstName;
          if (!empty($lastName))
          {
            if (!empty($name))
            {
              $name .= ' ';
            }
            $name .= $lastName;
          }

          if (empty($company))
          {
            $counterparty = $name;
          }
          else
          {
            if (!empty($name))
            {
              $counterparty = "$company ($name)";
            }
          }
        }

        $invoice = [
          'uuid' =>         $invoiceuuid,
          'id' =>           $invoiceid,
          'currencyid' =>   $currencyid,
          'counterparty' => $counterparty,
          'accounted' =>    frontendDate($accounted),
          'vatdate' =>      frontendDate($vatdate)
        ];
        $items = [];
        $total = 0;

        $prevInvoiceUuid = $invoiceuuid;
      }

      $pricerow = $quantity * $price;
      $total += $pricerow;
      $supertotal += $pricerow;

      $item = [
        'label' =>       $label,
        'quantity' =>    $quantity,
        'rawprice' =>    $price,
        'price' =>       frontendMoney($price, null, $currencyid),
        'rawpricerow' => $pricerow,
        'pricerow' =>    frontendMoney($pricerow, null, $currencyid),
        'vat' =>         $vat
      ];
      array_push($items, $item);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
    if (count($items) > 0)
    {
      $invoice['items'] =    $items;
      $invoice['rawtotal'] = $total;
      $invoice['total'] =    frontendMoney($total, null, $invoice['currencyid']);
      $invoice['files'] =    $this->invoiceFiles($invoice['uuid']);

      array_push($invoices, $invoice);
    }

    // call parent implementation
    $output = parent::generateAdminBody();

    $args = [
      'type' =>     $this->type,
      'total' =>    $supertotal,
      'invoices' => $invoices
    ];
    $output .= $this->renderTemplate('accounting/invoices.html.twig', $args);
    return $output;
  }

  private function invoiceFiles(string $invoiceuuid)
  {
    $files = [];

    $select = sprintf("SELECT HEX(invf.Uuid) AS Uuid, fn.Name FROM " .
                      "InvoiceFile invf LEFT OUTER JOIN FileNamed fn ON invf.FileNamedId=fn.Id " .
                      "WHERE invf.InvoiceUuid=0x%s " .
                      "ORDER BY `Order` ASC",
                      $invoiceuuid);
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $uuid = $row['Uuid'];
      $name = $row['Name'];

      $file = [
        'uuid' => $uuid,
        'name' => $name
      ];
      array_push($files, $file);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    return $files;
  }
}
?>