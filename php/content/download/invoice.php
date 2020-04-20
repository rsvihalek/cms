<?php
include_once(__DIR__ . '/../../page.php');

class PageDownloadInvoice extends Page
{
  private $invoiceFileUuid = '';

  public function __construct($parameters)
  {
    parent::__construct();

    $this->invoiceFileUuid = $parameters[0];
  }

  public function invoke()
  {
    global $environment;

    // TODO: check for access rights

    $select = sprintf("SELECT HEX(HashSha1) AS HashSha1, fn.Name, f.Size, ft.Mime " .
                      "FROM Invoice2File invf LEFT OUTER JOIN FileNamed fn ON invf.FileNamedId=fn.Id " .
                      "LEFT OUTER JOIN File f ON fn.FileId=f.Id " .
                      "LEFT OUTER JOIN FileType ft ON f.Type=ft.Id " .
                      "WHERE invf.Uuid=0x%s",
                      $this->invoiceFileUuid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      $this->downloadObsolete($this->invoiceFileUuid);
      return;
    }

    $sha1 = strtolower($row['HashSha1']);
    $name = $row['Name'];
    $size = $row['Size'];
    $mime = $row['Mime'];

    $fileName = $environment->getBinPath() . $sha1;
    $fileSize = filesize($fileName);
    if ($size != $fileSize)
    {
      logWarning("Wrong file size for '$fileName': $size, $fileSize");
    }

    // TODO: do not read the file content into memory, just pass the file to the output
    $file = fopen($fileName, 'rb');
    $content = fread($file, $fileSize);
    fclose($file);

    $this->setHttpHeader("Content-type: $mime");
    $this->setHttpHeader("content-disposition: attachment; filename=\"$name\"");
    $this->appendToOutput($content);
  }

  private function downloadObsolete(string $invoiceUuid): void
  {
    global $environment;

    $select = "SELECT Id, Type, Pdf FROM Invoice WHERE Guid=UNHEX('" . sqlEscapeString($invoiceUuid) . "')";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);
    
    if (empty($row))
    {
      logWarning("Invalid file requested: $invoiceUuid");
      $environment->exitScript(404);
    }

    $id =      $row['Id'];
    $type =    $row['Type'];
    $content = $row['Pdf'];
    $this->appendToOutput($content);
  
    // prepare name of the downloaded file
    if ($type == 2)
    {
      $filename = "faktura"; // TODO: make this string localizable
    }
    else
    {
      $filename = "proforma"; // TODO: make this string localizable
    }
    $filename .= "-";
    $filename .= $id;
    $filename .= ".pdf";

    // set HTTP headers
    $this->setHttpHeader("Content-type: application/pdf");
    $this->setHttpHeader("content-disposition: attachment; filename=\"$filename\"");
  }
}
$page = new PageDownloadInvoice($parameters);
?>