<?php
/*
 *  Google charts base class
 *
 *  (c) Copyright 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/DataSource.php');

class Chart
{
  protected $class = '';
  protected $name = '';
  protected $data = null;

  protected function __construct(string $class, string $name)
  {
    $this->class = $class;
    $this->name = $name;
  }

  public function name(): string
  {
    return $this->name;
  }

  public function attachDataSource($data): void
  {
    $this->data = $data;
  }

  public function generateArgs(): array
  {
    $args = [
      'name' =>       $this->name,
      'class' =>      $this->class,
      'options' =>    $this->generateOptions(),
      'datasource' => $this->data->name()
    ];

    return $args;
  }

  protected function generateOptions(): array
  {
    $options = [
      'title' => "localizedText('" . $this->name . "Title')"
    ];

    return $options;
  }

  public function place($width, $height): string
  {
    return "<div id='$this->name' style='max-width:$width; height:$height'></div>";
  }
}
?>