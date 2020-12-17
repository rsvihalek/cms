<?php
/*
 *  News page
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../frontend.php');

function newsBlock($visibility, $langid)
{
  return '<textarea cols="60" rows="20">' . htmlentities(frontendNews($visibility, $langid)) . '</textarea>';
}

class PageAdminNews extends PageAdmin
{
  public function __construct()
  {
    parent::__construct();
  }

  public function title(): string
  {
    return $this->texts['News'];
  }

  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();
  
    $output .= "<table>\n";
    $output .= "<tr><th></th><th></th></tr>\n";
    $output .= "<tr><td>" . newsBlock(1, 2) . "</td>\n";
    $output .= "<td>" . newsBlock(1, 1) . "</td></tr>\n";
    $output .= "<tr><td>" . newsBlock(2, 2) . "</td>\n";
    $output .= "<td>" . newsBlock(2, 1) . "</td></tr>\n";
    $output .= "</table>\n";

    return $output;
  }
}
$page = new PageAdminNews();
?>