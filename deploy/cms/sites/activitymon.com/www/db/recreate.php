<?php
include_once(__DIR__ . '/../../../../db/setup.php');

$dbSetup = new DatabaseSetup();
$dbSetup->recreate();
?>