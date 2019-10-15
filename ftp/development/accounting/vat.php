<?php
include_once(__DIR__ . 'form.php');

class formVat : extends form
{
    protected $quarter;

    public function __construct($year, $quarter)
    {
      parent::__construct($year);

      $this->quarter = $quarter;
    }
  }
?>
