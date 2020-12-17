<?php
/*
 *  Production HTTP environment implementation
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

$dbcredentials = array (
  'database' => 'actmon',
  'password' => 'klsdyut94w'
);
  
include_once(__DIR__ . '/../session.php');
include_once(__DIR__ . '/http.php');

class ProductionEnvironment extends HttpEnvironment
{
  public function hasActivity()
  {
    return sessionIsAdministrator();
  }

  public function getDatabasesToSetup(): array
  {
    $databases = parent::getDatabasesToBackup();

    $databases['actmoncloud'] = $this->createDatabaseCredentials('actmoncloud001', 'GRnip3Mq*sozRl81');

    return $databases;
  }
}

$environment = new ProductionEnvironment;
?>