<?php
/*
 *  User monitoring confirmation page
 *
 *  (c) Copyright 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../confirmation.php');
include_once(__DIR__ . '/page.php');

class PageActivitiesConfirmation extends PageActivities
{
  private $confirmuseruuid = '';

  public function __construct($params)
  {
    // call parent implementation
    parent::__construct();

    $this->confirmuseruuid = $params[0];
  }

  protected function generateActivitiesArgs(array &$args): void
  {
    global $account;

    // call parent implementation
    parent::generateActivitiesArgs($args);

    confirmUserMonitoring($account['dbid'], $this->confirmuseruuid, null);
  }
}
$page = new PageActivitiesConfirmation($parameters);
?>