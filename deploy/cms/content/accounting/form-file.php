<?php
/*
 *  Form file download implementation
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');

class PageAccountingFile extends Page
{
  private $formFileUuid = '';

  public function __construct($parameters)
  {
    parent::__construct();

    $this->formFileUuid = $parameters[0];
  }

  public function invoke()
  {
    global $environment;

    // TODO: check for access rights

    $query = sprintf("SELECT fn.Name, HEX(f.HashSha1) AS Hash, ft.Mime " .
                     "FROM FormFile ff LEFT OUTER JOIN FileNamed fn ON ff.FileNamedId=fn.Id " .
                     "LEFT OUTER JOIN File f ON fn.FileId=f.Id " .
                     "LEFT OUTER JOIN FileType ft ON f.Type=ft.Id " .
                     "WHERE ff.Uuid=0x%s",
                      $this->formFileUuid);
    $result = sqlSelect($query);
    if ($row = sqlFetchRow($result))
    {
      $name = $row['Name'];
      $mime = $row['Mime'];
      $hash = $row['Hash'];

      $fileName = $environment->getPathBlobs() . strtolower($hash);

      $file = fopen($fileName, "rb");
      $content = fread($file, filesize($fileName));
      fclose($file);
    }
    sqlFreeResult($result);

    $this->setHttpHeader("Content-type: $mime");
    $this->setHttpHeader("content-disposition: attachment; filename=\"$name\"");
    $this->appendToOutput($content);
  }
}
$page = new PageAccountingFile($parameters);
?>