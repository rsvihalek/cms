<?php
/*
 *  Sequence implementation
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/sql.php');

// TODO: create some class factory
class Sequence
{
  private $uuid = '';

  public function __construct($uuid)
  {
    $this->uuid = $uuid;
  }

  public function getCurrentAndIncrementTransaction(): string
  {
    sqlBeginTransaction();
    $sequence = $this->getCurrentAndIncrement();
    sqlCommitTransaction();

    return $sequence;
  }

  public function getCurrentAndIncrement(): string
  {
    // obtain sequence data from the database
    $sql = "SELECT Counter FROM Sequence WHERE Uuid=0x$this->uuid";
    $result = sqlSelect($sql);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      // TODO: thow exception
    }

    // increment the sequence counter
    $update = "UPDATE Sequence SET Counter=" . ($row['Counter'] + 1) . " WHERE Uuid=0x" . $this->uuid;
    sqlExecute($update);

    // TODO: build the sequence label using the templating engine
    return strval($row['Counter']);
  }
}

class SequenceOrder extends Sequence
{
  public function __construct()
  {
    parent::__construct('09752a88a23a41e29781848cd0746997');
  }
}

class SequenceInvoice extends Sequence
{
  public function __construct()
  {
    parent::__construct('3b04f845b6c1415588cf25055c0c340c');
  }
}

class SequenceBuild extends Sequence
{
  public function __construct()
  {
    parent::__construct('295fbb50f79d409c920642ba0216193d');
  }
}
?>