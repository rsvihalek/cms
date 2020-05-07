<?php
include_once(__DIR__ . '/../../accounting/FormSummaryReport.php');
include_once(__DIR__ . '/form.php');

class PageAccountingSummaryReport extends PageAccountingForm
{
  public function __construct($parameters)
  {
    global $account;

    parent::__construct($parameters);

    $portions = $this->yearPortion($parameters[0]);

    $this->form = new FormSummaryReport($account['id'], $portions['year'], $portions['month']);
  }
}
$page = new PageAccountingSummaryReport($parameters);
?>