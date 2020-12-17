<?php
/*
 *  Form PDF generation
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../accounting/FormFactory.php');
include_once(__DIR__ . '/../../page.php');

class PageAccountingPdf extends Page
{
  private $formUuid = '';

  public function __construct($parameters)
  {
    parent::__construct();

    $this->formUuid = $parameters[0];
  }

  public function invoke()
  {
    global $account;
    global $environment;

    // TODO: check for access rights

    $form = formFromUuid($this->formUuid, $account['id']);
    $name = $form->getTitle() . '.pdf';
    $pdf = $form->getPdf();
    $mime = 'application/pdf';

    $this->setHttpHeader("Content-type: $mime");
    $this->setHttpHeader("content-disposition: attachment; filename=\"$name\"");
    $this->appendToOutput($pdf);
  }
}
$page = new PageAccountingPdf($parameters);
?>