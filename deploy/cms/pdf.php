<?php
/*
 *  PDF base class
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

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
