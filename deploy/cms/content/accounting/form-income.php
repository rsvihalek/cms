<?php
/*
 *  Income report form page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../accounting/FormIncomeReport.php');
include_once(__DIR__ . '/form.php');

class PageAccountingIncomeReport extends PageAccountingForm
{
  private $year = 2020;

  public function __construct($parameters)
  {
    parent::__construct();

    $this->year = $parameters[0];
  }

  protected function createForm()
  {
    global $account;
    
    return formIncomeReport($account['id'], $this->year);
  }
}
$page = new PageAccountingIncomeReport($parameters);
?>