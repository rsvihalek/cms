<?php
include_once(__DIR__ . '/../../accounting/FormControlReport.php');
include_once(__DIR__ . '/form.php');

class PageAccountingControlReport extends PageAccountingForm
{
  public function __construct($parameters)
  {
    global $account;

    parent::__construct($parameters);

    $portions = $this->yearPortion($parameters[0]);

    $this->form = new FormControlReport($account['id'], $portions['year'], $portions['quarter']);
  }
}
$page = new PageAccountingControlReport($parameters);
?>