<?php
/*
 *  Income report form
 *
 *  (c) Copyright 2020 - 2023, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/Form.php');

class FormIncomeReport extends Form
{
  public function __construct($accountId)
  {
    $this->title = "PŘIZNÁNÍ k dani z příjmů fyzických osob";
    parent::__construct(6, $accountId);

    $this->rows = [
      [
        'name' =>  '2.',
        'label' => 'Dílčí základy daně z příjmů fyzických osob podle § 6, § 7, § 8, § 9 a § 10 zákona, základ daně a ztráta',
        'type' =>  'label'
      ],
      [
        'name' =>  '37',
        'label' => 'Dílčí základ daně nebo ztráta ze samostatné činnosti podle § 7 zákona (ř. 113 přílohy č. 1 DAP)',
        'type' =>  'money'
      ],
      [
        'name' =>  '39',
        'label' => 'Dílčí základ daně nebo ztráta z najmu podle § 9 zákona',
        'type' =>  'money',
        'user' =>   0.0
      ],
      [
        'name' =>  '41',
        'label' => 'Úhrn řádků (ř. 37 + ř. 38 + ř. 39 + ř. 40).',
        'type' =>  'money'
      ],
      [
        'name' =>  '42',
        'label' => 'Základ daně (36a + kladná hodnota z ř. 41)',
        'type' =>  'money'
      ],
      [
        'name' =>  '45',
        'label' => 'Základ daně po odečtení ztráty (ř. 42 – ř. 44)',
        'type' =>  'money'
      ],
      [
        'name' =>  '3.',
        'label' => 'ODDÍL – Nezdanitelné části základu daně, odčitatelné položky a daň celkem',
        'type' =>  'label'
      ],
      [
        'name' =>  '46',
        'label' => 'Odst. 1 zákona (hodnota bezúplatného plnění – daru/darů)',
        'type' =>  'money'
      ],
      [
        'name' =>  '47',
        'label' => 'Odst. 3 a 4 zákona (odečet úroků)',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '48',
        'label' => 'Odst. 5 zákona (penzijní připojištění, penzijní pojištění a doplňkové penzijní spoření)',
        'type' =>  'money',
        'user' =>  24000.0
      ],
      [
        'name' =>  '54',
        'label' => 'Úhrn nezdanitelných částí základu daně a položek odčitatelných od základu daně (ř. 46 + ř. 47 + ř. 48 + ř. 49 + ř. 50 + ř. 51 + ř. 52 + ř. 52a + ř. 53)',
        'type' =>  'money'
      ],
      [
        'name' =>  '55',
        'label' => 'Základ daně snížený o nezdanitelné části základu daně a položky odčitatelné od základu daně (ř. 45 – ř. 54)',
        'type' =>  'money'
      ],
      [
        'name' =>  '56',
        'label' => 'Základ daně zaokrouhlený na celá sta Kč dolů',
        'type' =>  'money'
      ],
      [
        'name' =>  '57',
        'label' => 'Daň podle § 16 zákona',
        'type' =>  'money'
      ],
      [
        'name' =>  '4.',
        'label' => 'ODDÍL – Daň celkem, ztráta',
        'type' =>  'label'
      ],
      [
        'name' =>  '58',
        'label' => 'Daň podle § 16 zákona (ř. 57) nebo částka z ř. 330 přílohy č. 3 DAP',
        'type' =>  'money'
      ],
      [
        'name' =>  '59',
        'label' => 'Solidární zvýšení daně podle § 16a zákona',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '60',
        'label' => 'Daň celkem zaokrouhlená na celé Kč nahoru (ř. 58 + ř. 59)',
        'type' =>  'money'
      ],
/*      [
        'name' =>  '61',
        'label' => 'Daňová ztráta – zaokrouhlená na celé Kč nahoru bez znaménka minus',
        'type' =>  'money'
      ],*/
      [
        'name' =>  '5.',
        'label' => 'ODDÍL – Uplatnění slev na dani a daňového zvýhodnění',
        'type' =>  'label'
      ],
      [
        'name' =>  '64',
        'label' => 'písm. a) zákona (základní sleva na poplatníka)',
        'type' =>  'money'
      ],
      [
        'name' =>  '70',
        'label' => 'úhrn slev', // TODO: use the full text from the form
        'type' =>  'money'
      ],
      [
        'name' =>  '71',
        'label' => 'Daň po uplatnění slev podle § 35, § 35a, § 35b a § 35ba zákona (ř. 60 – ř. 70)',
        'type' =>  'money'
      ],
      [
        'name' =>  '7.',
        'label' => 'ODDÍL – Placení daně',
        'type' =>  'label'
      ],
      [
        'name' =>  '84',
        'label' => 'Úhrn sražených záloh na daň z příjmů ze závislé činnosti (po slevách na dani)',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '85',
        'label' => 'Na zbývajících zálohách zaplaceno poplatníkem celkem',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '86',
        'label' => 'Zaplacená daň stanovená paušální částkou podle § 7a zákona',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '87',
        'label' => 'Sražená daň podle § 36 odst. 6 zákona (státní dluhopisy)',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '87a',
        'label' => 'Sražená daň podle § 36 odst. 7 zákona',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '87b',
        'label' => 'Sražená daň podle § 36 odst. 8 zákona',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '88',
        'label' => 'Zajištěná daň plátcem podle § 38e zákona',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '89',
        'label' => 'Sražená daň podle § 38f odst. 12 zákona',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '90',
        'label' => 'Zaplacená daňová povinnost (záloha) podle § 38gb odst. 2 zákona',
        'type' =>  'money',
        'user' =>  0.0
      ],
      [
        'name' =>  '91',
        'label' => 'Zbývá doplatit (ř. 74 – ř. 77 – ř. 84 – ř. 85 – ř. 86 – ř. 87 – ř. 87a – ř. 87b – ř. 88 – ř. 89 – ř. 90) : (+) zbývá doplatit, (–) zaplaceno více',
        'type' =>  'money'
      ],
      [
        'name' =>  '',
        'label' => 'PŘÍLOHA č. 1',
        'type' =>  'label'
      ],
      [
        'name' =>  '101',
        'label' => 'Příjmy podle § 7 zákona',
        'type' =>  'money'
      ],
      [
        'name' =>  '102',
        'label' => 'Výdaje související s příjmy podle § 7 zákona',
        'type' =>  'money'
      ],
      [
        'name' =>  '104',
        'label' => 'Rozdíl mezi příjmy a výdaji (ř. 101 – ř. 102) nebo výsledek hospodaření (zisk, ztráta)',
        'type' =>  'money'
      ],
      [
        'name' =>  '113',
        'label' => 'Dílčí základ daně (ztráta) z příjmů podle § 7 zákona (ř. 104 + ř. 105 – ř. 106 – ř. 107 + ř. 108 + ř. 109 – ř. 110 – ř. 111 + ř. 112)',
        'type' =>  'money'
      ],
      [
        'name' =>  '114',
        'label' => 'Dílčí základ daně z příjmů podle § 7 zákona po vynětí (ř. 113 – úhrn vyňatých příjmů ze zdrojů v zahraničí podle § 7 zákona)',
        'type' =>  'money'
      ],
    ];
  }

  public function calculate(): void
  {
    // call parent implementation
    parent::calculate();

    // priloha c. 1
    $sales = $this->sumInvoices();
    $this->storeResultFloat('101', $sales);

    $top = 2000000.0;
    $salesTop = min($sales, $top);
    $spent = $this->roundUp($salesTop * 0.6);
    $this->storeResultFloat('102', $spent);

    $income = $sales - $spent;
    $this->storeResultFloat('104', $income);

    $taxBase = $income;
    // TODO: lower tax base with 105 - 112 rows

    $this->storeResultFloat('113', $taxBase);
    $this->storeResultFloat('114', $taxBase);

    // priznani
    $this->storeResultFloat('37', $taxBase);

    $taxBase += $this->getResultFloat('39');

    $this->storeResultFloat('41', $taxBase);
    $this->storeResultFloat('42', $taxBase);
    $this->storeResultFloat('45', $taxBase);

    $this->storeResultFloat('46', 0.0); // hodnota daru

    // uroky
    $row47 = $this->getResultFloat('47');

    // penzijni
    $row48 = $this->getResultFloat('48');

    $summary = $row47 + $row48;
    $this->storeResultFloat('54', $summary);

    $taxBase -= $summary;
    $this->storeResultFloat('55', $taxBase);

    $taxBase = floatval(intval($taxBase / 100) * 100);
    $this->storeResultFloat('56', $taxBase);

    $tax = $taxBase * 0.15;
    $this->storeResultFloat('57', $tax);

    $this->storeResultFloat('58', $tax);

    $taxInc = $this->getResultFloat('59');

    $tax += $taxInc;
    $this->storeResultFloat('60', $tax);

    $discount = 24840.0;
    $this->storeResultFloat('64', $discount);

    $this->storeResultFloat('70', $discount);

    $tax -= $discount;
    $this->storeResultFloat('71', $tax);

    $row84 = $this->getResultFloat('84');
    $row85 = $this->getResultFloat('85');
    $row86 = $this->getResultFloat('86');
    $row87 = $this->getResultFloat('87');
    $row87a = $this->getResultFloat('87a');
    $row87b = $this->getResultFloat('87b');
    $row88 = $this->getResultFloat('88');
    $row89 = $this->getResultFloat('89');
    $row90 = $this->getResultFloat('90');
    $topay = $tax - $row84 - $row85 - $row86 - $row87 - $row87a - $row87b - $row88 - $row89 - $row90;
    $this->storeResultFloat('91', $topay);
  }

  private function sumInvoices()
  {
    $select = sprintf("SELECT SUM(ii.Price * ii.Quantity) AS Amount " .
                      "FROM InvoiceItem ii LEFT OUTER JOIN Invoice i ON ii.InvoiceUuid=i.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling sb ON i.SubjectAccountUuid=sb.Uuid " .
                      "LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                      "WHERE s.AccountId=%d AND i.Type=%d AND i.Accounted>='%s' AND i.Accounted<'%s'",
                      $this->accountId,
                      2,
                      $this->minDateString,
                      $this->maxDateString);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $amount = $this->roundUp($row['Amount']);

    return $amount;
  }

  public function getIncome(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('101');
  }

  public function getSpent(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('102');
  }

  public function getTaxBase(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('37');
  }

  public function getTax(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('57');
  }

  public function getTaxToPay(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('91');
  }

  public function getNextDeposit(): float
  {
    return $this->roundUp100($this->getTax() * 0.4);
  }
}
?>