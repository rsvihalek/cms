<?php
include_once(__DIR__ . '/../../page.php');
include_once(__DIR__ . '/../../dbact.php');
include_once(__DIR__ . '/../../File.php');

class PageAccount extends PageContact
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['Registration'] = '';

    $this->links['Account'] = '';
    $this->links['AccountSettings'] = '';
    $this->links['AccountLogout'] = '';
    $this->links['AccountLogin'] = '';
    $this->links['AccountRegistration'] = '';
  }

  protected function generateBody(): string
  {
    $output = '';
    if (sessionIsAnonymous())
    {
      $output = $this->loginForm();
    }
    else
    {
      $output = $this->generateAccountBody();
    }

    return $output;
  }

  protected function loginForm(): string
  {
    $output = $this->renderTemplate('account/login.html.twig');
    return $output;
  }

  protected function generateIndex(): string
  {
    $args = [
    ];
    return $this->renderTemplate('account/index.html.twig', $args);
  }

  protected function generateAccountBody(): string
  {
    return '';
  }
}
?>