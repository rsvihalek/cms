<?php
/*
 *  Quarterly VAT report form
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/FormSummaryReport.php');

class FormVatReport extends Form
{
  public function __construct($accountId)
  {
    $this->title = "Přiznání k DPH";
    parent::__construct(3, $accountId);

    $this->rows = [
      [
        'name' =>  'I',
        'label' => 'Zdanitelná plnění',
        'type' =>  'label'
      ],
      [
        'name' =>  '1z',
        'label' => 'Dodání zboží nebo poskytnutí služby s místem plnění v tuzemsku, základní: Základ daně',
        'type' =>  'money'
      ],
      [
        'name' =>  '1d',
        'label' => 'Dodání zboží nebo poskytnutí služby s místem plnění v tuzemsku, základní: Daň na výstupu',
        'type' =>  'money'
      ],
      [
        'name' =>  '2z',
        'label' => 'Dodání zboží nebo poskytnutí služby s místem plnění v tuzemsku, snížená: Základ daně',
        'type' =>  'money'
      ],
      [
        'name' =>  '2d',
        'label' => 'Dodání zboží nebo poskytnutí služby s místem plnění v tuzemsku, snížená: Daň na výstupu',
        'type' =>  'money'
      ],

      [
        'name' =>  'II',
        'label' => 'Ostatní plnění a plnění s místem plnění mimo tuzemsko s nárokem na odpočet daně',
        'type' =>  'label'
      ],
      [
        'name' =>  '20',
        'label' => 'Dodání zboží do jiného členského státu (§ 64)',
        'type' =>  'money'
      ],

      [
        'name' =>  'IV',
        'label' => 'Nárok na odpočet daně',
        'type' =>  'label'
      ],
      [
        'name' =>  '40z',
        'label' => 'Z přijatých zdanitelných plnění od plátců, základní: Základ daně',
        'type' =>  'money'
      ],
      [
        'name' =>  '40d',
        'label' => 'Z přijatých zdanitelných plnění od plátců, základní: V plné výši',
        'type' =>  'money'
      ],
      [
        'name' =>  '41z',
        'label' => 'Z přijatých zdanitelných plnění od plátců, snížená: Základ daně',
        'type' =>  'money'
      ],
      [
        'name' =>  '41d',
        'label' => 'Z přijatých zdanitelných plnění od plátců, snížená: V plné výši',
        'type' =>  'money'
      ],
      [
        'name' =>  '46',
        'label' => 'Odpočet daně celkem (40 + 41 + 42 + 43 + 44 + 45)',
        'type' =>  'money'
      ],

      [
        'name' =>  'VI',
        'label' => 'Výpočet daně',
        'type' =>  'label'
      ],
      [
        'name' =>  '62',
        'label' => 'Daň na výstupu (součet 1 až 13 – 61 + daň podle § 108 jinde neuvedená)',
        'type' =>  'money'
      ],
      [
        'name' =>  '63',
        'label' => 'Odpočet daně (46 V plné výši + 52 Odpočet + 53 Změna odpočtu + 60)',
        'type' =>  'money'
      ],
      [
        'name' =>  '64',
        'label' => 'Vlastní daň (62 – 63)',
        'type' =>  'money'
      ],
    ];
  }

  public function calculate(): void
  {
    // call parent implementation
    parent::calculate();

    $receivedVat = $this->sumInvoices(2, 1);

    $spentVat = $this->sumInvoices(3, 40);
    $this->storeResultFloat('46', $spentVat);

    // obtain summary of the reports
    $summary = 0.0;
    $this->forEachMonth(function ($form, $month) use (&$summary) {
      $sumReport = formSummaryReport($form->accountId, $form->year, $month);
      $summary += $sumReport->getTotal();
    });
    $this->storeResultFloat('20', $summary);

    $this->storeResultFloat('62', $receivedVat);
    $this->storeResultFloat('63', $spentVat);

    $vat = $receivedVat - $spentVat;
    $this->storeResultFloat('64', $vat);
  }

  private function sumInvoices($type, $rowNumber)
  {
    $vat = $this->sumInvoicesVat($type, $rowNumber, [0.21]);
    $vat += $this->sumInvoicesVat($type, $rowNumber + 1, [0.15, 0.10]);
    return $vat;
  }

  private function sumInvoicesVat($type, $rowNumber, $vatArray)
  {
    $select = sprintf("SELECT SUM(ii.Price * ii.Quantity) AS Amount, SUM(ii.Price * ii.Quantity * ii.Vat) AS Vat " .
                      "FROM InvoiceItem ii LEFT OUTER JOIN Invoice i ON ii.InvoiceUuid=i.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling sb ON i.SubjectAccountUuid=sb.Uuid " .
                      "LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                      "WHERE s.AccountId=%d AND i.Type=%d AND i.Accounted>='%s' AND i.Accounted<'%s' AND ii.Vat IN (%s)",
                      $this->accountId,
                      $type,
                      $this->minDateString,
                      $this->maxDateString,
                      implode(', ', $vatArray));
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $amount = $this->roundUp($row['Amount']);
    $vat =    $this->roundUp($row['Vat']);

    $this->storeResultFloat($rowNumber . 'z', $amount);
    $this->storeResultFloat($rowNumber . 'd', $vat);

    return $vat;
  }
}

function formVatReport($accountId, $year, $quarter)
{
  $form = new FormVatReport($accountId);
  $form->initializeQuarter($year, $quarter);
  return $form;
}
?>