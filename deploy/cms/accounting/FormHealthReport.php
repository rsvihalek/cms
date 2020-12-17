<?php
/*
 *  Health insurance report form
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/FormIncomeReport.php');

class FormHealthReport extends Form
{
  public function __construct($accountId)
  {
    $this->title = "Přehled OSVČ pro VZP";
    parent::__construct(4, $accountId);

    $this->rows = [
      [
        'name' =>  '4.',
        'label' => 'Pojistné OSVČ',
        'type' =>  'label'
      ],
      [
        'name' =>  '1',
        'label' => 'Příjmy',
        'type' =>  'money'
      ],
      [
        'name' =>  '2',
        'label' => 'Výdaje',
        'type' =>  'money'
      ],
      [
        'name' =>  '4',
        'label' => 'Počet měsíců trvání samostatné výdělečné činnosti',
        'type' =>  'money'
      ],
      [
        'name' =>  '5',
        'label' => 'Z řádku 4 počet měsíců, kdy byla OSVČ pojištěna u VZP ČR',
        'type' =>  'money'
      ],
      [
        'name' =>  '6',
        'label' => 'Počet měsíců, ve kterých platil pro OSVČ minimální vyměřovací základ',
        'type' =>  'money'
      ],
      [
        'name' =>  '9',
        'label' => '16 349,50 Kč x Řádek 6',
        'type' =>  'money'
      ],
      [
        'name' =>  '12',
        'label' => 'Řádek 1 - Řádek 2',
        'type' =>  'money'
      ],
      [
        'name' =>  '14',
        'label' => 'Vyměřovací základ',
        'type' =>  'money'
      ],
      [
        'name' =>  '16',
        'label' => 'Pojistné',
        'type' =>  'money'
      ],
      [
        'name' =>  '5.',
        'label' => 'Přeplatek (Doplatek)',
        'type' =>  'label'
      ],
      [
        'name' =>  '41',
        'label' => 'Úhrn zaplacených záloh na pojistné',
        'type' =>  'money'
      ],
      [
        'name' =>  '43',
        'label' => 'Přeplatek (Doplatek)',
        'type' =>  'money'
      ],
      [
        'name' =>  '5.',
        'label' => 'Nová výše zálohy',
        'type' =>  'label'
      ],
      [
        'name' =>  '51',
        'label' => '0,135 x 0,5 x Řádek 12 / Řádek 4',
        'type' =>  'money'
      ],
    ];
  }

  public function calculate(): void
  {
    $incomeReport = formIncomeReport($this->accountId, $this->year);

    $sales = $incomeReport->getIncome();
    $this->storeResultFloat('1', $sales);

    $spent = $incomeReport->getSpent();
    $this->storeResultFloat('2', $spent);

    $months = 12.0;
    $this->storeResultFloat('4', $months);
    $this->storeResultFloat('5', $months);

    $minmonths = 0.0;
    $this->storeResultFloat('6', $minmonths);
    $minimum = $minmonths * 16349.50;
    $this->storeResultFloat('9', $minimum);

    $income = $sales - $spent;
    $this->storeResultFloat('12', $income);

    $base = $income * 0.5;
    if ($base < $minimum)
    {
      $base = $minimum;
    }
    $this->storeResultFloat('14', $base);

    $insurance = $this->roundUp(0.135 * ($base * $months) / $months);
    $this->storeResultFloat('16', $insurance);

    $payed = 0.0;
    $this->storeResultFloat('41', $insurance);

    $return = $payed - $insurance;
    $this->storeResultFloat('43', $return);

    $deposit = 0.135 * 0.5 * $income / $months;
    $this->storeResultFloat('51', $deposit);
  }

  public function getInsurance(): float
  {
    $this->ensureGenerated();
    return $this->results['16'];
  }

  public function getNextDeposit(): float
  {
    $this->ensureGenerated();
    return $this->results['51'];
  }
}

function formHealthReport($accountId, $year)
{
  $form = new FormHealthReport($accountId);
  $form->initializeYear($year);
  return $form;
}
?>