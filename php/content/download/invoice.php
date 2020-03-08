<?php
include_once(__DIR__ . '/../../page.php');

class PageDownloadInvoice extends Page
{
  private $filename = '';
  private $invoiceUuid = '';

  public function __construct($parameters)
  {
    parent::__construct();

    $this->invoiceUuid = $parameters[0];
  }

  public function invoke()
  {
    // TODO: check for access rights

    $select = "SELECT Id, Type, Pdf FROM Invoice WHERE Guid=UNHEX('" . sqlEscapeString($this->invoiceUuid) . "')";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);
    
    if (!empty($row))
    {
      $id =      $row['Id'];
      $type =    $row['Type'];
      $content = $row['Pdf'];

      $this->appendToOutput($content);
    }
  
    // prepare name of the downloaded file
    if ($type == 2)
    {
      $this->filename = "faktura"; // TODO: make this string localizable
    }
    else
    {
      $this->filename = "proforma"; // TODO: make this string localizable
    }
    $this->filename .= "-";
    $this->filename .= $id;
    $this->filename .= ".pdf";

    // set HTTP headers
    $this->setHttpHeader('Content-type: application/pdf');
    $this->setHttpHeader("content-disposition: attachment; filename=\"" . $this->filename . "\"");
  }
}
$page = new PageDownloadInvoice($parameters);
?>