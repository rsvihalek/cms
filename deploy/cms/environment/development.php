<?php
/*
 *  Development HTTP environment implementation
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

$dbcredentials = array (
//  'database' => 'actmondev',
//  'password' => 'nkd87r92o'
  'database' => 'actmondev2',
  'password' => 'maky019e=P0U'
);

include_once(__DIR__ . '/http.php');

class DevelopmentEnvironment extends HttpEnvironment
{
  public function __construct()
  {
    parent::__construct();

    $this->setLogLevel(0);
    $this->setLogLevelRequest(0);
  }
}
$environment = new DevelopmentEnvironment;
?>