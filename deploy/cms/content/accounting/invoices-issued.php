<?php
/*
 *  Issued invoices page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/invoices.php');

class PageAccountingInvoicesIssued extends PageAccountingInvoices
{
  public function __construct($parameters)
  {
    parent::__construct(2, $parameters[0]);
  }
}
$page =  new PageAccountingInvoicesIssued($parameters);
?>