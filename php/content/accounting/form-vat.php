<?php
include_once(__DIR__ . '/../../accounting/FormVatReport.php');
include_once(__DIR__ . '/form.php');

class PageAccountingVatReport extends PageAccountingForm
{
  public function __construct($parameters)
  {
    global $account;

    parent::__construct($parameters);

    $portions = $this->yearPortion($parameters[0]);

    $this->form = new FormVatReport($account['id'], $portions['year'], $portions['quarter']);
  }
}
$page = new PageAccountingVatReport($parameters);
?>