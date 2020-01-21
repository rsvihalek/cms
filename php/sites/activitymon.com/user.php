<?php

// account.activitymon.com/user.php
$scriptid = 3;

include_once '../../frontend.php';

class frontendUser extends frontendPage
{
  function handleAction($action)
  {
    global $session;
    global $environment;
    global $url; // TODO: is this really  necessary to be global?

    // handle login action
    if ($action == 'login')
    {
      $user =     $environment->getParam('user');
      $password = $environment->getParam('password');

      if (sessionLogin($user, $password))
      {
          $sessionid = $session['id'];
          $userid =    $session['userid'];

          // redirect to the account summary
          $url = '/summary.php?session=' . $sessionid;
          $environment->setHeader('Location: ' . $url, TRUE, 303);

//          $GLOBALS['url'] = $url;
          logInformation('Session ' . $sessionid . ' created for ' . $user . ' user (' . $userid . ')');
      }
      return;
    }

    // handle logout action
    if ($action == 'logout')
    {
      sessionLogout();
      return;
    }

    // call parent implementation
    super::handleAction($action);
  }

  function generateBody()
  {
    global $url;

    if (sessionIsAnonymous())
    {
?>
<table class="invisible"><tr class="invisible">

  <td class="invisible"><img src="<?php echo(STATIC_ROOT); ?>login.png" width="92" height="92"/></td>

  <td class="invisible"><form action="/user.php" method="post">
    <input type="hidden" id="action" name="action" value="login" />

    <table class="invisible">
      <tr class="invisible"><td class="invisible"><table class="invisible">
        <tr><td class="invisible"><?php frontendEchoText('LoginName'); ?>:</td><td class="invisible"><input type="email" name="user" /></td></tr>
        <tr><td class="invisible"><?php frontendEchoText('Password'); ?>:</td><td class="invisible"><input type="password" name="password" /></td></tr>
      </table></td></tr>

      <tr class="invisible"><td class="invisible"><input type="submit" value="<?php frontendEchoText('Login'); ?>" /></td></tr>
    </table>

  </form></td>
</tr></table>
<?php
      frontendEchoText('CreateAccount');
    }
    else
    {
      echo('<p>You should be automatically redirect. Otherwise click <a href="' . $url . '">here</a>.</p>');
    }
  }
}

$page = new frontendUser();

include_once '../../frontend-session.php';
?>
