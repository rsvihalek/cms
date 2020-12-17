<?php
/*
 *  Database re-create setup script
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../../../db/setup.php');

$dbSetup = new DatabaseSetup();
$dbSetup->recreate();
?>