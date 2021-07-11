<?php
/*
 *  Build number generation script
 *
 *  (c) Copyright 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../script.php');
include_once(__DIR__ . '/../../sequence.php');

class BuildScript extends ScriptOutput
{
  public function __construct()
  {
    parent::__construct();
  }

  public function invoke(): void
  {
    $sequence = new SequenceBuild();
    $build = $sequence->getCurrentAndIncrement();

    $this->setHttpHeader('Content-type: text/plain');
    $this->appendToOutput($build);
  }
}
$page = new BuildScript();
?>