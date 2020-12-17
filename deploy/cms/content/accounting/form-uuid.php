<?php
/*
 *  UUID based form page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../accounting/FormFactory.php');
include_once(__DIR__ . '/form.php');

class PageAccountingUuid extends PageAccountingForm
{
  private $uuid = '';

  public function __construct($parameters)
  {
    parent::__construct();

    $this->uuid = $parameters[0];
  }

  protected function createForm()
  {
    global $account;

    return formFromUuid($this->uuid, $account['id']);
  }
}
$page = new PageAccountingUuid($parameters);
?>