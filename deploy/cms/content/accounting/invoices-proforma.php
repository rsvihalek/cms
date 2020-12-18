<?php
/*
 *  Proforma invoices page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/invoices.php');

class PageAccountingInvoicesProforma extends PageAccountingInvoices
{
  public function __construct($parameters)
  {
    parent::__construct(1, $parameters[0]);
  }
}
$page =  new PageAccountingInvoicesProforma($parameters);
?>