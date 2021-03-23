<?php
/*
 *  Error reporting script
 *
 *  (c) Copyright 2019 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../script.php');

class ErrorScript extends ScriptOutput
{
  public function __construct()
  {
    parent::__construct();
  }

  public function invoke(): void
  {
    global $environment;

    $msg = $environment->getParam('msg');

    notificationMail('Error notification', $msg);
  }
}
$page = new ErrorScript();
?>