<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../invoice.php');
include_once(__DIR__ . '/../purchase.php');

class frontendAdminAccounting extends frontendAdminPage
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['Quarter'] = '';
  }

  public function handleAdminAction(string $action): bool
  {
    return parent::handleAdminAction($action);
  }
  
  function title()
  {
    return $this->texts['Accounting'];
  }

  function generateAdminBody()
  {
    // call parent implementation
    parent::generateAdminBody();

    // generate year data
    $month = intval(date('m'));
    $year = intval(date('Y'));
    for (; $year >= 2019; --$year)
    {
      echo("<h2>" . $year . "</h2>");

      // TODO: generate anual form

      // generate quarter data
      $quarter = intval(($month - 1) / 3) + 1;
      for (; $quarter > 0; --$quarter)
      {
        echo("<h3>" . $quarter . ". " . $this->texts['Quarter'] . "</h3>");
      }

      $month = 12;
    }
  }
}
$page = new frontendAdminAccounting();
?>
