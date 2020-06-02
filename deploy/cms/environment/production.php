<?php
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
}

$environment = new ProductionEnvironment;
?>
