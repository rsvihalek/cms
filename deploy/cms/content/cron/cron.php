<?php
/*
 *  Cron script base class
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../scriptoutput.php');

class ScriptCron extends ScriptOutput
{
  protected $now = null;
  protected $nowDateString = '';

  protected $yesterday = null;
  protected $yesterdayDateString = '';

  protected $weekAgo = null;
  protected $weekAgoDateString = '';

  protected $monthAgo = null;
  protected $monthAgoDateString = '';

  protected $yearAgo = null;
  protected $yearAgoDateString = '';

  public function __construct()
  {
    global $environment;

    // call parent implementation
    parent::__construct();

    // obtain current date
    $this->now = $environment->getCurrentDateTime();
    $this->nowDateString = $this->dateString($this->now);

    // obtain yesterday
    $this->yesterday = clone $this->now;
    $this->yesterday->sub(DateInterval::createFromDateString('1 day'));
    $this->yesterdayDateString = $this->dateString($this->yesterday);

    // obtain date of week ago
    $this->weekAgo = clone $this->now;
    $this->weekAgo->sub(DateInterval::createFromDateString('7 day'));
    $this->weekAgoDateString = $this->dateString($this->weekAgo);

    // obtain date of month ago
    $this->monthAgo = clone $this->now;
    $this->monthAgo->sub(DateInterval::createFromDateString('1 month'));
    $this->monthAgoDateString = $this->dateString($this->monthAgo);

    $this->yearAgo = clone $this->now;
    $this->yearAgo->sub(DateInterval::createFromDateString('1 year'));
    $this->yearAgoDateString = $this->dateString($this->yearAgo);
  }

  protected function dateString($date): string
  {
    return $date->format('Y-m-d');
  }

  protected function dateTimeString($dateTime): string
  {
    return $dateTime->format('Y-m-d H:i:s');
  }

  public function invoke(): void
  {
    global $environment;
    
    // validate passed key
    $key = $environment->getParam('key');
    $cronkey = actmonGetProperty('CronKey');
    if ($key != $cronkey)
    {
      logWarning('No actions invoked, invalid key: ' . $key);
      $environment->exitScript(400);
    }
  }
}
?>