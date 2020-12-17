<?php
/*
 *  Invoice encapsulation
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/db.php');
include_once(__DIR__ . '/File.php');
include_once(__DIR__ . '/InvoicePdf.php');

class invoice
{
  public $id = '';
  public $variablesymbol = '';
  public $issuer = [];
  public $receiver = [];
  public $langid = 1;
  public $pricetotal = 0.0;
  public $pricetotalvat = 0.0;

  public $uuid = '';
  public $type = 0;
  public $issuedate = '';
  public $vatdate = '';
  public $duedate = '';
  public $payed = false;

  public $items = [];
  public $vatsummary = [];

  public function __construct ($invoiceUuid)
  {
    //parent::__construct();

    $this->uuid = $invoiceUuid;

    $select = sprintf("SELECT Id, Type, LanguageId, IssueDate, VatDate, DueDate, Payed, VariableSymbol, " .
                      "HEX(SubjectAccountUuid) AS SubjectAccountUuid, HEX(CounterpartyUuid) AS CounterpartyUuid " .
                      "FROM Invoice " .
                      "WHERE Uuid=0x%s",
                      $this->uuid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      $this->initObsolete();
    }
    else
    {
      // obtain invoice details
      $this->id =             $row['Id'];
      $this->variablesymbol = $row['VariableSymbol'];
      $this->type =           $row['Type'];
      $this->langid =         $row['LanguageId'];
      $this->issuedate =      $row['IssueDate'];
      $this->vatdate =        $row['VatDate'];
      $this->duedate =        $row['DueDate'];
      $this->payed =          $row['Payed'];

      $subjectAccount = $this->subjectBilling($row['SubjectAccountUuid']);
      $subjectAccount['Name'] = $subjectAccount['FirstName'] . " " . $subjectAccount['LastName'] . ", " . $subjectAccount['Company'];
      $subjectAccount['Company'] = '';

      $counterParty =   $this->subjectBilling($row['CounterpartyUuid']);

      if (($this->type == 1) || ($this->type == 2))
      {
        $this->issuer =   $subjectAccount;
        $this->receiver = $counterParty;
      }
      else
      {
        $this->issuer =   $counterParty;
        $this->receiver = $subjectAccount;
      }

      $select = sprintf("SELECT Label, Quantity, Price, Vat FROM InvoiceItem " .
                        "WHERE InvoiceUuid=0x%s " .
                        "ORDER BY Id ASC",
                        $this->uuid);
      $result = sqlSelect($select);

      //$pricetotalvat = 0;
      $index = 0;
      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        array_push($this->items, $row);
        //$this->items[$index++] = $row;

        // obtain invoice item information
        //$label =    $row['Label'];
        $quantity = $row['Quantity'];
        $price =    $row['Price'];
        $vat =      $row['Vat'];

        $rowprice = $quantity * $price;
        $rowvat = $rowprice * $vat;
        $rowpricevat = $rowprice + $rowvat;

        $this->pricetotal += $rowprice;
        $this->pricetotalvat += $rowpricevat;

        if (!array_key_exists($vat, $this->vatsummary))
        {
          $this->vatsummary[$vat] = 0;
        }
        $this->vatsummary[$vat] += $rowprice;

        $row = sqlFetchRow($result);
      }
      sqlFreeResult($result);
    }
  }

  private function subjectBilling($uuid)
  {
    $select = sprintf("SELECT Email, Phone, FirstName, LastName, Company, Street, City, Zip, State, Country, TaxId, " .
                      "VatId " .
                      "FROM SubjectBilling " .
                      "WHERE Uuid=0x%s",
                      $uuid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $row['Name'] = $row['FirstName'] . " " . $row['LastName'];

    return $row;
  }

  private function initObsolete()
  {
    $select = "SELECT Id, Type, LanguageId, IssueDate, VatDate, ExpireDate, Payed, Email, Phone, FirstName, LastName, Company, " .
              "Street, City, Zip, State, Country, RegistrationId, VatId, VariableSymbol " .
              "FROM Invoice WHERE Guid=UNHEX('" . $this->uuid . "')";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    if (!empty($row))
    {
      // obtain invoice details
      $this->id =             $row['Id'];
      $this->variablesymbol = $row['VariableSymbol'];
      $this->type =           $row['Type'];
      $this->langid =         $row['LanguageId'];
      $this->issuedate =      $row['IssueDate'];
      $this->vatdate =        $row['VatDate'];
      $this->duedate =        $row['ExpireDate'];
      $this->payed =          $row['Payed'];

      $this->receiver = [
        'FirstName' => $row['FirstName'],
        'LastName' =>  $row['LastName'],
        'Name' =>      $row['FirstName'] . " " . $row['LastName'],
        'Company' =>   $row['Company'],
        'Street' =>    $row['Street'],
        'Zip' =>       $row['Zip'],
        'City' =>      $row['City'],
        'State' =>     $row['State'],
        'Country' =>   $row['Country'],
        'TaxId' =>     $row['RegistrationId'],
        'VatId' =>     $row['VatId'],
        'Email' =>     $row['Email'],
        'Phone' =>     $row['Phone']
      ];
    }
    sqlFreeResult($result);

    $select = "SELECT Label, Quantity, Price, Vat FROM InvoiceItem " .
              "WHERE InvoiceGuid=UNHEX('" . $this->uuid . "') " .
              "ORDER BY Id ASC";
    $result = sqlSelect($select);

    //$pricetotalvat = 0;
    $index = 0;
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $this->items[$index++] = $row;

      // obtain invoice item information
      //$label =    $row['Label'];
      $quantity = $row['Quantity'];
      $price =    $row['Price'];
      $vat =      $row['Vat'];

      $rowprice = $quantity * $price;
      $rowvat = $rowprice * $vat;
      $rowpricevat = $rowprice + $rowvat;

      $this->pricetotal += $rowprice;
      $this->pricetotalvat += $rowpricevat;

      if (!array_key_exists($vat, $this->vatsummary))
      {
        $this->vatsummary[$vat] = 0;
      }
      $this->vatsummary[$vat] += $rowprice;

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    // fill issuer
    $this->issuer = [
      'FirstName' => FIRST_NAME,
      'LastName' =>  LAST_NAME,
      'Name' =>      FIRST_NAME . " " . LAST_NAME . ", " . COMPANY,
      'Company' =>   '',
      'Street' =>    STREET,
      'Zip' =>       ZIP,
      'City' =>      CITY,
      'State' =>     STATE,
      'Country' =>   COUNTRY,
      'TaxId' =>     REGISTRATION_ID,
      'VatId' =>     VAT_ID,
      'Email' =>     E_MAIL,
      'Phone' =>     PHONE
    ];
  }

  public function generatePdf(): string
  {
    $pdf = new InvoicePdf($this);
    return $pdf->generate();
  }

  public function updatePdf(): string
  {
    global $environment;

    // delete previous invoice files
    $delete = sprintf("DELETE FROM InvoiceFile " .
                      "WHERE InvoiceUuid=0x%s AND Generated",
                      $this->uuid);
    sqlExecute($delete);

    // TODO: make the strings localizable
    if ($this->type == 1)
    {
      $name = "proforma";
    }
    else
    {
      $name = "faktura";
    }
    $name .= "-$this->id.pdf"; 

    // generate new PDF for invoice
    $pdf = $this->generatePdf();
    $file = new FileContent($name, $pdf, 1);
    $invoiceFileUuid = $environment->generateUuid();
    $insert = sprintf("INSERT INTO InvoiceFile(Uuid, InvoiceUuid, FileNamedId, `Order`, Generated) " .
                      "VALUES(0x%s, 0x%s, %d, %d, %d)",
                      $invoiceFileUuid,
                      $this->uuid,
                      $file->getFileNamedId(),
                      1,
                      1);
    sqlExecute($insert);

    return $pdf;
  }

  public function getFilesContent()
  {
    global $environment;

    $files = [];

    $select = sprintf("SELECT fn.Name, f.Size, HEX(f.HashSha1) AS HashSha1 " .
                      "FROM InvoiceFile invf LEFT OUTER JOIN FileNamed fn ON invf.FileNamedId=fn.Id " .
                      "LEFT OUTER JOIN File f ON fn.FileId=f.Id " .
                      "WHERE invf.InvoiceUuid=0x%s " .
                      "ORDER BY invf.`Order`",
                      $this->uuid);
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $name = $row['Name'];
      $size = $row['Size'];
      $sha1 = $row['HashSha1'];

      $fileName = $environment->getPathBlobs() . strtolower($sha1);
      logDebug("$fileName, size $size");
      $file = fopen($fileName, "rb");
      $content = fread($file, $size);
      fclose($file);

      $files[$name] = $content;

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    return $files;
  }
}
?>
