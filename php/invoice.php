<?php
include_once 'db.php';
include_once 'frontend.php';
include_once 'pdf.php';

class invoice extends pdf
{
  public $id = '';
  public $variablesymbol = '';
  public $issuer = [];
  public $receiver = [];
  public $email = '';
  public $firstname = '';
  public $lastname = '';
  public $langid = 1;
  public $pricetotal = 0.0;
  public $pricetotalvat = 0.0;

  private $guid = '';
  private $type = 0;
  private $issuedate = '';
  private $vatdate = '';
  private $expiredate = '';
  private $payed = false;
  private $phone = '';
  private $company = '';
  private $street = '';
  private $city = '';
  private $zip = '';
  private $addrstate = '';
  private $country = '';
  private $registrationid = '';
  private $vatid = '';
  private $texts = array();
  private $label = '';

  private $items = array();
  private $vatsummary = array();

  public function __construct ($invoiceguid)
  {
    parent::__construct();

    $this->guid = $invoiceguid;

    $select = "SELECT Id, Type, LanguageId, IssueDate, VatDate, ExpireDate, Payed, Email, Phone, FirstName, LastName, Company, " .
              "Street, City, Zip, State, Country, RegistrationId, VatId, VariableSymbol " .
              "FROM Invoice WHERE Guid=UNHEX('" . $this->guid . "')";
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
      $this->expiredate =     $row['ExpireDate'];
      $this->payed =          $row['Payed'];

      $this->receiver = [
        'FirstName' =>      $row['FirstName'],
        'LastName' =>       $row['LastName'],
        'Name' =>           $row['FirstName'] . " " . $row['LastName'],
        'Company' =>        $row['Company'],
        'Street' =>         $row['Street'],
        'Zip' =>            $row['Zip'],
        'City' =>           $row['City'],
        'State' =>          $row['State'],
        'Country' =>        $row['Country'],
        'RegistrationId' => $row['RegistrationId'],
        'VatId' =>          $row['VatId'],
        'Email' =>          $row['Email'],
        'Phone' =>          $row['Phone']
      ];
    }
    sqlFreeResult($result);

