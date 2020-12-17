<?php
/*
 *  Account settings page
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAccountSettings extends PageAccount
{
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

    $this->texts['SettingsTitle'] = '';
    $this->texts['DifferentPswd'] = '';
    $this->texts['DifferentOldPswd'] = '';
  }

  public function handleAction($action)
  {
    global $account;
    global $session;
    global $environment;

    // handle "change password" action
    if ($action == 'changepwd')
    {
      // obtain request parameters
      $oldpassword =  $environment->getParam('password');
      $newpassword1 = $environment->getParam('newpassword1');
      $newpassword2 = $environment->getParam('newpassword2');

      // check for same password specification
      if ($newpassword1 != $newpassword2)
      {
        logInformation("Rejecting password change request, different new passwords");
        $this->errormsg = $this->texts['DifferentPswd'];
        return;
      }

      // obtain MD5 hash 
      $pswdmd5 = md5($oldpassword);

      // check the old password
      $select = "SELECT HEX(PasswordMd5) AS PasswordMd5 FROM AccountUser WHERE Id=" . $session['userid'];
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);
      if (strtolower($pswdmd5) != strtolower($row['PasswordMd5']))
      {
        logInformation("Rejecting password change request, invalid password specified");
        $this->errormsg = $this->texts['DifferentOldPswd'];
        return;
      }

      $pswdmd5 = md5($newpassword1);

      $update = "UPDATE AccountUser SET PasswordMd5=UNHEX('" . $pswdmd5 . "') WHERE Id=" . $session['userid'];
      sqlExecute($update);
      return;
    }

    // handle "update contact information" action
    if ($action == 'updatecontact')
    {
      // obtain billing information
      $accountBilling = $this->getBillingFromParams();

      # TODO: check received data for its maximal length
      $valid = true;

      // update account invoice information
      $this->updateAccountBilling($accountBilling);
      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }

  protected function title(): string
  {
    return $this->texts['SettingsTitle'];
  }

  protected function generateAccountBody(): string
  {
    $args = [
      'errormsg' => $this->errormsg,
      'contact' =>  $this->invoiceContact()
    ];

    return $this->renderTemplate('account/settings.html.twig', $args);
  }
}
$page = new PageAccountSettings();
?>