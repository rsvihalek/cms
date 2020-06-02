<?php
include_once(__DIR__ . '/../pdf.php');

class Form
{
  protected $uuid  =     '';
  protected $type  =     0;
  protected $accountId = 0;
  protected $title =     '';
  protected $dirty =     true;
  protected $langId =    1;

  protected $year =    0;
  protected $quarter = 0;
  protected $month =   0;

  protected $minDate = null;
  protected $maxDate = null;

  protected $minDateString = '';
  protected $maxDateString = '';

  protected $rows =    [];
  protected $results = [];

  public function __construct($type, $accountId)
  {
    $this->type =      $type;
    $this->accountId = $accountId;
  }

  public function initializeUuid($uuid): void
  {
    $this->uuid = $uuid;

    $select = sprintf("SELECT AccountId, Year, Quarter, Month, MinDate, MaxDate, Dirty " .
                      "FROM Form " .
                      "WHERE Uuid=0x%s",
                      $this->uuid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $this->dirty = $row['Dirty'];

    $this->year =    $row['Year'];
    $this->quarter = $row['Quarter'];
    $this->month =   $row['Month'];

    $this->minDate = new DateTime($row['MinDate']);
    $this->maxDate = new DateTime($row['MaxDate']);

    $this->minDateString = $row['MinDate'];
    $this->maxDateString = $row['MaxDate'];

    $this->initializeTitle();
  }

  private function initializeTitle(): void
  {
    if ($this->isMonth())
    {
      $this->title = "$this->year-$this->month $this->title";
    }
    else
    {
      $quarters = [
        1 => 'I',
        2 => 'II',
        3 => 'III',
        4 => 'IV'
      ];
      $quarterName = $quarters[$this->quarter];
      $this->title = "$this->year-$quarterName " . $this->title;
    }
  }

  public function initializeMonth($year, $month): void
  {
    $this->year =    $year;
    $this->quarter = 0;
    $this->month =   $month;

    // calculate portion year date range
    $this->minDate = new DateTime("$year-$month-01");
    $this->maxDate = clone $this->minDate;
    $this->maxDate->add(DateInterval::createFromDateString('1 month'));

    $this->initialize();
  }

  public function initializeQuarter($year, $quarter): void
  {
    $this->year =    $year;
    $this->quarter = $quarter;
    $this->month =   0;

    // calculate portion year date range
    $month = (($this->quarter - 1) * 3) + 1;
    $this->minDate = new DateTime("$year-$month-01");
    $this->maxDate = clone $this->minDate;
    $this->maxDate->add(DateInterval::createFromDateString('3 month'));

    $this->initialize();
  }

  private function initialize(): void
  {
    global $environment;

    $this->minDateString = $this->minDate->format('Y-m-d');
    $this->maxDateString = $this->maxDate->format('Y-m-d');

    $select = sprintf("SELECT HEX(Uuid) AS Uuid, Dirty " .
                      "FROM Form " .
                      "WHERE AccountId=%d AND Type=%d AND Freezed IS NULL AND Year=%s AND Quarter%s AND Month%s",
                      $this->accountId,
                      $this->type,
                      $this->year,
                      empty($this->quarter) ? " IS NULL" : "=$this->quarter",
                      empty($this->month) ? " IS NULL" : "=$this->month");
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      $this->uuid = $environment->generateUuid();
      $insert = sprintf("INSERT INTO Form(Uuid, Type, AccountId, Year, Quarter, Month, MinDate, MaxDate, Dirty, Freezed) " .
                        "VALUES(0x%s, %d, %d, %s, %s, %s, '%s', '%s', %d, NULL)",
                        $this->uuid,
                        $this->type,
                        $this->accountId,
                        sqlNull($this->year),
                        sqlNull($this->quarter),
                        sqlNull($this->month),
                        $this->minDateString,
                        $this->maxDateString,
                        1);
      sqlExecute($insert);

      $this->dirty = true;
    }
    else
    {
      $this->uuid =  $row['Uuid'];
      $this->dirty = $row['Dirty'];
    }

    $this->initializeTitle();
  }

  protected function isQuarter(): bool
  {
    return !empty($this->quarter);
  }

  protected function isMonth(): bool
  {
    return !empty($this->month);
  }

  protected function generate(): void
  {
    $this->invalidate();

    $this->calculate();

    // mark the form as clean
    $this->dirty(false);
  }

