<?php
/*
 *  Summary report form page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../accounting/FormSummaryReport.php');
include_once(__DIR__ . '/form.php');

class PageAccountingSummaryReport extends PageAccountingForm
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
    $form = new FormSummaryReport($account['id']);
    $form->initializeMonth($portions['year'], $portions['month']);
    return $form;
  }
}
$page = new PageAccountingSummaryReport($parameters);
?>