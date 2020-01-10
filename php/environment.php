<?php
include_once(__DIR__ . '/environment/current.php');

$dbcredentials = $environment->createDatabaseCredentials($dbcredentials['database'], $dbcredentials['password']);
?>