  public function ensureGenerated(): void
  {
    if ($this->dirty)
    {
      // remove previous results
      $delete = sprintf("DELETE FROM FormRow WHERE FormUuid=0x%s",
                        $this->uuid);
      sqlExecute($delete);

      $delete = sprintf("DELETE FROM FormListInvoice WHERE ListId IN (SELECT Id FROM FormList WHERE FormUuid=0x%s)",
                        $this->uuid);
      sqlExecute($delete);

      $delete = sprintf("DELETE FROM FormList WHERE FormUuid=0x%s",
                        $this->uuid);
      sqlExecute($delete);

      $delete = sprintf("DELETE FROM FormSubject WHERE FormUuid=0x%s",
                        $this->uuid);
      sqlExecute($delete);

      // generate form content
      $this->generate();
    }
    else
    {
      if (empty($this->results))
      {
        $this->loadResults();
      }
    }
  }

  protected function loadResults(): void
  {
    // load float results
    $select = sprintf("SELECT Name, Value " .
                      "FROM FormRow WHERE FormUuid=0x%s",
                      $this->uuid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $name =  $row['Name'];
      $value = floatval($row['Value']);

      //logDebug("$name: $value");
      $this->results[$name] = $value;

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
  }

  protected function storeResultFloat($name, $amount, $generated=true): void
  {
    // obtain row label
    $label = $this->getRowLabel($name);

    $insert = sprintf("INSERT INTO FormRow(FormUuid, Name, Label, Value, Generated) " .
                      "VALUES(0x%s, '%s', '%s', %f, %d)",
                      $this->uuid,
                      $name,
                      sqlEscapeString($label),
                      round($amount, 3),
                      $generated ? 1 : 0);
    sqlExecute($insert);

    $this->results[$name] = $amount;
  }

  protected function getRowLabel($name): string
  {
    foreach($this->rows as $row)
    {
      if ($row['name'] == $name)
      {
        return $row['label'];
      }
    }

    return '';
  }

  public function getTitle(): string
  {
    return $this->title;
  }

  private function dirty($value): void
  {
    $update = sprintf("UPDATE Form SET Dirty=%d WHERE Uuid=0x%s",
                      $value ? 1 : 0,
                      $this->uuid);
    sqlExecute($update);
    $this->dirty = $value;
  }

  public function invalidate(): void
  {
    $this->dirty(true);
    $this->results = [];
  }

  private function resultRows()
  {
    $rows = [];

    foreach($this->rows as $rowDefinition)
    {
      $name = $rowDefinition['name'];
      $type = $rowDefinition['type'];

      $row = [
        'name' =>   $name,
        'type' =>   $type,
        'label' =>  $rowDefinition['label']
      ];

      if (array_key_exists($name, $this->results))
      {
        $result = $this->results[$name];
        if (is_float($result))
        {
          $row['result'] = frontendMoney($result, $this->langId);
        }
        else
        {
          $row['result'] = $result;
        }
      }

      array_push($rows, $row);
    }

    return $rows;
  }

  protected function roundUp($number): float
  {
    $number += 0.99;
    return floatval(intval($number));
  }

  protected function forEachMonth($lambda): void
  {
    if ($this->isQuarter())
    {
      $count = $this->quarter * 3;
      for ($month = (($this->quarter - 1) * 3) + 1; $month <= $count; ++$month)
      {
        $lambda($this, $month);
      }
    }
    else
    {
      $lambda($this, $this->month);
    }
  }

  public function generateHtml(): string
  {
    global $twig;

    $this->ensureGenerated();

    $args = [
      'title' => $this->getTitle(),
      'rows' =>  $this->resultRows()
    ];
    return $twig->render('accounting/form.html.twig', $args);
  }

  public function generatePdf(): string
  {
    $html = $this->generateHtml();

    $pdf = new pdf();
    $pdf->SetMargins(10, PDF_MARGIN_TOP + 5, 10);
    $pdf->SetHeaderMargin(PDF_MARGIN_HEADER);
    $pdf->SetFooterMargin(PDF_MARGIN_FOOTER);
    $pdf->AddPage('P', 'A4', 0);

    $pdf->SetFont(FONT_NAME, '', 8);

    $pdf->writeHTML($html, true, false, false, false, '');

    return $pdf->Output('form.pdf', 'S');
  }

  public function getUuid(): string
  {
    return $this->uuid;
  }
}
?>
