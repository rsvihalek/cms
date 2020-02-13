<?php
include_once(__DIR__ . '/../page.php');

class PageOlderEvents extends Page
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
    global $sessionlangid;

    // TODO: generate page header

    $output = "<img src='https://static.activitymon.com/img/event.png' width='64' height='64' align='right' />\n";
    $output .= frontendNews(2, $sessionlangid);

    return $output;
  }
}
$page = new PageOlderEvents();
?>
