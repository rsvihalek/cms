<?php

// account.activitymon.com/password-reset.php
$scriptid = 5;

include_once '../frontend.php';
include_once '../confirmation.php';

class frontendPasswordReset extends frontendPage
{
  private $texts = null;
  private $body = '';
  private $errormsg = '';

  public function __construct()
  {
    $this->texts = array (
      'ResetPwd'      => '',
      'DifferentPswd' => '',
      'InvalidUser'   => '',
      'ResetMailSent' => ''
    );

    // call parent implementation
//    parent::__construct();
  }

  public function generateHead()
  {
    // call parent implementation
    parent::generateHead();

    // TODO: move text loading to the parent class
    frontendLoadHtml($this->texts);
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

  public function generateBody()
  {
    if (empty($this->body))
    {
?>
<table class="invisible"><tr class="invisible">

<td class="invisible"><img src="<?php echo(STATIC_ROOT); ?>login.png" width="92" height="92"/></td>

<td class="invisible"><form action="/password-reset.php" method="post">
  <input type="hidden" id="action" name="action" value="resetpwd" />

  <table class="invisible">
    <tr class="invisible"><td class="invisible"><table class="invisible">
      <tr><td class="invisible"><?php frontendEchoText('LoginName'); ?>:</td><td class="invisible"><input type="email" name="user" /></td></tr>
      <tr><td class="invisible"><?php frontendEchoText('Password'); ?>:</td><td class="invisible"><input type="password" name="password" /></td></tr>
      <tr><td class="invisible"><?php frontendEchoText('Password2'); ?>:</td><td class="invisible"><input type="password" name="password2" /></td></tr>
    </table></td></tr>

    <tr class="invisible"><td class="invisible"><input type="submit" value="<?php echo($this->texts['ResetPwd']); ?>" /></td></tr>
  </table>

</form></td>
</tr></table>
<?php
    }
    else
    {
      echo($this->body);
    }
  }
}

$page = new frontendPasswordReset();

include_once '../frontend-session.php';
?>
