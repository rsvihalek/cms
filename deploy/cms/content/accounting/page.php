<?php
/*
 *  Accounting page base class
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../admin/page.php');

// TODO: use own base class instead of the PageAdmin
class PageAccounting extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();
  }

  protected function generateIndex(): string
  {
    $args = [];
    return $this->renderTemplate('accounting/index.html.twig', $args);
  }

  protected function yearPortion(string $yearPortion)
  {
    global $environment;

    $parts = explode('-', $yearPortion);
    if (count($parts) != 2)
    {
      logWarning("Invalid count of parts: $yearPortion");
      $environment->exitScript(500);
    }
    $year =    intval($parts[0]);
    $quarter = 0;
    $month =   0;

    $quarters = [
      'i' =>   1,
      'ii' =>  2,
      'iii' => 3,
      'iv' =>  4
    ];
    $portion = $parts[1];
    if (array_key_exists($portion, $quarters))
    {
      $quarter = $quarters[$portion];
    }
    else
    {
      $month = intval($portion);
    }

    return [
      'year' =>    $year,
      'quarter' => $quarter,
      'month' =>   $month
    ];
  }
}
?>