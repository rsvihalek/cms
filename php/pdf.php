<?php
include_once(__DIR__ . '/thirdparties/fpdf/fpdf.php');

function pdf_string($str)
{
  $str = str_replace("|", "\n", $str);

  $str = str_replace("Č", "C", $str);
  $str = str_replace("č", "c", $str);
  $str = str_replace("Ě", "E", $str);
  $str = str_replace("ě", "e", $str);
  $str = str_replace("Ř", "R", $str);
  $str = str_replace("ř", "r", $str);
  $str = str_replace("ů", "u", $str);
  $str = str_replace("Ň", "N", $str);
  $str = str_replace("ň", "n", $str);
  $str = str_replace("Ť", "T", $str);
  $str = str_replace("ť", "t", $str);

  return iconv('UTF-8', 'windows-1252//IGNORE', $str);
//  return iconv('UTF-8', 'ISO-8859-1', $str);
}

class pdf extends FPDF {
  function __construct()
  {
    parent::__construct();
//    parent::__consruct('P', 'mm', 'A4');
  }
}
?>
