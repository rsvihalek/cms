<?php
/*
 *  Social insurance report form
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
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
        'name' =>  'D.',
        'label' => 'Údaje o daňovém základu OSVČ za rok 2020 a další údaje podle ustanovení § 15 zákona č. 589/1992 Sb.',
        'type' =>  'label'
      ],
      [
        'name' =>  '20',
        'label' => 'Daňový základ',
        'type' =>  'money'
      ],
      [
        'name' =>  '21h',
        'label' => 'Počet měsíců, v nichž je SVČ považována za hlavní',
        'type' =>  'money',
        'user' =>  12.0
      ],
      [
        'name' =>  '21v',
        'label' => 'Počet měsíců, v nichž je SVČ považována za vedlejší',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '22h',
        'label' => 'Počet měsíců, v nichž jsem vykonával/a SVČ aspoň po část měsíce, hlavní',
        'type' =>  'money'
      ],
      [
        'name' =>  '22v',
        'label' => 'Počet měsíců, v nichž jsem vykonával/a SVČ aspoň po část měsíce, vedlejší',
        'type' =>  'money'
      ],
      [
        'name' =>  '23h',
        'label' => 'Počet měsíců v období 3 – 8/2020, za které bude sníženo pojistné, hlavní',
        'type' =>  'money',
        'user' =>  6.0
      ],
      [
        'name' =>  '23v',
        'label' => 'Počet měsíců v období 3 – 8/2020, za které bude sníženo pojistné, vedlejší',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '24',
        'label' => 'Průměrný měsíční daňový základ',
        'type' =>  'money'
      ],
      // TODO: line 25
      [
        'name' =>  '26',
        'label' => 'Vypočtený vyměřovací základ',
        'type' =>  'money'
      ],
      // TODO: line 27
      [
        'name' =>  '28',
        'label' => 'Minimální vyměřovací základ',
        'type' =>  'money'
      ],
      [
        'name' =>  '29',
        'label' => 'Určený vyměřovací základ',
        'type' =>  'money'
      ],
      [
        'name' =>  '30',
        'label' => 'Vyměřovací základ ze zaměstnání',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '31',
        'label' => 'Součet řádků 29 a 30',
        'type' =>  'money'
      ],
      [
        'name' =>  '32',
        'label' => 'Vyměřovací základ ze SVČ',
        'type' =>  'money'
      ],
      [
        'name' =>  '33',
        'label' => 'Pojistné na DP',
        'type' =>  'money'
      ],
      [
        'name' =>  '34',
        'label' => 'Částka, o kterou se snižuje pojistné na DP',
        'type' =>  'money'
      ],
      [
        'name' =>  '35',
        'label' => 'Rozdíl mezi řádky 33 a 34',
        'type' =>  'money'
      ],
      [
        'name' =>  '36',
        'label' => 'Úhrn zaplacených záloh na DP',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '37',
        'label' => 'Výsledný Doplatek/Přeplatek (rozdíl mezi řádky 35 a 36)',
        'type' =>  'money'
      ],

      [
        'name' =>  'F.',
        'label' => 'Výše zálohy na důchodové pojištění (DP) a pojistného na nemocenské pojištění (NP)',
        'type' =>  'label'
      ],
      [
        'name' =>  '38',
        'label' => 'Měsíční vyměřovací základ DP',
        'type' =>  'money'
      ],
      [
        'name' =>  '39',
        'label' => 'Měsíční záloha na DP',
        'type' =>  'money'
      ],
    ];
  }

  public function calculate(): void
  {
    // call parent implementation
    parent::calculate();

    $incomeReport = formIncomeReport($this->accountId, $this->year);

    $taxbase = $incomeReport->getTaxBase();
    $this->storeResultFloat('20', $taxbase);

    $mothsmain = $this->getResultFloat('21h');
    $mothsside = $this->getResultFloat('21v');

    $this->storeResultFloat('22h', $mothsmain);
    $this->storeResultFloat('22v', $mothsside);

    $mothsdecmain = $this->getResultFloat('23h');
    $mothsdecside = $this->getResultFloat('23v');

    $insurancebase = $taxbase / $mothsmain;
    $this->storeResultFloat('24', $insurancebase);

    // TODO: round up
    $calculatedbase = $taxbase * 0.5;
    $this->storeResultFloat('26', $calculatedbase);

    if ($calculatedbase < 98100)
    {
      $calculatedbase = 98100;
    }
    $this->storeResultFloat('28', $calculatedbase);
    $this->storeResultFloat('29', $calculatedbase);

    $employmentbase = $this->getResultFloat('30');

    $totalbase = $calculatedbase + $employmentbase;
    $this->storeResultFloat('31', $totalbase);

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
    $this->storeResultFloat('32', $base);

    $insurance = $this->roundUp($base * 0.292);
    $this->storeResultFloat('33', $insurance);

    $decrement = (2544.0 * $mothsdecmain) + (1018.0 * $mothsdecside);
    $this->storeResultFloat('34', $decrement);

    $topay = $insurance - $decrement;
    $this->storeResultFloat('35', $topay);

    $payed = $this->getResultFloat('36');

    $topay -= $payed;
    $this->storeResultFloat('37', $topay);

    $monthbase = $taxbase * 0.5 / $mothsmain;
    $this->storeResultFloat('38', $monthbase);

    $monthdeposit = $this->roundUp($monthbase * 0.292);
    $this->storeResultFloat('39', $monthdeposit);
  }

  public function getInsurance(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('35');
  }

  public function getInsuranceToPay(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('37');
  }

  public function getNextDeposit(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('39');
  }
}

function formSocialReport($accountId, $year)
{
  $form = new FormSocialReport($accountId);
  $form->initializeYear($year);
  return $form;
}
?>