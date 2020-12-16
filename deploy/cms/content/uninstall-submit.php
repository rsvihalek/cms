<?php
/*
 *  Uninstall survey submit
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../page.php');

class PageUninstallSubmit extends Page
{
  public function __construct()
  {
    parent::__construct();
  }

  public function handleAction($action)
  {
    global $environment;

    if ($action == 'submit')
    {
      $product =    $environment->getParam('product');
      $reason =     $environment->getParam('reason');
      $email =      $environment->getParam('email');
      $additional = $environment->getParam('additional');
      
      actmonUninstallSurvey($product, $reason, $email, $additional);
      return true;
    }

    return parent::handleAction($action);
  }
}
$page = new PageUninstallSubmit();
?>