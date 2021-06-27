<?php
/*
 *  Parental control BETA subscription
 *
 *  (c) Copyright 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');

class PageSubscriptionBeta extends Page
{
  public function __construct()
  {
    parent::__construct();
  }

  protected function generateArgs(array &$args): void
  {
    global $account;
    global $environment;

    # TODO: check for already existing subscription
    //var_dump(debug_backtrace());
    //trigger_error('Breakpoint', E_USER_ERROR);

    $subscriptionuuid = $environment->generateUuid();
    $productid = 8;
    $accountid = $account['id'];
    $validuntil = $environment->getCurrentDateTime();
    $validuntil->add(DateInterval::createFromDateString('3 month'));
    $validuntil = $validuntil->format('Y-m-d');
    $insert = "INSERT INTO Subscription(Guid, ProductId, AccountId, Licenses, ValidUntil) " .
              "VALUES (0x$subscriptionuuid, $productid, $accountid, 1, '$validuntil')";
    sqlExecute($insert);
  
    // call parent implementation
    parent::generateArgs($args);
  }
}
$page = new PageSubscriptionBeta();
?>