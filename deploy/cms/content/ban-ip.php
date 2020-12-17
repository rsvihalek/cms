<?php
/*
 *  IP address banning implementation
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../page.php');

class PageBanIp extends Page
{
  public function __construct()
  {
    parent::__construct();

    throw new HackerException();
  }
}
$page = new PageBanIp();
?>