<?php

// api.activitymon.com/backend.php
$scriptid = 16;

include '../inc/actmon.php';

scriptStart($scriptid);

// this script can be accessed just from the backend
actmonBackEndAddrOnly();

// obtain action to be perofmed
$action = actmonParam('action');

if ($action == 'updatekeys')
{
  // load activation key data from the POST
  $keyid =       actmonParam('KeyId');
  $key =         actmonParam('Full');
  $type =        actmonParam('Type');
  $customerno =  actmonParam('CustomerNo');
  $licenses =    actmonParam('Licenses');
  $hash =        actmonParam('Hash');
  $validuntil =  actmonParam('ValidUntil');
  $updateuntil = actmonParam('UpdateUntil');
  $expiration =  actmonParam('Expiration');

  // check for received activation key
  if (!empty($key))
  {
    // obtain expiration date
    // TODO: calculate proper value

    // create SQL statement
    if (empty($keyid))
    {
      $sql = 'INSERT INTO ActivationKeyShop (Full, Type, CustomerNo, Licenses, Hash, UpdateUntil, Expiration) VALUES (' .
        '"' . $key . '", ' .
        '"' . $type . '", ' .
        $customerno . ', ' .
        $licenses . ', ' .
        $hash . ', ' .
//        sqlNullString($validuntil) . ', ' .
        sqlNullString($updateuntil) . ', ' .
        '"' . $expiration . ')';
    }
    else
    {
      $sql = 'UPDATE ActivationKeyShop SET ' .
        'Full="' . $key . '", ' .
        'Type="' . $type . '", ' .
        'CustomerNo=' . $customerno . ', ' .
        'Licenses=' . $licenses . ', ' .
        'Hash=' . $hash . ', ' .
//        'ValidUntil=' . sqlNullString($validuntil) . ', ' .
        'UpdateUntil=' . sqlNullString($updateuntil) . ', ' .
        'Expiration="' . $expiration . '" ' .
        'WHERE Id=' . $keyid;
    }
    sqlExecute($sql);
  }

  // check for another expired activation key
  $select = "SELECT Id AS KeyId, Full FROM ActivationKeyShop WHERE " .
            "(DATE(Expiration) <= CURDATE()) OR (Expiration IS NULL) LIMIT 1";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  if (empty($row))
  {
    logInformation('No activation key needs to be updated');

    // set status to signal there is no expired activation key
    http_response_code(204);
  }
  else
  {
    // obtain parameters of expired activation key
    $keyid = $row['KeyId'];
    $key = $row['Full'];

    $xml =  "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n";
    $xml .= "<ActivationKey>\n";
    $xml .= "  <Id>" . $keyid . "</Id>\n";
    $xml .= "  <Full>" . $key . "</Full>\n";
    $xml .= "</ActivationKey>\n";

    echo($xml);
  }
  sqlFreeResult($result);
}

scriptStop();
?>
