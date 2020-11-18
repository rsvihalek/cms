<?php
include_once(__DIR__ . '/login.php');

class PageAccountLogout extends PageAccountLogin
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['LoginTitle'] = '';
  }

  protected function title(): string
  {
    return $this->texts['LoginTitle'];
  }

  protected function generateAccountBody(): string
  {
    sessionLogout();

    return $this->loginForm();
  }
}
$page = new PageAccountLogout();
?>