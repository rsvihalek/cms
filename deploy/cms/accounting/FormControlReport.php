<?php
/*
 *  Control report form implementation
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/Form.php');

class FormControlReport extends Form
{
  public function __construct($accountId)
  {
    $this->title = "Kontrolní hlášení";
    parent::__construct(2, $accountId);

    $this->rows = [
      [
        'name' =>  'A.4',
        'label' => 'Uskutečněná zdanitelná plnění a přijaté úplaty s povinností přiznat daň dle § 108 odst. 1 s hodnotou nad 10.000,- Kč včetně daně a všechny provedené opravy v souvislosti s nedobytnými pohledávkami bez ohledu na limit',
        'type' =>  'invoices'
      ],

      [
        'name' =>  'A.5',
        'label' => 'Ostatní uskutečněná zdanitelná plnění a přijaté úplaty s povinností přiznat daň dle § 108 odst. 1 s hodnotou do 10.000,- Kč včetně daně, nebo plnění, u nichž nevznikla povinnost vystavit daňový doklad',
        'type' =>  'label'
      ],
      [
        'name' =>  'A.5.1',
        'label' => 'Základ daně 1',
        'type' =>  'money'
      ],
      [
        'name' =>  'A.5.2',
        'label' => 'Daň 1',
        'type' =>  'money'
      ],
      [
        'name' =>  'A.5.3',
        'label' => 'Základ daně 2',
        'type' =>  'money'
      ],
      [
        'name' =>  'A.5.4',
        'label' => 'Daň 2',
        'type' =>  'money'
      ],
      [
        'name' =>  'A.5.5',
        'label' => 'Základ daně 3',
        'type' =>  'money'
      ],
      [
        'name' =>  'A.5.6',
        'label' => 'Daň 3',
        'type' =>  'money'
      ],

      [
        'name' =>  'B.2',
        'label' => 'Přijatá zdanitelná plnění s místem plnění v tuzemsku',
        'type' =>  'invoices'
      ],

      [
        'name' =>  'B.3',
        'label' => 'Přijatá zdanitelná plnění a poskytnuté úplaty, u kterých příjemce uplatňuje nárok na odpočet daně dle § 73 odst. 1 písm.a) s hodnotou do 10.000,- Kč včetně daně',
        'type' =>  'label'
      ],
      [
        'name' =>  'B.3.1',
        'label' => 'Základ daně 1',
        'type' =>  'money'
      ],
      [
        'name' =>  'B.3.2',
        'label' => 'Daň 1',
        'type' =>  'money'
      ],
      [
        'name' =>  'B.3.3',
        'label' => 'Základ daně 2',
        'type' =>  'money'
      ],
      [
        'name' =>  'B.3.4',
        'label' => 'Daň 2',
        'type' =>  'money'
      ],
      [
        'name' =>  'B.3.5',
        'label' => 'Základ daně 3',
        'type' =>  'money'
      ],
      [
        'name' =>  'B.3.6',
        'label' => 'Daň 3',
        'type' =>  'money'
      ],

      [
        'name' =>  'C',
        'label' => 'Kontrolní řádky na Daňové přiznání k DPH (DaP)',
        'type' =>  'label'
      ],
      [
        'name' =>  'C.1',
        'label' => 'A.4. + A.5. celkem základy daně u základní sazby DPH',
        'type' =>  'money'
      ],
      [
        'name' =>  'C.2',
        'label' => 'A.4. + A.5. celkem základy daně u první snížené a druhé snížené sazby DPH',
        'type' =>  'money'
      ],
      [
        'name' =>  'C.40',
        'label' => 'B.2. + B.3. celkem základy daně u základní sazby DPH',
        'type' =>  'money'
      ],
      [
        'name' =>  'C.41',
        'label' => 'B.2. + B.3. celkem základy daně u první snížené a druhé snížené sazby DPH',
        'type' =>  'money'
      ],
    ];
  }

  public function calculate(): void
  {
    // A.4 get list of issued invoices with amount > 10.000CZK including VAT
    $issuedInvoicesListId = $this->invoiceList(2, 'A.4');

    // A.5 calculate the rest of invoices
    $this->sumRestOfInvoices(2, 'A.5.', $issuedInvoicesListId);

    // B.2 get list of received invoices with amount > 10.000CZK including VAT
    $receivedInvoicesListId = $this->invoiceList(3, 'B.2');

    // A.5 calculate the rest of invoices
    $this->sumRestOfInvoices(3, 'B.3.', $receivedInvoicesListId);

    $totalNormal = $this->results['A.5.1'];
    $totalLowered = $this->results['A.5.3'] + $this->results['A.5.5'];
    foreach($this->results['A.4'] as $invoice)
    {
      $totalNormal += $invoice['rawprice1'];
      $totalLowered += $invoice['rawprice2'] + $invoice['rawprice3'];
    }
    $this->storeResultFloat("C.1", $totalNormal);
    $this->storeResultFloat("C.2", $totalLowered);

    $totalNormal = $this->results['B.3.1'];
    $totalLowered = $this->results['B.3.3'] + $this->results['B.3.5'];
    foreach($this->results['B.2'] as $invoice)
    {
      $totalNormal += $invoice['rawprice1'];
      $totalLowered += $invoice['rawprice2'] + $invoice['rawprice3'];
    }
    $this->storeResultFloat("C.40", $totalNormal);
    $this->storeResultFloat("C.41", $totalLowered);
  }

  public function invoiceList($type, $name)
  {
    // obtain id of the invoices list
    $select = sprintf("SELECT Id FROM FormList " .
                      "WHERE FormUuid=0x%s AND Name='%s'",
                      $this->uuid,
                      $name);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      $insert = sprintf("INSERT INTO FormList (FormUuid, Name, Label)" .
                        "VALUES(0x%s, '%s', '%s')",
                        $this->uuid,
                        $name,
                        sqlEscapeString($this->getRowLabel($name)));
      sqlExecute($insert);

      $listId = sqlInsertId();
    }
    else
    {
      $listId = $row['Id'];

      if ($this->dirty)
      {
        $delete = sprintf("DELETE FROM FormListInvoice WHERE ListId=%",
                          $listId);
        sqlExecute($delete);
      }
    }

    // create list of invoices
    // TODO: handle invoices with different currency then CZK
    $select = sprintf("SELECT HEX(i.Uuid) AS Uuid, SUM(ii.Price * ii.Quantity * (1 + ii.Vat)) AS PriceVat " .
                      "FROM InvoiceItem ii LEFT OUTER JOIN Invoice i ON ii.InvoiceUuid=i.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling sb ON i.SubjectAccountUuid=sb.Uuid " .
                      "LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                      "WHERE s.AccountId=%d AND i.Type=%d AND i.Accounted>='%s' AND i.Accounted<'%s' " .
                      "GROUP BY ii.InvoiceUuid",
                      $this->accountId,
                      $type,
                      $this->minDateString,
                      $this->maxDateString);
    $result = sqlSelect($select);
   
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $uuid =     $row['Uuid'];
      $pricevat = $row['PriceVat'];

      if (($pricevat >= 10000.00) || ($pricevat < 0.00))
      {
        $insert = sprintf("INSERT INTO FormListInvoice(ListId, InvoiceUuid) " .
                          "VALUES(%d, 0x%s)",
                          $listId,
                          $uuid);
        sqlExecute($insert);
      }

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $this->loadInvoiceList($listId, $name);

    return $listId;
  }

  public function sumRestOfInvoices($type, $namePrefix, $listId)
  {
    $amount21 =    0.0;
    $amount21vat = 0.0;
    $amount15 =    0.0;
    $amount15vat = 0.0;
    $amount10 =    0.0;
    $amount10vat = 0.0;

    $select = sprintf("SELECT ii.Vat, SUM(ii.Price * ii.Quantity) AS Amount " .
                      "FROM InvoiceItem ii LEFT OUTER JOIN Invoice i ON ii.InvoiceUuid=i.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling sb ON i.SubjectAccountUuid=sb.Uuid " .
                      "LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                      "WHERE s.AccountId=%d AND i.Type=%d AND i.Accounted>='%s' AND i.Accounted<'%s' AND ii.Vat>0.0 AND " .
                      "NOT i.Uuid IN (SELECT InvoiceUuid FROM FormListInvoice WHERE ListId=%d) " .
                      "GROUP BY ii.Vat",
                      $this->accountId,
                      $type,
                      $this->minDateString,
                      $this->maxDateString,
                      $listId);
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $vat =       floatval($row['Vat']);
      $amount =    floatval($row['Amount']);
      $amountVat = round($amount * $vat, 3);

      switch ($vat) {

      case 0.21:
        $amount21 =    $amount;
        $amount21vat = $amountVat;
        break;

      case 0.15:
        $amount15 =    $amount;
        $amount15vat = $amountVat;
        break;

      case 0.10:
        $amount10 =    $amount;
        $amount10vat = $amountVat;
        break;

      default:
        logWarning("Unknown VAT amount: $vat");
        break;

      }

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $this->storeResultFloat($namePrefix . "1", $amount21);
    $this->storeResultFloat($namePrefix . "2", $amount21vat);
    $this->storeResultFloat($namePrefix . "3", $amount15);
    $this->storeResultFloat($namePrefix . "4", $amount15vat);
    $this->storeResultFloat($namePrefix . "5", $amount10);
    $this->storeResultFloat($namePrefix . "6", $amount10vat);
  }

  protected function loadResults(): void
  {
    // call parent implementation
    parent::loadResults();

    // load invoices lists
    $select = sprintf("SELECT Id, Name " .
                      "FROM FormList WHERE FormUuid=0x%s",
                      $this->uuid);
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $listId = $row['Id'];
      $name =   $row['Name'];

      $this->loadInvoiceList($listId, $name);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
  }

  protected function loadInvoiceList($listId, $name): void
  {
    $select = sprintf("SELECT HEX(i.Uuid) AS Uuid, sb.VatId, i.Id, i.Accounted, i.VatDate, vat21.Price21, " .
                      "vat15.Price15, vat10.Price10 " .
                      "FROM FormListInvoice fli LEFT OUTER JOIN Invoice i ON fli.InvoiceUuid=i.Uuid " .
                      "LEFT OUTER JOIN (SELECT InvoiceUuid AS Uuid, SUM(Price * Quantity) AS Price21 FROM InvoiceItem WHERE Vat=0.21 GROUP BY InvoiceUuid) vat21 ON i.Uuid=vat21.Uuid " .
                      "LEFT OUTER JOIN (SELECT InvoiceUuid AS Uuid, SUM(Price * Quantity) AS Price15 FROM InvoiceItem WHERE Vat=0.15 GROUP BY InvoiceUuid) vat15 ON i.Uuid=vat15.Uuid " .
                      "LEFT OUTER JOIN (SELECT InvoiceUuid AS Uuid, SUM(Price * Quantity) AS Price10 FROM InvoiceItem WHERE Vat=0.10 GROUP BY InvoiceUuid) vat10 ON i.Uuid=vat10.Uuid " .
                      "LEFT OUTER JOIN SubjectBilling sb ON i.CounterpartyUuid=sb.Uuid " .
                      //"LEFT OUTER JOIN Subject s ON sb.SubjectUuid=s.Uuid " .
                      "WHERE fli.ListId=%d ORDER BY i.Accounted ASC, sb.VatId DESC, vat21.Price21 DESC",
                      $listId);
    $result = sqlSelect($select);

    $invoices = [];
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $uuid =       $row['Uuid'];
      $vatid =      $row['VatId'];
      $id =         $row['Id'];
      $accounted =  $row['Accounted'];
      $vatdate =    $row['VatDate'];
      $rawprice21 = floatval($row['Price21']);
      $rawprice15 = floatval($row['Price15']);
      $rawprice10 = floatval($row['Price10']);

      $rawvat21 = round($rawprice21 * 0.21, 3);
      $rawvat15 = round($rawprice15 * 0.15, 3);
      $rawvat10 = round($rawprice15 * 0.10, 3);

      $invoice = [
        'uuid' =>      $uuid,
        'vatid' =>     $vatid,
        'id' =>        $id,
        'accounted' => frontendDate($accounted, $this->langId),
        'vatdate' =>   frontendDate($vatdate, $this->langId),
        'rawprice1' => $rawprice21,
        'price1' =>    frontendMoney($rawprice21, $this->langId),
        'rawvat1' =>   $rawvat21,
        'vat1' =>      frontendMoney($rawvat21, $this->langId),
        'rawprice2' => $rawprice15,
        'price2' =>    frontendMoney($rawprice15, $this->langId),
        'rawvat2' =>   $rawvat15,
        'vat2' =>      frontendMoney($rawvat15, $this->langId),
        'rawprice3' => $rawprice10,
        'price3' =>    frontendMoney($rawprice10, $this->langId),
        'rawvat3' =>   $rawvat10,
        'vat3' =>      frontendMoney($rawvat10, $this->langId),
      ];
      array_push($invoices, $invoice);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
    $this->results[$name] = $invoices;
  }
}

function formControlReport($accountId, $year, $quarter)
{
  $form = new FormControlReport($accountId);
  $form->initializeQuarter($year, $quarter);
  return $form;
}
?>