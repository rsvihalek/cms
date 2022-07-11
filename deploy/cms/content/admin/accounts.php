<?php
/*
 *  User accounts page
 *
 *  (c) Copyright 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminAccounts extends PageAdmin
{
  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'delete')
    {
      $accountid = $environment->getParam('account');

      $delete = sprintf("DELETE FROM AccountUser WHERE AccountId=%d",
                        $accountid);
      sqlExecute($delete);

      $delete = sprintf("DELETE FROM Account WHERE Id=%d",
                        $accountid);
      sqlExecute($delete);

      $this->notify(Verbosity::Information, 'InfoAccountDeleted');

      return true;
    }

    // call parent implementatiom
    return parent::handleAdminAction($action);
  }

  protected function generateAdminBody(): string
  {
    // generate list of user accounts
    $select = sprintf("SELECT a.Id AS id, a.Email AS email, a.Created AS created " .
                      "FROM Account a " .
                      "ORDER BY Email ASC");

    // TODO: make created date user-friendly
    $args = [
      'accounts' => $this->sqlQueryToArray($select),
    ];
    return $this->renderTemplate('admin/accounts.html.twig', $args);
  }
}
$page = new PageAdminAccounts();
?>