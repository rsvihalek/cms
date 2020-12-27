<?php
/*
 *  Account login page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAccountLogin extends PageAccount
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['LoginTitle'] = '';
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
        $url = path('Account');
        $this->setHttpHeader("Location: $url", TRUE, 303);

        logInformation("Session $sessionid created for $user user ($userid)");
      }
      else
      {
        $this->notify(Verbosity::Error, 'ErrorLoginFailed');
      }
      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }

  protected function title(): string
  {
    return $this->texts['LoginTitle'];
  }

  protected function generateAccountBody(): string
  {
    global $url;
    
    // TODO: make the following string localizable
    $output = '<p>Přihlášení proběhlo úspěšně, budete automaticky přesměrováni na úvodní stránku. ' .
              'Pokud se tak nestane klepněte <a href="' . $url . '">zde</a>.</p>';

    return $output;
  }
}
$page = new PageAccountLogin();
?>