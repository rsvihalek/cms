<?php
/*
 *  Annual report form implementation
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/FormIncomeReport.php');
include_once(__DIR__ . '/FormSocialReport.php');
include_once(__DIR__ . '/FormHealthReport.php');

class FormAnnualReport extends Form
{
  public function __construct($accountId)
  {
    $this->title = "Roční přehled";
    parent::__construct(7, $accountId);

    $this->rows = [
      [
        'name' =>  '1.',
        'label' => 'Daně a pojištění',
        'type' =>  'label'
      ],
      [
        'name' =>  '1.1',
        'label' => 'Zdravotní pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.2',
        'label' => 'Sociální pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.3',
        'label' => 'Daň z příjmu',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.4',
        'label' => 'Celkem',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.5',
        'label' => 'Měsíčně',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.6',
        'label' => 'Odvedené DPH',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.7',
        'label' => 'Celkem včetně odvedeného DPH',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.8',
        'label' => 'Měsíčně včetně odvedeného DPH',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.',
        'label' => 'Příjmy',
        'type' =>  'label'
      ],
      [
        'name' =>  '2.1',
        'label' => 'Roční obrat',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.2',
        'label' => 'Roční příjem',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.3',
        'label' => 'Měsíční příjem',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.4',
        'label' => 'Odečtené DPH',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.5',
        'label' => 'Roční příjem včetně odečteného DPH',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.6',
        'label' => 'Měsíční příjem včetně odečteného DPH',
        'type' =>  'money'
      ],
      [
        'name' =>  '3.',
        'label' => 'Zálohy na příští rok',
        'type' =>  'label'
      ],
      [
        'name' =>  '3.1',
        'label' => 'Záloha na zdravotní pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '3.2',
        'label' => 'Záloha na sociální pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '3.3',
        'label' => 'Měsíčně',
        'type' =>  'money'
      ],
      [
        'name' =>  '3.4',
        'label' => 'Záloha na daň z příjmu',
        'type' =>  'money'
      ],
      [
        'name' =>  '4.',
        'label' => 'Co je potřeba doplatit',
        'type' =>  'label'
      ],
      [
        'name' =>  '4.1',
        'label' => 'Zdravotní pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '4.2',
        'label' => 'Sociální pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '4.3',
        'label' => 'Daň z příjmu',
        'type' =>  'money'
      ],
      [
        'name' =>  '4.4',
        'label' => 'Celkem',
        'type' =>  'money'
      ],
    ];
  }

  public function calculate(): void
  {
    // call parent implementation
    parent::calculate();

    $healthReport = formHealthReport($this->accountId, $this->year);
    $healthInsurance = $healthReport->getInsurance();
    $this->storeResultFloat('1.1', $healthInsurance);

    $socialReport = formSocialReport($this->accountId, $this->year);
    $socialInsurance = $socialReport->getInsurance();
    $this->storeResultFloat('1.2', $socialInsurance);

    $incomeReport = formIncomeReport($this->accountId, $this->year);
    $incomeTax = $incomeReport->getTax();
    $this->storeResultFloat('1.3', $incomeTax);

    $totalTaxes = $healthInsurance + $socialInsurance + $incomeTax;
    $this->storeResultFloat('1.4', $totalTaxes);

    $monthlyTaxes = $totalTaxes / 12.0;
    $this->storeResultFloat('1.5', $monthlyTaxes);

    $vatIssued = $this->sumInvoicesVat(2);
    $vatReceived = $this->sumInvoicesVat(3);
    $vatPayed = $vatIssued - $vatReceived;
    $this->storeResultFloat('1.6', $vatPayed);

    $totalTaxesVat = $totalTaxes + $vatPayed;
    $this->storeResultFloat('1.7', $totalTaxesVat);

    $monthlyTaxes = $totalTaxesVat / 12.0;
    $this->storeResultFloat('1.8', $monthlyTaxes);

    $income = $incomeReport->getIncome();
    $this->storeResultFloat('2.1', $income);

    $income -= $totalTaxes;
    $this->storeResultFloat('2.2', $income);

    $incomeMonthly = $income / 12.0;
    $this->storeResultFloat('2.3', $incomeMonthly);

    $this->storeResultFloat('2.4', $vatReceived);

    $income += $vatReceived;
    $this->storeResultFloat('2.5', $income);

    $incomeMonthly = $income / 12.0;
    $this->storeResultFloat('2.6', $incomeMonthly);

    $healthInsurance = $healthReport->getNextDeposit();
    $this->storeResultFloat('3.1', $healthInsurance);

    $socialInsurance = $socialReport->getNextDeposit();
    $this->storeResultFloat('3.2', $socialInsurance);

    $total = $healthInsurance + $socialInsurance;
    $this->storeResultFloat('3.3', $total);

    $incomeTax = $incomeReport->getNextDeposit();
    $this->storeResultFloat('3.4', $incomeTax);

    $healthInsurance = $healthReport->getInsuranceToPay();
    $this->storeResultFloat('4.1', $healthInsurance);

    $socialReport = formSocialReport($this->accountId, $this->year);
    $socialInsurance = $socialReport->getInsuranceToPay();
    $this->storeResultFloat('4.2', $socialInsurance);

    $incomeReport = formIncomeReport($this->accountId, $this->year);
    $incomeTax = $incomeReport->getTaxToPay();
    $this->storeResultFloat('4.3', $incomeTax);

    $totalTaxes = $healthInsurance + $socialInsurance + $incomeTax;
    $this->storeResultFloat('4.4', $totalTaxes);
  }

  private function sumInvoicesVat(int $type)
  {
    $select = sprintf("SELECT SUM(ii.Price * ii.Quantity * ii.Vat) AS Vat " .
                      "FROM InvoiceItem ii LEFT OUTER JOIN Invoice i ON ii.InvoiceUuid=i.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling sb ON i.SubjectAccountUuid=sb.Uuid " .
                      "LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                      "WHERE s.AccountId=%d AND i.Type=%d AND i.Accounted>='%s' AND i.Accounted<'%s'",
                      $this->accountId,
                      $type,
                      $this->minDateString,
                      $this->maxDateString);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $vat = $this->roundUp($row['Vat']);

    return $vat;
  }
}

function formAnnualReport($accountId, $year)
{
  $form = new FormAnnualReport($accountId);
  $form->initializeYear($year);
  return $form;
}
?>