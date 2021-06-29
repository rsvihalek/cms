<?php
/*
 *  Health insurance report form
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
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
        'type' =>  'money',
        'user' =>  12.0
      ],
      [
        'name' =>  '5',
        'label' => 'Z řádku 4 počet měsíců, kdy byla OSVČ pojištěna u VZP ČR',
        'type' =>  'money'
      ],
      [
        'name' =>  '6',
        'label' => 'Počet měsíců, ve kterých platil pro OSVČ minimální vyměřovací základ',
        'type' =>  'money',
        'user' =>  0.0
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
/*      [
        'name' =>  '40',
        'label' => '0,135 x 0,5 x Řádek 12 / Řádek 4 (zaokr. na Kč nahoru, pro > 2352 zapíše se 2352)',
        'type' =>  'money',
        'user' =>  0.0
      ],*/
      [
        'name' =>  '41',
        'label' => 'Úhrn zaplacených záloh na pojistné',
        'type' =>  'money',
        'user' =>  0.0
      ],
/*      [
        'name' =>  '41a',
        'label' => 'Covid zálohy: (6a x 2352 + 6b x Řádek 40)',
        'type' =>  'money',
        'user' =>  0.0
      ],*/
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
    // call parent implementation
    parent::calculate();

    $incomeReport = formIncomeReport($this->accountId, $this->year);

    $sales = $incomeReport->getIncome();
    $this->storeResultFloat('1', $sales);

    $spent = $incomeReport->getSpent();
    $this->storeResultFloat('2', $spent);

    $months = $this->getResultFloat('4');
    $this->storeResultFloat('5', $months);

    $minmonths = $this->getResultFloat('6');
    $minimum = $minmonths * 17417.50;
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

/*    $covid = 0.135 * 0.5 * $income / $months;
    if ($covid > 2352)
    {
      $covid = 2352;
    }
    $this->storeResultFloat('40', $covid);*/
    
    $payed = $this->getResultFloat('41');

/*    $covid *= 6;
    $this->storeResultFloat('41a', $covid);*/

    $return = $payed /*+ $covid*/ - $insurance;
    $this->storeResultFloat('43', $return);

    $deposit = 0.135 * 0.5 * $income / $months;
    $this->storeResultFloat('51', $deposit);
  }

  public function getInsurance(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('16');
  }

  public function getInsuranceToPay(): float
  {
    $this->ensureGenerated();
    return -$this->getResultFloat('43');
  }

  public function getNextDeposit(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('51');
  }
}
?>