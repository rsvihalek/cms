<?php
/*
 *  Received invoices page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/invoices.php');

class PageAccountingInvoicesReceived extends PageAccountingInvoices
{
  public function __construct($parameters)
  {
    parent::__construct(3, $parameters[0]);

    $this->texts['AdminReceived'] = '';
  }

/*  protected function handleAdminAction(string $action): bool
  {
    return parent::handleAdminAction($action);
  }*/
  
  protected function title(): string
  {
    return $this->texts['AdminReceived'];
  }
}
$page =  new PageAccountingInvoicesReceived($parameters);
?>