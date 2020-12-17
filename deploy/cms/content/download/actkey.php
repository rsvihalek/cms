<?php
/*
 *  Activation key PDF download
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');
include_once(__DIR__ . '/../../actkey.php');

class PageDownloadActKey extends Page
{
  private $filename = '';
  private $activationKeyUuid = '';

  public function __construct($parameters)
  {
    parent::__construct();

    $this->activationKeyUuid = $parameters[0];
  }

  public function invoke()
  {
    // TODO: check for access rights

    $actkey = new actkey($this->activationKeyUuid);
    $this->appendToOutput($actkey->generatePdf());
    $this->filename = 'activation-key.pdf';

    // set HTTP headers
    $this->setHttpHeader('Content-type: application/pdf');
    $this->setHttpHeader("content-disposition: attachment; filename=\"" . $this->filename . "\"");
  }
}
$page = new PageDownloadActKey($parameters);
?>