    $select = "SELECT Label, Quantity, Price, Vat FROM InvoiceItem " .
              "WHERE InvoiceGuid=UNHEX('" . $this->guid . "') " .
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
      'FirstName' =>      FIRST_NAME,
      'LastName' =>       LAST_NAME,
      'Name' =>           FIRST_NAME . " " . LAST_NAME . ", " . COMPANY,
      'Company' =>        '',
      'Street' =>         STREET,
      'Zip' =>            ZIP,
      'City' =>           CITY,
      'State' =>          STATE,
      'Country' =>        COUNTRY,
      'RegistrationId' => REGISTRATION_ID,
      'VatId' =>          VAT_ID,
      'Email' =>          E_MAIL,
      'Phone' =>          PHONE
    ];

    // load language dependent texts
    $this->texts = array (
      'Invoice'         => '',
      'InvoiceProforma' => '',
//      'Page'            => '',
      'Provider'        => '',
      'Customer'        => '',
      'InvoiceEmail'    => '',
      'InvoicePhone'    => '',
      'PaymentTransfer' => '',
      'BankAccountCZ'   => '',
      'BankAccountSK'   => '',
      'VariableSymbol'  => '',
      'IssueDate'       => '',
      'VatDate'         => '',
      'ExpireDate'      => '',
      'VatPercentage'   => '',
      'VatAmount'       => '',
      'ForeignVat'      => '',
      'AlreadyPayed'    => '',
      'InvoiceFooter'   => ''
    );
    frontendLoadHtml($this->texts, $this->langid);
  }

  private function price($price)
  {
    return pdf_string(frontendMoney($price, $this->langid));
  }

  private function quantity($quantity)
  {
    return frontendQuantity($quantity, $this->langid);
  }

  public function generatePdf()
  {
    global $twig;

    $this->SetCreator('www.ActivityMon.com', true);
    $this->SetAuthor('Roman Švihálek, ActivityMon Software', true);
    $this->SetTitle($this->label, true);

    $this->SetMargins(10, PDF_MARGIN_TOP + 5, 10);
    $this->SetHeaderMargin(PDF_MARGIN_HEADER);
    $this->SetFooterMargin(PDF_MARGIN_FOOTER);
//    $this->AliasNbPages();
    $this->AddPage('P', 'A4', 0);

    $this->SetFont(FONT_NAME, '', 12);
    $this->Cell(100, 10, pdf_string($this->texts['Provider']) , 0, 0, 'L');
    $this->Cell(100, 10, pdf_string($this->texts['Customer']) , 0, 0, 'L');
    $this->Ln();

    // ActivityMon Software contact
    $x = $this->GetX();
    $y = $this->GetY();
    $args = [
      'lang' => 'cz', // TODO: take it from the database
      'contact' => $this->issuer
    ];
    $svihalek = $twig->render('invoice/contact.html.twig', $args);
    $this->MultiCell(90, 5, pdf_string($svihalek), 1, 'L', 0);

    // customer contact
    $this->SetXY($x + 100, $y);
    $args = [
      'lang' => 'cz', // TODO: take it from the database
      'contact' => $this->receiver
    ];
    $customer = $twig->render('invoice/contact.html.twig', $args);
    $this->MultiCell(90, 5, pdf_string($customer), 1, 'L', 0);
//    $this->Ln();

    // payment information
    $x = $this->GetX();
    $y = $this->GetY() + $x;
    $this->SetY($y);
    $payment = $this->texts['PaymentTransfer'] . "\n";
    $payment .= $this->texts['BankAccountCZ'] . ": " . ACCOUNT_CZ . "\n";
//    $payment .= $this->texts['BankAccountSK'] . ": " . ACCOUNT_SK . "\n";
    $payment .= "IBAN: " . IBAN . "\n";
    $payment .= "BIC: " . BIC . "\n";
    $payment .= $this->texts['VariableSymbol'] . ": " . $this->variablesymbol . "\n";
    $this->MultiCell(90, 5, pdf_string($payment), 1, 'L', 0);
    $itemsy = $this->GetY() + $x;

    // invoice dates
    $this->SetXY($x + 100, $y);
    $dates = $this->texts['IssueDate'] . ": " . frontendDate($this->issuedate) . "\n";
    if (!empty($this->vatdate))
    {
        $dates .= $this->texts['VatDate'] . ": " . frontendDate($this->vatdate);
    }
    $dates .= "\n";
    $dates .= $this->texts['ExpireDate'] . ": " . frontendDate($this->expiredate) . "\n";
    $this->MultiCell(90, 5, pdf_string($dates), 1, 'L', 0);
    $this->SetY($itemsy);
//    $this->Ln();
//    $this->Ln();

    // items table header
    $x = $this->GetX();
    $y = $this->GetY();
    $this->SetFont(FONT_NAME, 'B', 10);

    $width = 18;
    $this->MultiCell($width, 5, pdf_string("\nMnožství"), 1, 'C', 0);
    $x += $width;

    $width = 72;
    $this->SetXY($x, $y);
    $this->MultiCell($width, 5, pdf_string("\nPoložka"), 1, 'C', 0);
    $x += $width;

    $width = 20;
    $this->SetXY($x, $y);
    $this->MultiCell($width, 5, pdf_string("Jednotková\ncena"), 1, 'C', 0);
    $x += $width;

    $width = 12;
    $this->SetXY($x, $y);
    $this->MultiCell($width, 5, pdf_string($this->texts['VatPercentage']), 1, 'C', 0);
    $x += $width;

    $width = 23;
    $this->SetXY($x, $y);
    $this->MultiCell($width, 5, pdf_string("\nCena"), 1, 'C', 0);
    $x += $width;

    $width = 22;
    $this->SetXY($x, $y);
    $this->MultiCell($width, 5, pdf_string($this->texts['VatAmount']), 1, 'C', 0);
    $x += $width;

    $width = 23;
    $this->SetXY($x, $y);
    $this->MultiCell($width, 5, pdf_string("Cena\nvčetně DPH"), 1, 'C', 0);

    // generate invoice items table
    $this->SetFont(FONT_NAME, '', 10);
    foreach($this->items as $index => $row)
    {
      // obtain invoice item information
      $label =    $row['Label'];
      $quantity = $row['Quantity'];
      $price =    $row['Price'];
      $vat =      $row['Vat'];

      $rowprice = $quantity * $price;
      $rowvat = $rowprice * $vat;
      $rowpricevat = $rowprice + $rowvat;

      $this->Cell(18, 10, $this->quantity($quantity), 1, 0, "C");
      $this->Cell(72, 10, pdf_string($label), 1, 0, "L");
      $this->Cell(20, 10, $this->price($price), 1, 0, "R");
      $this->Cell(12, 10, ($vat * 100) . "%", 1, 0, "C");
      $this->Cell(23, 10, $this->price($rowprice), 1, 0, "R");
      $this->Cell(22, 10, $this->price($rowvat), 1, 0, "C");
      $this->Cell(23, 10, $this->price($rowpricevat), 1, 0, "R");
      $this->Ln();
    }

    // total price footer
    $this->SetFont(FONT_NAME, 'B', 10);
    $this->Cell(122, 10, "", 0, 0, "L");
    $this->Cell(45, 10, pdf_string("Celkem k úhradě"), 1, 0, "L");
//    $this->Cell(23, 10, $this->price($pricetotal), 1, 0, "R");
//    $this->Cell(22, 10, $this->price($totalvat), 1, 0, "R");
    $this->Cell(23, 10, $this->price($this->pricetotalvat), 1, 0, "R");
    $this->Ln();
    $this->Ln();

    // no VAT information
    $vatid = $this->receiver['VatId'];
    if (isset($vatid) && (strtoupper(substr($vatid, 0, 2)) != 'CZ'))
    {
      $this->SetFont(FONT_NAME, '', 10);
      $this->MultiCell(190, 5, pdf_string($this->texts['ForeignVat']), 0, 'L', 0);
    }
    else
    {
      $this->SetFont(FONT_NAME, 'B', 10);
      $this->Cell(20, 5, pdf_string("Rozpis DPH"), 0, 0, 'L');
      $this->Ln();

      $this->SetFont(FONT_NAME, '', 10);
      $this->Cell(20, 5, pdf_string("Sazba"), 1, 0, 'C');
      $this->Cell(30, 5, pdf_string("Základ"), 1, 0, 'C');
      $this->Cell(30, 5, pdf_string("DPH"), 1, 0, 'C');
      $this->Ln();
      foreach ($this->vatsummary as $vat => $total)
      {
        $this->Cell(20, 5, ($vat * 100) . "%", 1, 0, 'C');
        $this->Cell(30, 5, $this->price($total), 1, 0, 'C');
        $this->Cell(30, 5, $this->price($total * $vat), 1, 0, 'C');
        $this->Ln();
      }
    }

    $y = $this->GetY();
    $this->Image(__DIR__ . '/img/stamp.jpg', 150, $y, 50);

    if (($this->type == 2) && $this->payed)
    {
      $this->SetFont(FONT_NAME, 'B', 12);
      $this->Cell(190, 10, pdf_string($this->texts['AlreadyPayed']), 0, 0, "L");
    }

    return $this->Output('invoice.pdf', 'S');
  }

  public function updatePdf()
  {
    $pdf = $this->generatePdf();
    $update = "UPDATE Invoice SET Pdf='" . addslashes($pdf) . "' " .
              "WHERE Guid=UNHEX('" . $this->guid . "')";
    sqlExecute($update);

    return $pdf;
  }

  function header()
  {
    $this->Image(__DIR__ . '/img/header.png', null /*$x*/, 15, 190);

    $this->label = '';
    switch ($this->type) {
    case 1: $this->label = $this->texts['InvoiceProforma']; break;
    case 2: $this->label = $this->texts['Invoice'];         break;
    }
    $this->label .= " " . $this->id;

    $this->SetY(15 + 10);
    $this->SetFont(FONT_NAME, 'B', 14);
    $this->Cell(190, 8, pdf_string($this->label) , 0, 0, 'R');
    $this->Ln();
  }

  function footer()
  {
    $this->SetY(-15);
    $this->SetFont(FONT_NAME, '', 8);
    $this->Cell(190, 10, pdf_string($this->texts['InvoiceFooter']), 0, 0, 'C');
//    $this->Cell(0, 10, pdf_string($this->texts['Page'] . ' ' . $this->PageNo() . '/{nb}'), 0, 0, 'C');
  }

}
?>
