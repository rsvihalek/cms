<?php
/*
 *  Mail attachment download
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminMailAttachment extends Page
{
  private $attachmentId = '';

  public function __construct($parameters)
  {
    parent::__construct();

    $this->attachmentId = $parameters[0];
  }

  public function invoke()
  {
    global $environment;

    // TODO: check for access rights

    $query = sprintf("SELECT fn.Name, HEX(f.HashSha1) AS Hash, ft.Mime " .
                     "FROM MailSentAttachment msa LEFT OUTER JOIN FileNamed fn ON msa.FileNamedId=fn.Id " .
                     "LEFT OUTER JOIN File f ON fn.FileId=f.Id " .
                     "LEFT OUTER JOIN FileType ft ON f.Type=ft.Id " .
                     "WHERE msa.Id=%d",
                     $this->attachmentId);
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
$page = new PageAdminMailAttachment($parameters);
?>