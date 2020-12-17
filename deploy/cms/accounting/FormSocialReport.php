<?php
/*
 *  Social insurance report form
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/FormIncomeReport.php');

class FormSocialReport extends Form
{
  public function __construct($accountId)
  {
    $this->title = "Přehled o příjmech a výdajích OSVČ pro správu sociálního zabezpečení";
    parent::__construct(5, $accountId);

    $this->rows = [
      [
        'name' =>  'E.',
        'label' => 'Údaje o daňovém základu OSVČ',
        'type' =>  'label'
      ],
      [
        'name' =>  '25',
        'label' => 'Daňový základ',
        'type' =>  'money'
      ],
      [
        'name' =>  '26h',
        'label' => 'Počet měsíců, v nichž je SVČ považována za hlavní',
        'type' =>  'money'
      ],
      [
        'name' =>  '26v',
        'label' => 'Počet měsíců, v nichž je SVČ považována za vedlejší',
        'type' =>  'money'
      ],
      [
        'name' =>  '27h',
        'label' => 'Počet měsíců, v nichž jsem vykonával/a SVČ aspoň po část měsíce, hlavní',
        'type' =>  'money'
      ],
      [
        'name' =>  '27v',
        'label' => 'Počet měsíců, v nichž jsem vykonával/a SVČ aspoň po část měsíce, vedlejší',
        'type' =>  'money'
      ],
      [
        'name' =>  '28',
        'label' => 'Průměrný měsíční daňový základ',
        'type' =>  'money'
      ],
      // TODO: line 29
      [
        'name' =>  '30',
        'label' => 'Vypočtený vyměřovací základ',
        'type' =>  'money'
      ],
      // TODO: line 31
      [
        'name' =>  '32',
        'label' => 'Minimální vyměřovací základ',
        'type' =>  'money'
      ],
      [
        'name' =>  '33',
        'label' => 'Určený vyměřovací základ',
        'type' =>  'money'
      ],
      [
        'name' =>  '34',
        'label' => 'Vyměřovací základ ze zaměstnání',
        'type' =>  'money'
      ],
      [
        'name' =>  '35',
        'label' => 'Součet řádků 33 a 34',
        'type' =>  'money'
      ],
      [
        'name' =>  '36',
        'label' => 'Vyměřovací základ ze SVČ',
        'type' =>  'money'
      ],
      [
        'name' =>  '37',
        'label' => 'Pojistné na DP',
        'type' =>  'money'
      ],
      [
        'name' =>  '38',
        'label' => 'Úhrn zaplacených záloh na DP',
        'type' =>  'money'
      ],
      [
        'name' =>  '39',
        'label' => 'Rozdíl mezi Pojistným a Úhrnem záloh (37 – 38)',
        'type' =>  'money'
      ],

      [
        'name' =>  'H.',
        'label' => 'Výše zálohy na důchodové pojištění (DP) a pojistného na nemocenské pojištění (NP)',
        'type' =>  'label'
      ],
      [
        'name' =>  '40',
        'label' => 'Měsíční vyměřovací základ DP',
        'type' =>  'money'
      ],
      [
        'name' =>  '41',
        'label' => 'Měsíční záloha na DP',
        'type' =>  'money'
      ],
    ];
  }

  public function calculate(): void
  {
    $incomeReport = formIncomeReport($this->accountId, $this->year);

    $taxbase = $incomeReport->getTaxBase();
    $this->storeResultFloat('25', $taxbase);

    $mothsmain = 12.0;
    $this->storeResultFloat('26h', $mothsmain);
    $mothsside = 0.0;
    $this->storeResultFloat('26v', $mothsside);

    $this->storeResultFloat('27h', $mothsmain);
    $this->storeResultFloat('27v', $mothsside);

    $insurancebase = $taxbase / $mothsmain;
    $this->storeResultFloat('28', $insurancebase);

    // TODO: round up
    $calculatedbase = $taxbase * 0.5;
    $this->storeResultFloat('30', $calculatedbase);

    if ($calculatedbase < 98100)
    {
      $calculatedbase = 98100;
    }
    $this->storeResultFloat('32', $calculatedbase);
    $this->storeResultFloat('33', $calculatedbase);

    $employmentbase = 0.0;
    $this->storeResultFloat('34', $employmentbase);

    $totalbase = $calculatedbase + $employmentbase;
    $this->storeResultFloat('35', $totalbase);

    if ($totalbase < 1569552)
    {
      $base = $calculatedbase;
    }
    else
    {
      $base = 1569552.00 - $employmentbase;
      if ($base < 0)
      {
        $base = 0.0;
      }
    }
    $this->storeResultFloat('36', $base);

    $insurance = $this->roundUp($base * 0.292);
    $this->storeResultFloat('37', $insurance);

    $payed = 0.0;
    $this->storeResultFloat('38', $payed);

    $topay = $insurance - $payed;
    $this->storeResultFloat('39', $topay);

    $monthbase = $taxbase * 0.5 / $mothsmain;
    $this->storeResultFloat('40', $monthbase);

    $monthdeposit = $this->roundUp($monthbase * 0.292);
    $this->storeResultFloat('41', $monthdeposit);
  }

  public function getInsurance(): float
  {
    $this->ensureGenerated();
    return $this->results['37'];
  }

  public function getNextDeposit(): float
  {
    $this->ensureGenerated();
    return $this->results['41'];
  }
}

function formSocialReport($accountId, $year)
{
  $form = new FormSocialReport($accountId);
  $form->initializeYear($year);
  return $form;
}
?>