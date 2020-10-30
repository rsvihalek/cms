<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../purchase.php');

class PageAccountingSummary extends PageAccounting
{
  public function __construct ()
  {
    parent::__construct();

    $this->links['AccountingForm'] = '';
    $this->links['AccountingControlReport'] = '';
    $this->links['AccountingVatReport'] = '';
    $this->links['AccountingSummaryReport'] = '';
    $this->links['AccountingHealthReport'] = '';
    $this->links['AccountingSocialReport'] = '';
    $this->links['AccountingIncomeReport'] = '';
    $this->links['AccountingAnnualReport'] = '';
    $this->links['AccountingInvoicesIssued'] = '';
    $this->links['AccountingInvoicesReceived'] = '';
    $this->links['AccountingInvoicesProforma'] = '';
  }

  protected function handleAdminAction(string $action): bool
  {
    return parent::handleAdminAction($action);
  }
  
  protected function title(): string
  {
    return $this->texts['Accounting'];
  }

  protected function generateAdminBody(): string
  {
    global $environment;

    $quarterLabel = [
      1  => 'i',
      2  => 'ii',
      3  => 'iii',
      4  => 'iv'
    ];

    $currentDateTime = $environment->getCurrentDateTime();
    $currentMonth = intval($currentDateTime->format('m'));
    $yearno = intval($currentDateTime->format('Y'));

    $years = [];
    for (; $yearno >= 2020; --$yearno)
    {
      // generate quarter data
      $quarters = [];
      $quarterno = intval(($currentMonth - 1) / 3) + 1;
      for (; $quarterno > 0; --$quarterno)
      {
        $forms = [];

        // create control report form
        array_push($forms, $this->createForm(2, $yearno, $quarterno, null));

        // create vat report form
        array_push($forms, $this->createForm(3, $yearno, $quarterno, null));

        $monthfirst = (($quarterno - 1) * 3) + 1;
        $monthlast =  ($quarterno * 3);
        for($monthno = $monthlast; $monthno >= $monthfirst; --$monthno)
        {
          // create month's summary report form
          array_push($forms, $this->createForm(1, 2020, null, $monthno));
        }

        $quarter = [
          'number' => $quarterno,
          'label'  => $quarterLabel[$quarterno],
          'forms' =>  $forms
        ];
        array_push($quarters, $quarter);
      }

      // generate anual forms
      $forms = [];
      array_push($forms, $this->createForm(7, $yearno));
      array_push($forms, $this->createForm(6, $yearno));
      array_push($forms, $this->createForm(4, $yearno));
      array_push($forms, $this->createForm(5, $yearno));

      $year = [
        'number' =>   $yearno,
        'quarters' => $quarters,
        'forms' =>    $forms
      ];
      array_push($years, $year);

      $currentMonth = 12;
    }

    // call parent implementation
    $output = parent::generateAdminBody();

    $args = [
      'years' => $years
    ];
    $output .= $this->renderTemplate('accounting/accounting.html.twig', $args);
    return $output;
  }

  private function createForm($type, $year, $quarter=null, $month=null): array
  {
    $forms = [];
    $query = sprintf("SELECT HEX(Uuid) AS Uuid, SavedName, Saved " .
                     "FROM Form " .
                     "WHERE Type=%d AND NOT Saved IS NULL AND Year=%d AND Quarter%s AND Month%s " .
                     "ORDER BY Type ASC, Month DESC",
                     $type,
                     $year,
                     empty($quarter) ? ' IS NULL' : "=$quarter",
                     empty($month) ? ' IS NULL' : "=$month");
    $result = sqlSelect($query);
    while ($row = sqlFetchRow($result))
    {
      $uuid =  $row['Uuid'];
      $name =  $row['SavedName'];
      $saved = $row['Saved'];

      $form = [
        'uuid' =>  $uuid,
        'name' =>  $name,
        'saved' => $saved
      ];
      array_push($forms, $form);
    }
    sqlFreeResult($result);

    $form = [
      'type' =>    $type,
      'year' =>    $year,
      'quarter' => $quarter,
      'month' =>   $month,
      'saved' =>   $forms
    ];

    return $form;
  }
}
$page = new PageAccountingSummary();
?>