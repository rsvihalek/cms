<?php
include_once(__DIR__ . '/../user.php');

class PageAccountLogout extends PageUser
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['LoginTitle'] = '';
    $this->texts['CreateAccount'] = '';
  }

  protected function title(): string
  {
    return $this->texts['LoginTitle'];
  }

  protected function generateBody(): string
  {
    if (!sessionIsAnonymous())
    {
      sessionLogout();
    }

    return parent::generateBody();
  }
}
$page = new PageAccountLogout();
?>