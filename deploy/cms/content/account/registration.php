<?php
/*
 *  Account registration page
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../confirmation.php');

// TODO: check for logged user and do some redirect

class PageAccountRegistration extends PageAccount
{
  private $email = '';
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

    $this->texts['DiffPasswords'] = '';
    $this->texts['EmailRegistered'] = '';
    $this->texts['EmailInvalid'] = '';
    $this->texts['AccountMail'] = '';
  }

  public function handleAction($action)
  {
    global $environment;

    if ($action == 'register')
    {
      $user =      $environment->getParam('user');
      $password =  $environment->getParam('password');
      $password2 = $environment->getParam('password2');
  
      // check for valid e-mail address
      if (!actmonIsEmail($user))
      {
        $this->errormsg = $this->texts['EmailInvalid'];
        return;
      }

      // check for different passwords
      if ($password != $password2)
      {
        $this->errormsg = $this->texts['DiffPasswords'];
        return;
      }

      // check for already existing user
      $select = "SELECT Id FROM AccountUser WHERE Login='" . strtolower($user) . "'";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      sqlFreeResult($result);
      if (empty($row))
      {
        confirmAccount($user, $password, 1, 'MailAccount');
        $this->email = $user;
      }
      else
      {
        $this->errormsg = $this->texts['EmailRegistered'];
      }
      
      return;
    }

    // call parent implementation
    parent::handleAction();
  }

  protected function generateBody(): string
  {
    $args = [
      'errormsg' => $this->errormsg,
      'email' => $this->email
    ];

    if (!empty($this->email))
    {
      $params['%EMAIL%'] = $this->email;
      actmonReplace($this->texts['AccountMail'], $params);
    }

    return $this->renderTemplate('account/registration.html.twig', $args);
  }
}
$page = new PageAccountRegistration();
?>