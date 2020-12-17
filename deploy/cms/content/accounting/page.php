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

    $this->texts['Accounting'] = '';
    $this->texts['Orders'] = '';
    $this->texts['BankAccounts'] = '';

    $this->links['Accounting'] = '';
    $this->links['AccountingOrders'] = '';
    $this->links['AccountingBankAccounts'] = '';
  }

  protected function generateIndex(): string
  {
    $index = '<h2>' . $this->texts['Accounting'] . '</h2>' . PHP_EOL;

    $index .= "<div class='content'>" . PHP_EOL;
    $index .= $this->generateALink('Accounting', $this->texts['Accounting']) . '<br />' . PHP_EOL;
    $index .= $this->generateALink('AccountingOrders', $this->texts['Orders']) . '<br />' . PHP_EOL;
    $index .= $this->generateALink('AccountingBankAccounts', $this->texts['BankAccounts']) . '<br />' . PHP_EOL;
    $index .= "</div>" . PHP_EOL;

    return $index;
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