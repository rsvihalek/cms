<?php
/*
 *  Social insurance report form page
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../accounting/FormSocialReport.php');
include_once(__DIR__ . '/form.php');

class PageAccountingSocialReport extends PageAccountingForm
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
    
    return formSocialReport($account['id'], $this->year);
  }

  protected function actionNewValues(): void
  {
    // call parent implementation
    parent::actionNewValues();

    // invalidate annual report
    formInvalidateAnnualReport($this->year);
  }
}
$page = new PageAccountingSocialReport($parameters);
?>