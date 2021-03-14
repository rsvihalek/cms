<?php
/*
 *  Summary report form
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/Form.php');

class FormSummaryReport extends Form
{
  public function __construct($accountId)
  {
    $this->title = "Souhrnné hlášení";
    parent::__construct(1, $accountId);

    $this->rows = [
      [
        'name' =>  'B',
        'label' => 'ODDÍL',
        'type' =>  'subjects'
      ],
      [
        'name' =>  'Btotal',
        'label' => 'Kontrolní součet řádků',
        'type' =>  'money'
      ],
    ];
  }

  public function calculate(): void
  {
    // call parent implementation
    parent::calculate();

    $select = sprintf("SELECT cpb.VatId AS CounterpartyVatId, COUNT(*) AS Count, " .
                      "SUM(ii.Price * ii.Quantity * IFNULL((SELECT Rate FROM CurrencyRate WHERE CurrencyId=i.CurrencyId AND Date<=i.VatDate AND BaseCurrencyId=%d ORDER BY Date DESC LIMIT 1), 1.0)) AS Amount " .
                      "FROM InvoiceItem ii LEFT OUTER JOIN Invoice i ON ii.InvoiceUuid=i.Uuid " .
                      //"LEFT OUTER JOIN (SELECT CurrencyId, Rate FROM CurrencyRate WHERE CurrencyId=i.CurrencyId AND Date<=i.VatDate AND BaseCurrencyId=%d ORDER BY Date DESC LIMIT 1) cr ON i.CurrencyId=cr.CurrencyId " .
                      "LEFT OUTER JOIN SubjectBilling sb ON i.SubjectAccountUuid=sb.Uuid " .
                      "LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling cpb ON i.CounterpartyUuid=cpb.Uuid " .
                      "WHERE s.AccountId=%d AND i.Type=2 AND CHAR_LENGTH(cpb.VatId>2) AND STRCMP(SUBSTRING(cpb.VatId,1,2),'CZ') " .
                      "AND i.Accounted>='%s' AND i.Accounted<'%s' " .
                      "GROUP BY cpb.VatId " .
                      "ORDER BY cpb.VatId ASC",
                      1, // CZK - default base currency
                      $this->accountId,
                      $this->minDateString,
                      $this->maxDateString);
    $result = sqlSelect($select);

    $total = 0.0;
    $subjects = [];
    while ($row = sqlFetchRow($result))
    {
      $counterPartyVatId = $row['CounterpartyVatId'];
      $amount =            $this->roundUp(floatval($row['Amount']));
      $count =             $row['Count'];

      $total += $amount;

      $insert = sprintf("INSERT INTO FormSubject(FormUuid, VatId, Count, Amount) " .
                        "VALUES(0x%s, '%s', %d, %f)",
                        $this->uuid,
                        $counterPartyVatId,
                        $count,
                        $amount);
      sqlExecute($insert);

      $subject = [
        'countryid' => substr($counterPartyVatId, 0, 2),
        'vatid' =>     substr($counterPartyVatId, 2),
        'count' =>     $count,
        'rawamount' => $amount,
        'amount' =>    frontendMoney($amount, $this->langId)
      ];
      array_push($subjects, $subject);
    }
    sqlFreeResult($result);
    $this->results[$this->internalRowName('B')] = $subjects;

    $this->storeResultFloat('Btotal', $total);
  }

  protected function loadResults(): void
  {
    // call parent implementation
    parent::loadResults();

    // load subject summaries
    $select = sprintf("SELECT VatId, Count, Amount " .
                      "FROM FormSubject WHERE FormUuid=0x%s",
                      $this->uuid);
    $result = sqlSelect($select);

    $subjects = [];
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $vatId =  $row['VatId'];
      $count =  $row['Count'];
      $amount = floatval($row['Amount']);

      $subject = [
        'countryid' => substr($vatId, 0, 2),
        'vatid' =>     substr($vatId, 2),
        'count' =>     $count,
        'rawamount' => $amount,
        'amount' =>    frontendMoney($amount, $this->langId)
      ];
      array_push($subjects, $subject);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $this->results[$this->internalRowName('B')] = $subjects;
  }

  public function getTotal(): float
  {
    $this->ensureGenerated();
    return $this->getResultFloat('Btotal');
  }
}

function formSummaryReport($accountId, $year, $month)
{
  $form = new FormSummaryReport($accountId);
  $form->initializeMonth($year, $month);
  return $form;
}
?>