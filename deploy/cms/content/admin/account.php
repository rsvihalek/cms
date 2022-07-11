<?php
/*
 *  User account page
 *
 *  (c) Copyright 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminAccount extends PageAdmin
{
  private $accountid = 0;

  public function __construct($parameters)
  {
    parent::__construct();

    $this->accountid = $parameters[0];
  }

  protected function generateAdminBody(): string
  {
    $select = sprintf(
      "SELECT a.Id AS id, a.Email AS email " .
      "FROM Account a WHERE a.Id=%d",
      $this->accountid);
    $args = $this->sqlQueryToArgs($select);

    $select = sprintf(
      "SELECT au.Id as id, au.Login AS login, au.Created AS created " .
      "FROM AccountUser au " .
      "WHERE au.AccountId=%d " .
      "ORDER BY login ASC",
      $this->accountid);
    $args['users'] = $this->sqlQueryToArray($select);

    $select = sprintf(
      "SELECT ak.Guid as uuid, ak.Full AS full, ak.Type AS type, ak.Licenses AS licenses, " .
      "ak.Blacklisted AS blacklisted, ak.UpdateUntil AS updateuntil, " .
      "(SELECT COUNT(*) FROM Activation WHERE ActivationKeyGuid=ak.Guid) AS activations " .
      "FROM ActivationKey ak " .
      "WHERE ak.AccountId=%d " .
      "ORDER BY updateuntil DESC",
      $this->accountid);
    $args['keys'] = $this->sqlQueryToArray($select);

    $select = sprintf(
      "SELECT s.Guid as uuid, s.ValidUntil AS validuntil, " .
      "(SELECT COUNT(*) FROM Activation WHERE SubscriptionGuid=s.Guid) AS activations " .
      "FROM Subscription s " .
      "WHERE s.AccountId=%d " .
      "ORDER BY validuntil DESC",
      $this->accountid);
    $args['subscriptions'] = $this->sqlQueryToArray($select);

    return $this->renderTemplate('admin/account.html.twig', $args);
  }
}
$page = new PageAdminAccount($parameters);
?>