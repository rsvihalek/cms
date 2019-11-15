<?php
include_once(__DIR__ . '/environment/cmdline.php');
//include_once(__DIR__ . '/environment/development.php');
//include_once(__DIR__ . '/environment/production.php');

$dbcredentials = $environment->createDatabaseCredentials($dbcredentials['database'], $dbcredentials['password']);
?>
