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
  protected $dbcoonn = null;
  protected $name = '';
  protected $query = '';
  protected $columnformat = '';
  protected $dataheader = false;

  public function __construct($dbconn, string $name)
  {
    $this->dbconn = $dbconn;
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

  public function getRows(): array
  {
    $dbconn = $this->dbconn;

    $rows = [];
    $result = $dbconn->select($this->query);
    while($row = $dbconn->fetchAssoc($result))
    {
      array_push($rows, $row);
    }
    $dbconn->freeResult($result);

    return $rows;
  }

  public function generateArgs(): array
  {
    $dbconn = $this->dbconn;

    $rows = [];
    $result = $dbconn->select($this->query);
    while($row = $dbconn->fetchRow($result))
    {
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
    $dbconn->freeResult($result);

    $args = [
      'name' =>         $this->name,
      'rows' =>         $rows,
      'columnheader' => $this->dataheader
    ];

    return $args;
  }
}
?>