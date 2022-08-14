<?php
/*
 *  Google area chart
 *
 *  (c) Copyright 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/Chart.php');

class ChartArea extends Chart
{
  protected $stacked = true;

  public function __construct(string $name)
  {
    // call parent implementation
    parent::__construct('AreaChart', $name);
  }

  public function attachDataSource($data): void
  {
    // call parent implementation
    parent::attachDataSource($data);

    $data->generateDataHeader();
  }

  protected function generateOptions(): array
  {
    // call parent implementation
    $options = parent::generateOptions();

    $options['hAxis'] = "{titleTextStyle: {color: '#333'}}";
    $options['vAxis'] = "{minValue: 0}";

    return $options;
  }

  public function generateArgs(): array
  {
    // call parent implementation
    $args = parent::generateArgs();

    return $args;
  }
}
?>