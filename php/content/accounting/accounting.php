<?php
include_once(__DIR__ . '/../admin/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../purchase.php');

class PageAdminAccounting extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();

    $this->links['AccountingControlReport'] = '';
    $this->links['AccountingVatReport'] = '';
    $this->links['AccountingSummaryReport'] = '';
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
      // TODO: generate anual form

      // generate quarter data
      $quarters = [];
      $quarterno = intval(($currentMonth - 1) / 3) + 1;
      for (; $quarterno > 0; --$quarterno)
      {
        $months = [];
        for($monthno = ($quarterno * 3); $monthno >= (($quarterno - 1) * 3) + 1; --$monthno)
        {
          $month = [
            'number' => $monthno
          ];
          array_push($months, $month);
        }

        $quarter = [
          'number' => $quarterno,
          'label'  => $quarterLabel[$quarterno],
          'months' => $months
        ];
        array_push($quarters, $quarter);
      }

      $year = [
        'number' =>   $yearno,
        'quarters' => $quarters
      ];
      array_push($years, $year);

      $currentMonth = 12;
    }

    // call parent implementation
    $output = parent::generateAdminBody();

    $args = [
      'years' => $years
    ];
    $output .= "\n" . $this->renderTemplate('accounting/accounting.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminAccounting();
?>