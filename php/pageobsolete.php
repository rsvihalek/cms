<?php
include_once(__DIR__ . '/page.php');

class PageObsolete extends Page
{
  public function __construct($scriptid)
  {
    // call parent implementation
    parent::__construct();

    $this->scriptid = $scriptid;
  }
}
?>
