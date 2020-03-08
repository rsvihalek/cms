<?php
include_once(__DIR__ . '/../page.php');

class PageUser extends Page
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['LoginTitle'] = '';
    $this->texts['CreateAccount'] = '';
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
          // TODO: create localized link
          $url = '/cs/uvod';
          //$url = '/summary.php?session=' . $sessionid;
          $this->setHttpHeader('Location: ' . $url, TRUE, 303);

          logInformation('Session ' . $sessionid . ' created for ' . $user . ' user (' . $userid . ')');
      }
      return;
    }

    // handle logout action
/*    if ($action == 'logout')
    {
      sessionLogout();
      return;
    }*/

    // call parent implementation
    super::handleAction($action);
  }

  protected function title(): string
  {
    return $this->texts['LoginTitle'];
  }

  protected function generateBody(): string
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
$page = new PageUser();
?>