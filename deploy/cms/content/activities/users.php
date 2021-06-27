<?php
/*
 *  Applications activities page
 *
 *  (c) Copyright 2019 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageActivitiesUsers extends PageActivities
{
  public function __construct()
  {
    parent::__construct();

    $this->templateName = 'activities/users.html.twig';
  }

  protected function generateActivitiesArgs(array &$args): void
  {
    global $account;

    // update application usage statistics for current account
    $dbconn = $this->dbconn;
    //$dbconn->updateApplicationUsage($account['id']);

    // call parent implementation
    parent::generateActivitiesArgs($args);

    if (count($this->users) == 0)
    {
      $status = $this->getAccountStatus();
    }
    else
    {
      $status = AccountStatus::Ready;
    }

    $args['status'] = $status;
  }
}
$page = new PageActivitiesUsers();
?>