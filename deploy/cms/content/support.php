<?php
/*
 *  Support page
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../page.php');

class PageSupport extends Page
{
  public function __construct()
  {
    parent::__construct();
  }

  protected function generateArgs(array &$args): void
  {
    parent::generateArgs($args);

    $script = [
      'type' => 'text/javascript',
      'src' =>  'https://static.activitymon.com/account/v1/collapse.js',
    ];
    array_push($args['scripts'], $script);
  }

/*  public function handleAction($action)
  {
    global $environment;

    if ($action == "send")
    {
      $subject = $environment->getParam('subject');
      $message = $environment->getParam('message');

      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }*/
}
$page = new PageSupport();
?>