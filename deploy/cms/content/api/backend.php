<?php
/*
 *  Backend script
 *
 *  (c) Copyright 2019 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../script.php');

class BackEndScript extends ScriptOutput
{
  public function __construct()
  {
    parent::__construct();
  }

  public function handleAction($action)
  {
    global $environment;

    // this script can be accessed just from the backend
    actmonBackEndAddrOnly();

    if ($action == 'updatekeys')
    {
      // load activation key data from the POST
      $keyid =       $environment->getParam('KeyId');
      $key =         $environment->getParam('Full');
      $type =        $environment->getParam('Type');
      $customerno =  $environment->getParam('CustomerNo');
      $licenses =    $environment->getParam('Licenses');
      $hash =        $environment->getParam('Hash');
      $validuntil =  $environment->getParam('ValidUntil');
      $updateuntil = $environment->getParam('UpdateUntil');
      $expiration =  $environment->getParam('Expiration');

      // check for received activation key
      if (!empty($key))
      {
        // obtain expiration date
        // TODO: calculate proper value

        // create SQL statement
        if (empty($keyid))
        {
          $sql = 'INSERT INTO ShopActivationKey (Full, Type, CustomerNo, Licenses, Hash, UpdateUntil, Expiration) VALUES (' .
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
          $sql = 'UPDATE ShopActivationKey SET ' .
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
      $currentdatetime = $environment->getCurrentDateTime();
      $select = "SELECT Id AS KeyId, Full FROM ShopActivationKey WHERE " .
                "(DATE(Expiration) <= '" . $currentdatetime->format('Y-m-d') . "') OR (Expiration IS NULL) " .
                "ORDER BY Id ASC LIMIT 1";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (empty($row))
      {
        logInformation('No activation key needs to be updated');

        // set status to signal there is no expired activation key
        $this->setHttpStatus(204);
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

        $this->appendToOutput($xml);
      }
      sqlFreeResult($result);

      return true;
    }

    parent::handleAction($action);
  }
}
$page = new BackEndScript();
?>