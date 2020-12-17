<?php
/*
 *  Account page base class
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');
include_once(__DIR__ . '/../../dbact.php');
include_once(__DIR__ . '/../../File.php');

class PageAccount extends PageContact
{
  public function __construct ()
  {
    parent::__construct();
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

  protected function generateIndex(): string
  {
    $args = [];
    return $this->renderTemplate('account/index.html.twig', $args);
  }

  protected function generateAccountBody(): string
  {
    return '';
  }
}
?>