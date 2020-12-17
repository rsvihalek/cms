<?php
/*
 *  Income report form
 *
 *  (c) Copyright 2020, ActivityMon Software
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
        'name' =>  '41',
        'label' => 'Úhrn řádků (ř. 37 + ř. 38 + ř. 39 + ř. 40).',
        'type' =>  'money'
      ],
      [
        'name' =>  '41a',
        'label' => 'Úhrn řádků (ř. 37 + ř. 38 + ř. 39 + ř. 40).',
        'type' =>  'money'
      ],
      [
        'name' =>  '42',
        'label' => 'Základ daně (36a + kladná hodnota z ř. 41a)',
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
        'type' =>  'money'
      ],
      [
        'name' =>  '48',
        'label' => 'Odst. 5 zákona (penzijní připojištění, penzijní pojištění a doplňkové penzijní spoření)',
        'type' =>  'money'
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
    $this->storeResultFloat('41', $taxBase);
    $this->storeResultFloat('41a', $taxBase);
    $this->storeResultFloat('42', $taxBase);
    $this->storeResultFloat('45', $taxBase);

    $this->storeResultFloat('46', 0.0); // hodnota daru

    // uroky
    $row47 = 0.0;
    $this->storeResultFloat('47', $row47);

    // penzijni
    $row48 = 24000.0;
    $this->storeResultFloat('48', $row48);

    $summary = $row47 + $row48;
    $this->storeResultFloat('54', $summary);

    $taxBase -= $summary;
    $this->storeResultFloat('55', $taxBase);

    $taxBase = floatval(intval($taxBase / 100) * 100);
    $this->storeResultFloat('56', $taxBase);

    $tax = $taxBase * 0.15;
    $this->storeResultFloat('57', $tax);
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
    return $this->results['101'];
  }

  public function getSpent(): float
  {
    $this->ensureGenerated();
    return $this->results['102'];
  }

  public function getTaxBase(): float
  {
    $this->ensureGenerated();
    return $this->results['37'];
  }

  public function getTax(): float
  {
    $this->ensureGenerated();
    return $this->results['57'];
  }

  public function getNextDeposit(): float
  {
    return $this->roundUp100($this->getTax() * 0.4);
  }
}

function formIncomeReport($accountId, $year)
{
  $form = new FormIncomeReport($accountId);
  $form->initializeYear($year);
  return $form;
}
?>