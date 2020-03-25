<?php
include_once(__DIR__ . '/../page.php');
include_once(__DIR__ . '/../confirmation.php');

class PageAccountPasswordReset extends Page
{
  private $body = '';
  private $errormsg = '';

  public function __construct()
  {
    // call parent implementation
    parent::__construct();
  
    $this->texts['AccountPasswordReset'] = '';
    $this->texts['ResetPwd'] = '';
    $this->texts['DifferentPswd'] = '';
    $this->texts['InvalidUser'] = '';
    $this->texts['ResetMailSent'] = '';

    $this->links['AccountPasswordReset'] = '';
  }

  protected function title(): string
  {
    return $this->texts['AccountPasswordReset'];
  }

  public function handleAction($action)
  {
    global $environment;
    
    if ($action == 'resetpwd')
    {
      // obtain password reset information
      $user =      $environment->getParam('user');
      $password =  $environment->getParam('password');
      $password2 = $environment->getParam('password2');

      // check for the same password
      if ($password != $password2)
      {
        $this->errormsg = $this->texts['DifferentPswd'];
        return;
      }

      // check if the user account exists
      $select = "SELECT Id FROM AccountUser WHERE Login='" . strtolower($user) . "'";
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if (empty($row))
      {
        $this->errormsg = $this->texts['InvalidUser'];
        return;
      }

      confirmAccount($user, $password, 3, 'account-reset');
      $this->body = $this->texts['ResetMailSent'];
      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }

  protected function generateBody(): string
  {
    if (empty($this->body))
    {
      $args = [];
      $output = $this->renderTemplate('password-reset.html.twig', $args);
    }
    else
    {
      $output = $this->body;
    }

    return $output;
  }
}
$page = new PageAccountPasswordReset();
?>