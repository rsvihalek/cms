<?php

// api.activitymon.com/revert-test-purchases.php
$scriptid = 7;

include '../inc/sql.php';

// TODO: use transaction!!!

// connect to the database
scriptStart($scriptid);

function echoCount($description, $query)
{
  $result = sqlSelect($query);

  $row = sqlFetchRow($result);
  if (empty($row))
  {
    logCritical('No row returned for SQL query: ' . $query);
    exit(500);
  }

  $line = $description . ': ' . $row['Count'];
  sqlFreeResult($result);

  logInformation($line);
  echo($line . "<br />\n");
}

// dump test purchases statistics
echoCount('Test purchases', 'SELECT COUNT(*) AS Count FROM Purchase WHERE NOT Test=0');
echoCount('Test ShareIt purchases', 'SELECT COUNT(*) AS Count FROM PurchaseShareIt WHERE PurchaseId IN (SELECT Id FROM Purchase WHERE NOT Test=0)');
echoCount('Activation keys of test purchases', 'SELECT COUNT(*) AS Count FROM ActivationKey WHERE PurchaseId IN (SELECT Id FROM Purchase WHERE NOT Test=0)');

// obtain expiration date
// TODO: calculate proper value
$expiration = '2018-10-01';

// copy test purchases activation keys back into the shop
$insert = "INSERT INTO ActivationKeyShop (Full, Type, CustomerNo, Licenses, Hash, ValidUntil, UpdateUntil, Expiration) " .
          "SELECT Full, Type, CustomerNo, Licenses, Hash, ValidUntil, UpdateUntil, '" . $expiration . "' FROM ActivationKey " .
          "WHERE PurchaseId IN (SELECT Id FROM Purchase WHERE NOT Test=0)";
sqlExecute($insert);

// delete test purchases activation keys
$delete = 'DELETE FROM ActivationKey WHERE PurchaseId IN (SELECT Id FROM Purchase WHERE NOT Test=0)';
sqlExecute($delete);

// delete ShareIt test purchases
$delete = 'DELETE FROM PurchaseShareIt WHERE PurchaseId IN (SELECT Id FROM Purchase WHERE NOT Test=0)';
sqlExecute($delete);

// delete test purchases
$delete = 'DELETE FROM Purchase WHERE NOT Test=0';
sqlExecute($delete);

logInformation('Test purchases successfully reverted');
echo('Test purchases successfully reverted');

scriptStop();
?>
