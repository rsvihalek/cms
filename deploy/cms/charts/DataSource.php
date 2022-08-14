<?php
/*
 *  Google charts data source
 *
 *  (c) Copyright 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

class DataSource
{
  protected $name = '';
  protected $query = '';
  protected $columnformat = '';
  protected $dataheader = false;

  public function __construct(string $name)
  {
    $this->name = $name;
  }

  public function name(): string
  {
    return $this->name;
  }

  public function setQuery(string $query, string $columnformat): void
  {
    $this->query = $query;
    $this->columnformat = $columnformat;
  }

  public function generateDataHeader(): void
  {
    $this->dataheader = true;
  }

  public function generateArgs(): array
  {
    // generate query result
    $rows = [];
    $result = sqlSelect($this->query);
    //$first = true;
    while($row = mysqli_fetch_row($result))
    {
/*      if ($first)
      {
        // generate data header if requested
        if ($this->dataheader)
        {
          $datarow = [];
          $columns = array_keys($row);
          for($index = 0; $index < count($columns); ++$index)
          {

          }

          array_push($rows, $datarow);
        }

        $first = false;
      }*/

      $datarow = [];
      for($index = 0; $index < count($row); ++$index)
      {
        $data = $row[$index];
        switch($this->columnformat[$index]) {

        case 's': // string
          array_push($datarow, "'$data'");
          break;

        case 'd': // date
          $data = frontendDate($data);
          array_push($datarow, "'$data'");
          break;

        case 'i': // integer
          array_push($datarow, intval($data));
          break;

        }
      }
      array_push($rows, $datarow);
    }
    sqlFreeResult($result);

    $args = [
      'name' =>         $this->name,
      'rows' =>         $rows,
      'columnheader' => $this->dataheader
    ];

    return $args;
  }
}
?>