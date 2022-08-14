<?php
/*
 *  Google pie chart
 *
 *  (c) Copyright 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/Chart.php');

class ChartPie extends Chart
{
  protected $stacked = true;

  public function __construct(string $name)
  {
    // call parent implementation
    parent::__construct('PieChart', $name);
  }

  public function generateArgs(): array
  {
    // call parent implementation
    $args = parent::generateArgs();

    return $args;
  }

  protected function generateOptions(): array
  {
    // call parent implementation
    $options = parent::generateOptions();

    $options['is3D'] = "true";
    $options['width'] = 350;
    $options['height'] = 300;

    return $options;
  }
}
?>