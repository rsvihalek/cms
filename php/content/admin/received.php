<?php
include_once(__DIR__ . '/page.php');

class PageAdminReceived extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['AdminReceived'] = '';

    $this->links['AdminReceivedNew'] = '';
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
    $select = sprintf("SELECT HEX(i.Uuid) AS Uuid, i.Id AS InvoiceId, isr.Name AS Issuer, i.VatDate, ii.Label, " .
                      "ii.Quantity, ii.Price, ii.Vat " .
                      "FROM Invoice2Item ii LEFT OUTER JOIN Invoice2 i ON ii.InvoiceUuid=i.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling isrb ON i.IssuerUuid=isrb.Uuid " .
                      "LEFT OUTER JOIN Subject isr ON isrb.SubjectUuid=isr.Uuid " .
                      "WHERE i.Type=2 " .
                      "ORDER BY i.IssueDate DESC, ii.Label ASC");
    $result = sqlSelect($select);

    $prevInvoiceId = null;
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

      if ($invoiceid != $prevInvoiceId)
      {
        $issuer =   $row['Issuer'];
        //$receiver = $row['Receiver'];
        $vatdate =  $row['VatDate'];

        if (!empty($invoice))
        {
          $invoice['items'] =    $items;
          $invoice['rawtotal'] = $total;
          $invoice['total'] =    frontendMoney($total);
          $invoice['files'] =    $this->invoiceFiles($invoiceuuid);

          array_push($invoices, $invoice);
        }

        $invoice = [
          'uuid' =>     $invoiceuuid,
          'id' =>       $invoiceid,
          'issuer' =>   $issuer,
          //'receiver' => $receiver,
          'vatdate' =>  frontendDate($vatdate)
        ];
        $items = [];
        $total = 0;

        $prevInvoiceId = $invoiceid;
      }

      $total += $price;
      $supertotal += $price;

      $item = [
        'label' =>    $label,
        'quantity' => $quantity,
        'rawprice' => $price,
        'price' =>    frontendMoney($price),
        'vat' =>      $vat
      ];
      array_push($items, $item);

      $row = sqlFetchRow($result);
    }
    if (count($items) > 0)
    {
      $invoice['items'] =    $items;
      $invoice['rawtotal'] = $total;
      $invoice['total'] =    frontendMoney($total);
      $invoice['files'] =    $this->invoiceFiles($invoiceuuid);

      array_push($invoices, $invoice);
    }
    sqlFreeResult($result);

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

    $select = sprintf("SELECT HEX(FileNamedUuid) AS Uuid, fn.Name FROM " .
                      "Invoice2File invf LEFT OUTER JOIN FileNamed fn ON invf.FileNamedUuid=fn.Uuid " .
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