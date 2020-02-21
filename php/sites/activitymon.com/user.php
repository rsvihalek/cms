<?php
include_once '../../pageobsolete.php';

class frontendUser extends PageObsolete
{
  public function __construct()
  {
    parent::__construct(3);
  }

  public function handleAction($action)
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
          $this->setHttpHeader('Location: ' . $url, TRUE, 303);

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
      $output = $this->renderTemplate('user.html.twig');
      //frontendEchoText('CreateAccount');
    }
    else
    {
      // TODO: make the following string localizable
      $output = '<p>Přihlášení proběhlo úspěšně, budete automaticky přesměrováni na úvodní stránku. ' .
                'Pokud se tak nestane klepněte <a href="' . $url . '">zde</a>.</p>';
    }

    return $output;
  }
}
function pageCreate()
{
  return new frontendUser();
}

pageProcess();
?>
