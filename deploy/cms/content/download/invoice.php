<?php
/*
 *  Invoice PDF download
 *
 *  (c) Copyright 2020 - 2023, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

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
                      "FROM InvoiceFile invf LEFT OUTER JOIN FileNamed fn ON invf.FileNamedId=fn.Id " .
                      "LEFT OUTER JOIN File f ON fn.FileId=f.Id " .
                      "LEFT OUTER JOIN FileType ft ON f.Type=ft.Id " .
                      "WHERE invf.Uuid=0x%s",
                      $this->invoiceFileUuid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      logWarning("Invalid file requested: " . $this->invoiceFileUuid);
      $environment->exitScript(404);
    }

    $sha1 = strtolower($row['HashSha1']);
    $name = $row['Name'];
    $size = $row['Size'];
    $mime = $row['Mime'];

    $fileName = $environment->getBlobFileName($sha1);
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
}
$page = new PageDownloadInvoice($parameters);
?>