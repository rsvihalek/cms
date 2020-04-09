<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../purchase.php');

class PageAdminAccounting extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();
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

    $currentDateTime = $environment->getCurrentDateTime();
    $monthno = intval($currentDateTime->format('m'));
    $yearno = intval($currentDateTime->format('Y'));

    $years = [];
    for (; $yearno >= 2020; --$yearno)
    {
      // TODO: generate anual form

      // generate quarter data
      $quarters = [];
      $quarterno = intval(($monthno - 1) / 3) + 1;
      for (; $quarterno > 0; --$quarterno)
      {
        $quarter = [
          'number' => $quarterno
        ];
        array_push($quarters, $quarter);
      }

      $year = [
        'number' =>   $yearno,
        'quarters' => $quarters
      ];
      array_push($years, $year);

      $monthno = 12;
    }

    // call parent implementation
    $output = parent::generateAdminBody();

    $args = [
      'years' => $years
    ];
    $output .= $this->renderTemplate('admin/accounting.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminAccounting();
?>