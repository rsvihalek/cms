<?php
include_once(__DIR__ . '/../frontend.php');

class frontendOlderEvents extends frontendPage
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['OlderEvents'] = '';
  }

  function title()
  {
    return $this->texts['OlderEvents'];
  }

  public function generateBody()
  {
    // TODO: generate page header

    global $sessionlangid;
    echo("<img src='https://static.activitymon.com/img/event.png' width='64' height='64' align='right' />\n");
    echo(frontendNews(2, $sessionlangid) . "\n");
  }
}
$page = new frontendOlderEvents();
?>
