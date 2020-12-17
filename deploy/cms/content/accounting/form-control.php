<?php
/*
 *  Control report form page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../accounting/FormControlReport.php');
include_once(__DIR__ . '/form.php');

class PageAccountingControlReport extends PageAccountingForm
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
    $form = new FormControlReport($account['id']);
    $form->initializeQuarter($portions['year'], $portions['quarter']);
    return $form;
  }
}
$page = new PageAccountingControlReport($parameters);
?>