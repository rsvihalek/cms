<?php
/*
 *  Quarterly VAT report form page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../accounting/FormVatReport.php');
include_once(__DIR__ . '/form.php');

class PageAccountingVatReport extends PageAccountingForm
{
  private $portion = '';

  public function __construct($parameters)
  {
    parent::__construct();

    $this->portion = $parameters[0];
  }

  protected function createForm()
  {
    global $account;

    $portions = $this->yearPortion($this->portion);
    $form = new FormVatReport($account['id']);
    $form->initializeQuarter($portions['year'], $portions['quarter']);
    return $form;
  }
}
$page = new PageAccountingVatReport($parameters);
?>