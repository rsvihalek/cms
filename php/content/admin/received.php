<?php
include_once(__DIR__ . '/page.php');

class PageAdminReceived extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['AdminReceived'] = '';

    $this->links['AdminReceivedNew'] = '';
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
    $invoices = [];
    $select = sprintf("SELECT HEX(i.Uuid) AS Uuid, i.Id AS InvoiceId, cp.Name AS Counterparty, i.Accounted, i.VatDate, " .
                      "ii.Label, ii.Quantity, ii.Price, ii.Vat " .
                      "FROM Invoice2Item ii LEFT OUTER JOIN Invoice2 i ON ii.InvoiceUuid=i.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling cpb ON i.CounterpartyUuid=cpb.Uuid " .
                      "LEFT OUTER JOIN Subject cp ON cpb.SubjectUuid=cp.Uuid " .
                      "WHERE i.Type=3 " .
                      "ORDER BY i.Accounted DESC, i.Uuid, ii.`Order` ASC, ii.Label ASC");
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

      if ($invoiceuuid != $prevInvoiceUuid)
      {
        $counterparty = $row['Counterparty'];
        $accounted =    $row['Accounted'];
        $vatdate =      $row['VatDate'];

        if (!empty($invoice))
        {
          $invoice['items'] =    $items;
          $invoice['rawtotal'] = $total;
          $invoice['total'] =    frontendMoney($total);
          $invoice['files'] =    $this->invoiceFiles($invoice['uuid']);

          array_push($invoices, $invoice);
        }

        $invoice = [
          'uuid' =>         $invoiceuuid,
          'id' =>           $invoiceid,
          'counterparty' => $counterparty,
          'accounted' =>    frontendDate($vatdate),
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
        'price' =>       frontendMoney($price),
        'rawpricerow' => $pricerow,
        'pricerow' =>    frontendMoney($pricerow),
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
      $invoice['total'] =    frontendMoney($total);
      $invoice['files'] =    $this->invoiceFiles($invoice['uuid']);

      array_push($invoices, $invoice);
    }

    // call parent implementation
    $output = parent::generateAdminBody();

    $args = [
      'total' =>     $supertotal,
      'invoices' =>  $invoices
    ];
    $output .= $this->renderTemplate('admin/received.html.twig', $args);
    return $output;
  }

  private function invoiceFiles(string $invoiceuuid)
  {
    $files = [];

    $select = sprintf("SELECT HEX(invf.Uuid) AS Uuid, fn.Name FROM " .
                      "Invoice2File invf LEFT OUTER JOIN FileNamed fn ON invf.FileNamedId=fn.Id " .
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
$page =  new PageAdminReceived();
?>