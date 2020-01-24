<?php
include_once(__DIR__ . '/thirdparties/tcpdf/tcpdf.php');

define('FONT_NAME', 'freeserif');

function pdf_string($str)
{
  $str = str_replace("|", "\n", $str);
  return $str;
}

class pdf extends TCPDF {
//class pdf extends FPDF {
  function __construct()
  {
    parent::__construct();
  }
}
?>
