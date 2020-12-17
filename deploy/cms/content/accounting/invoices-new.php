<?php
/*
 *  New invoice page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../accounting/FormFactory.php');
include_once(__DIR__ . '/../../File.php');

class PageAccountingReceivedInsert extends PageAccounting
{
  private $invoice = [
    'type' =>         '',
    'id' =>           '',
    'varsym' =>       '',
    'subject' =>      '',
    'counterparty' => '',
    'accounted' =>    '',
    'issuedate' =>    '',
    'vatdate' =>      '',
    'duedate' =>      '',
    'currency' =>     1
  ];

  public function __construct ()
  {
    parent::__construct();

    $this->texts['AdminReceived'] = '';

    $this->links['Accounting'] = '';
    $this->links['AccountingInvoicesNew'] = '';
  }

  protected function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'insert')
    {
      $type =         $environment->getParam('type');
      $id =           $environment->getParam('id');
      $varsym =       $environment->getParam('varsym');
      $subject =      $environment->getParam('subject');
      $counterparty = $environment->getParam('counterparty');
      $accounted =    $environment->getParam('accounted');
      $issuedate =    $environment->getParam('issuedate');
      $vatdate =      $environment->getParam('vatdate');
      $duedate =      $environment->getParam('duedate');
      $currency =     $environment->getParam('currency');

      $this->invoice = [
        'type' =>         $type,
        'id' =>           $id,
        'varsym' =>       $varsym,
        'subject' =>      $subject,
        'counterparty' => $counterparty,
        'accounted' =>    $accounted,
        'issuedate' =>    $issuedate,
        'vatdate' =>      $vatdate,
        'duedate' =>      $duedate,
        'currency' =>     $currency
      ];

/*      if (empty($id))
      {
        logError('Empty id');
        // TODO: handle invalid id
        return true;
      }*/

      if (empty($accounted))
      {
        logError('Empty accounted date');
        // TODO: handle invalid id
        return true;
      }

      // obtain invoice items
      $items = [];
      for ($i = 1; $i <= 6; ++$i)
      {
        $item = [
          'label' =>    $environment->getParam('label' . $i),
          'quantity' => $environment->getParam('quantity' . $i),
          'price' =>    str_replace(' ', '', $environment->getParam('price' . $i)),
          'vat' =>      $environment->getParam('vat' . $i),
          'pricevat' => str_replace(' ', '', $environment->getParam('pricevat' . $i))
        ];

        if (!empty($item['label']))
        {
          if (empty($item['quantity']))
          {
            $item['quantity'] = 1;
          }
  
          if (empty($item['vat']))
          {
            $item['vat'] = 0.21;
          }
  
          if (empty($item['price']))
          {
            $item['price'] = $item['pricevat'] / (1 + $item['vat']);
          }
  
/*        if (empty($pricevat))
          {
            $pricevat = $price * (1 + $vat);
          }*/
  
          array_push($items, $item);
        }
      }

      sqlBeginTransaction();

      // invalidate affacted forms
      formInvalidate($accounted);

      // create invoice record
      $invoiceUuid = $environment->generateUuid();
      $insert = sprintf("INSERT INTO Invoice (Uuid, Type, Id, VariableSymbol, SubjectAccountUuid, CounterpartyUuid, " .
                        "Accounted, IssueDate, VatDate, DueDate, CurrencyId) " .
                        "VALUES (0x%s, %d, %s, %s, %s, %s, '%s', %s, %s, %s, %d)",
                        $invoiceUuid,
                        $type,
                        sqlNullString($id),
                        sqlNullString($varsym),
                        sqlNullUuid($subject),
                        sqlNullUuid($counterparty),
                        $accounted,
                        sqlNullString($issuedate),
                        sqlNullString($vatdate),
                        sqlNullString($duedate),
                        $currency);
      sqlExecute($insert);

      $order = 0;
      foreach ($items as $item)
      {
        //$itemUuid = $environment->generateUuid();
        $insert = sprintf("INSERT INTO InvoiceItem (InvoiceUuid, Label, Quantity, Price, Vat, `Order`) " .
                          "VALUES (%s, %s, %f, %f, %f, %d)",
                          //sqlNullUuid($itemUuid),
                          sqlNullUuid($invoiceUuid),
                          sqlNullString($item['label']),
                          $item['quantity'],
                          $item['price'],
                          $item['vat'],
                          ++$order);
        sqlExecute($insert);
      }

      // process uploaded files
      $fileCount = 0;
      $files = $environment->getFiles();
      foreach($files as $item => $file)
      {
        if ($file['error'] == UPLOAD_ERR_OK)
        {
          $name =        $file['name'];
          $tmpFilePath = $file['tmp_name'];

          // obtain type of uploaded file
          // TODO: implement this
          $type = FILE_TYPE_PDF;

          $file = new FileUploaded($name, $tmpFilePath, $type);

          $uuid = $environment->generateUuid();
          $insert = sprintf("INSERT INTO InvoiceFile(Uuid, FileNamedId, InvoiceUuid, `Order`) " .
                            "VALUES(0x%s, %d, 0x%s, %d)",
                            $uuid,
                            $file->getFileNamedId(),
                            $invoiceUuid,
                            ++$fileCount);
          sqlExecute($insert);
        }
      }

      sqlCommitTransaction();

      // generate redirect
      throw new RedirectException($this->links['Accounting']);
    }

    return parent::handleAdminAction($action);
  }
  
  protected function title(): string
  {
    return $this->texts['AdminReceived'];
  }

  private function getCurrencies()
  {
    $currencies = [];

    $select = "SELECT Id, ISO FROM Currency ORDER BY ISO ASC";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $id =  $row['Id'];
      $iso = $row['ISO'];

      $currency = [
        'id' =>  $id,
        'iso' => $iso
      ];
      array_push($currencies, $currency);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    return $currencies;
  }

  private function getFileTypes()
  {
    $filetypes = [];

    $select = "SELECT Id, Name FROM FileType ORDER BY Name ASC";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $id =   $row['Id'];
      $name = $row['Name'];

      $filetype = [
        'id' =>   $id,
        'name' => $name
      ];
      array_push($filetypes, $filetype);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    return $filetypes;
  }

  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $args = [
      'counterparties' => $this->subjectsList(1, 2),
      'subjects' =>       $this->subjectsList(0),
      'invoice' =>        $this->invoice,
      'currencies' =>     $this->getCurrencies(),
      'filetypes' =>      $this->getFileTypes()
    ];
    $output .= "\n" . $this->renderTemplate('accounting/invoices-new.html.twig', $args);
    return $output;
  }
}
$page =  new PageAccountingReceivedInsert();
?>