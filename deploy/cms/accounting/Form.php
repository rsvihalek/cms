<?php
/*
 *  Form base class
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../File.php');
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
  protected $files =   [];

  protected $saved =     '';
  protected $savedName = '';

  public function __construct($type, $accountId)
  {
    $this->type =      $type;
    $this->accountId = $accountId;
  }

  public function initializeUuid($uuid): void
  {
    $this->uuid = $uuid;

    $select = sprintf("SELECT AccountId, Year, Quarter, Month, MinDate, MaxDate, Dirty, Saved, SavedName " .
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

    $this->saved =     $row['Saved'];
    $this->savedName = $row['SavedName'];

    $this->initializeTitle();
    $this->loadFiles();
  }

  private function initializeTitle(): void
  {
    if ($this->isYear())
    {
      $this->title = "$this->year $this->title";
    }
    else if ($this->isMonth())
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

  public function initializeYear($year): void
  {
    $this->year =    $year;
    $this->quarter = 0;
    $this->month =   0;

    // calculate year date range
    $this->minDate = new DateTime("$year-01-01");
    $this->maxDate = clone $this->minDate;
    $this->maxDate->add(DateInterval::createFromDateString('1 year'));

    $this->initialize();
  }

  private function initialize(): void
  {
    global $environment;

    $this->minDateString = $this->minDate->format('Y-m-d');
    $this->maxDateString = $this->maxDate->format('Y-m-d');

    $select = sprintf("SELECT HEX(Uuid) AS Uuid, Dirty " .
                      "FROM Form " .
                      "WHERE AccountId=%d AND Type=%d AND Saved IS NULL AND Year=%s AND Quarter%s AND Month%s",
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
      $insert = sprintf("INSERT INTO Form(Uuid, Type, AccountId, Year, Quarter, Month, MinDate, MaxDate, Dirty, Saved) " .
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
    $this->loadFiles();
  }

  protected function isYear(): bool
  {
    return empty($this->quarter) && empty($this->month);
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
      $delete = sprintf("DELETE FROM FormRow WHERE FormUuid=0x%s AND Generated",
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

      $delete = sprintf("DELETE FROM FormFile WHERE FormUuid=0x%s AND Generated",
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
    // obtain predefined results
    $this->fillResultsDefault();

    // load float results
    $select = sprintf("SELECT Name, Value " .
                      "FROM FormRow WHERE FormUuid=0x%s",
                      $this->uuid);
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $name =  $row['Name'];
      $value = floatval($row['Value']);

      $index = $this->internalRowName($name);
      $this->results[$index] = $value;
    }
    sqlFreeResult($result);

    // load form files
    $this->loadFiles();
  }

  public function storeResultUserFloat(string $name, float $amount): void
  {
    // obtain row label
    $label = $this->getRowLabel($name);

    $generated = 0;
    $amount = round($amount, 3);
    $insert = sprintf("INSERT INTO FormRow(FormUuid, Name, Label, Value, Generated) " .
                      "VALUES(0x%s, '%s', '%s', %f, %d) " .
                      "ON DUPLICATE KEY UPDATE Value=%f, Generated=%d",
                      $this->uuid,
                      $name,
                      sqlEscapeString($label),
                      $amount,
                      $generated,
                      $amount,
                      $generated);
    sqlExecute($insert);
  }

  protected function storeResultFloat(string $name, float $amount, $generated=true): void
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

    $index = $this->internalRowName($name);
    $this->results[$index] = $amount;
  }

  public function getRowsDefinition(): array
  {
    return $this->rows;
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

  private function dirty(bool $value): void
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

      $index = $this->internalRowName($name);
      if (array_key_exists($index, $this->results))
      {
        $result = $this->getResult($name);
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
    if (empty($number))
    {
      $number = 0.0;
    }

    $number += 0.999;
    return floatval(intval($number));
  }

  protected function roundUp100($number): float
  {
    return $this->roundUp($number / 100.0) * 100.0;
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

  public function generateHtmlWithTitle(): string
  {
    global $twig;

    $this->ensureGenerated();

    $args = [
      'title' => $this->getTitle(),
      'rows' =>  $this->resultRows()
    ];
    return $twig->render('accounting/form-class.html.twig', $args);
  }

  public function generateHtml(): string
  {
    global $twig;

    $this->ensureGenerated();

    $args = [
      'title' => '',
      'rows' =>  $this->resultRows()
    ];
    return $twig->render('accounting/form-class.html.twig', $args);
  }

  private function generatePdf(): string
  {
    $html = $this->generateHtmlWithTitle();

    $pdf = new pdf();
    $pdf->SetMargins(10, PDF_MARGIN_TOP + 5, 10);
    $pdf->SetHeaderMargin(PDF_MARGIN_HEADER);
    $pdf->SetFooterMargin(PDF_MARGIN_FOOTER);
    $pdf->AddPage('P', 'A4', 0);

    $pdf->SetFont(FONT_NAME, '', 8);

    $pdf->writeHTML($html, true, false, false, false, '');

    return $pdf->Output('form.pdf', 'S');
  }

  public function getPdfName(): string
  {
    return $this->getTitle() . '.pdf';
  }

  public function getPdf(): string
  {
    global $environment;

    foreach($this->files as $file)
    {
      if ($file['generated'])
      {
        // TODO: check for PDF file type

        $fileName = $environment->getPathBlobs() . strtolower($file['hash']);

        $file = fopen($fileName, "rb");
        $pdf = fread($file, filesize($fileName));
        fclose($file);

        return $pdf;
      }
    }

    // no generated PDF available, generate it
    $pdf = $this->generatePdf();
    $pdfName = $this->getPdfName();
    $file = new FileContent($pdfName, $pdf, FILE_TYPE_PDF);

    $this->addFile($file, 1);

    return $pdf;
  }

  public function getUuid(): string
  {
    return $this->uuid;
  }

  public function addFileUploaded(string $name, string $tmpFilePath): string
  {
    $type = FILE_TYPE_FROMEXTENSION;
    $file = new FileUploaded($name, $tmpFilePath, $type);

    return $this->addFile($file, 0);
  }

  private function addFile($file, $generated): string
  {
    global $environment;

    $uuid = $environment->generateUuid();
    $created = $environment->getCurrentDateTime();
    $insert = sprintf("INSERT INTO FormFile(Uuid, FormUuid, FileNamedId, Created, Generated) " .
                      "VALUES(0x%s, 0x%s, %d, '%s', %d)",
                      $uuid,
                      $this->getUuid(),
                      $file->getFileNamedId(),
                      $created->format('Y-m-d H:i:s'),
                      $generated);
    sqlExecute($insert);

    // reload form files
    $this->loadFiles();

    return $uuid;
  }

  public function removeFile(string $uuid): void
  {
    $delete = sprintf("DELETE FROM FormFile " .
                      "WHERE Uuid=0x%s AND FormUuid=0x%s",
                      $uuid,
                      $this->getUuid());
    sqlExecute($delete);

    unset($this->files[$uuid]);
  }

  public function getFiles(): array
  {
    return $this->files;
  }

  private function loadFiles(): void
  {
    $files = [];

    $query = sprintf("SELECT HEX(ff.Uuid) AS Uuid, fn.Name, ff.Generated, DATE(ff.Created) AS Created, " .
                     "HEX(f.HashSha1) AS HashSha1, f.Size " .
                     "FROM FormFile ff LEFT OUTER JOIN FileNamed fn ON ff.FileNamedId=fn.Id " .
                     "LEFT OUTER JOIN File f ON fn.FileId=f.Id " .
                     "WHERE FormUuid=0x%s",
                     $this->getUuid());
    $result = sqlSelect($query);

    while($row = sqlFetchRow($result))
    {
      $uuid =      strtolower($row['Uuid']);
      $name =      $row['Name'];
      $hash =      strtolower($row['HashSha1']);
      $generated = $row['Generated'];
      $size =      $row['Size'];
      $created =   $row['Created'];

      // currently just czech is supported
      $langId = 1;

      $file = [
        'name' =>      $name,
        'generated' => $generated,
        'hash' =>      $hash,
        'size' =>      $size,
        'created' =>   frontendDate($created, $langId)
      ];
      $files[$uuid] = $file;
    }
    sqlFreeResult($result);

    $this->files = $files;
  }

  public function isSaved(): bool
  {
    return !empty($this->saved);
  }

  public function getSavedName(): string
  {
    return $this->savedName;
  }

  public function getSavedTimestamp(): string
  {
    return $this->saved;
  }

  public function save(string $name): void
  {
    global $environment;

    $dateTime = $environment->getCurrentDateTime();
    $this->saved = $dateTime->format('Y-m-d H:i:s');

    $update = sprintf("UPDATE Form SET Saved='%s', SavedName='%s'" .
                      "WHERE Uuid=0x%s",
                      $this->saved,
                      sqlEscapeString($name),
                      $this->uuid);
    sqlExecute($update);

    $this->savedName = $name;
  }

  public function delete(): void
  {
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

    $delete = sprintf("DELETE FROM FormFile WHERE FormUuid=0x%s",
                      $this->uuid);
    sqlExecute($delete);

    $delete = sprintf("DELETE FROM Form WHERE Uuid=0x%s",
                      $this->uuid);
    sqlExecute($delete);
  }

  protected function internalRowName(string $row): string
  {
    return "row$row";
  }

  public function getResult($row)
  {
    $index = $this->internalRowName($row);
    return $this->results[$index];
  }

  public function getResultFloat($row): float
  {
    $index = $this->internalRowName($row);
    return $this->results[$index];
  }

  private function fillResultsDefault(): void
  {
    foreach($this->rows as $rowDefinition)
    {
      if (array_key_exists('user', $rowDefinition))
      {
        $name =    $rowDefinition['name'];
        $default = $rowDefinition['user'];

        $index = $this->internalRowName($name);
        $this->results[$index] = $default;
      }
    }
  }

  public function calculate(): void
  {
    // obtain predefined results
    $this->fillResultsDefault();

    // obtain not generated results from the database
    $select = sprintf("SELECT Name, Value " .
                      "FROM FormRow WHERE FormUuid=0x%s AND NOT Generated",
                      $this->uuid);
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $name =  $row['Name'];
      $value = floatval($row['Value']);

      $index = $this->internalRowName($name);
      $this->results[$index] = $value;
    }
    sqlFreeResult($result);
 }
}
?>