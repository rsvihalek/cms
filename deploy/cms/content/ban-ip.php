<?php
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