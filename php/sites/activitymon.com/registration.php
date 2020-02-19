<?php
include_once '../../pageobsolete.php';
include_once '../../confirmation.php';

// TODO: check for logged user and do some redirect

class frontendRegistration extends PageObsolete
{
  private $email = '';
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct(4);
  }

  public function title()
  {
    return $this->texts['Registration'];
  }

  public function handleAction($action)
  {
    global $environment;

    if ($action == 'register')
    {
      $user =      $environment->getParam('user');
      $password =  $environment->getParam('password');
      $password2 = $environment->getParam('password2');
  
      // check for posted data
      if ($password == $password2)
      {
        // check for already existing user
        $select = "SELECT Id FROM AccountUser WHERE Login='" . strtolower($user) . "'";
        $result = sqlSelect($select);
  
        $row = sqlFetchRow($result);
        sqlFreeResult($result);
        if (empty($row))
        {
          confirmAccount($user, $password, 1, 'account');
          $this->email = $user;
        }
        else
        {
          $this->errormsg = $this->texts['EmailRegistered'];
        }
      }
      else
      {
        $this->errormsg = $this->texts['DiffPasswords'];
      }
      return;
    }

    // call parent implementation
    parent::handleAction();
  }

  public function generateBody()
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

    return $this->renderTemplate('registration.html.twig', $args);
  }
}
function pageCreate()
{
  return new frontendRegistration();
}

pageProcess();
?>
