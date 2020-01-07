<?php

// account.activitymon.com/registration.php
$scriptid = 4;

include_once '../../frontend.php';
include_once '../../confirmation.php';

// TODO: check for logged user and do some redirect

class frontendRegistration extends frontendPage
{
  private $email = '';
  private $errormsg = '';

  public function title()
  {
    return frontendText('Registration');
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
        if (empty($row))
        {
          confirmAccount($user, $password, 1, 'account');
          $this->email = $user;
        }
        else
        {
          $this->errormsg = frontendText('EmailRegistered');
        }
        sqlFreeResult($result);
      }
      else
      {
        $this->errormsg = frontendText('DiffPasswords');
      }
      return;
    }

    // call parent implementation
    parent::handleAction();
  }

  public function generateBody()
  {
    if (!empty($this->errormsg))
    {
      echo($this->errormsg . "\n");
    }

    if (empty($this->email))
    {
?>
<form action="/registration.php" method="post">
  <input type="hidden" name="action" id="action" value="register" />

  <table class="invisible">
    <tr class="invisible"><td class="invisible"><table class="invisible">
      <tr class="invisible"><td class="invisible"><?php frontendEchoText('LoginName'); ?>:</td><td class="invisible"><input type="text" name="user" /></td></tr>
      <tr class="invisible"><td class="invisible"><?php frontendEchoText('Password'); ?>:</td><td class="invisible"><input type="password" name="password" /></td></tr>
      <tr class="invisible"><td class="invisible"><?php frontendEchoText('Password2'); ?>:</td><td class="invisible"><input type="password" name="password2" /></td></tr>
    </table></td></tr>

    <tr><td class="invisible"><input type="submit" value="<?php frontendEchoText('Register'); ?>" /></td></tr>
  </table>
</form>
<?php
    }
    else
    {
      $params['%EMAIL%'] = $this->email;
      frontendEchoText('AccountMail', $params);
    }
  }
}

$page = new frontendRegistration();

include_once '../../frontend-session.php';
?>
