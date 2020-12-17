<?php
/*
 *  ActivityMon activities database connection
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/dbact.php');

class dbactprocessing extends dbact
{
  protected $processed = true;

  protected function errorHandler($sql)
  {
    $this->processed = false;
    parent::errorHandler($sql);
  }

  protected function getEntityNameId($entity, $name)
  {
    $escname = $this->escapeString($name);

    $sql = "SELECT Id FROM " . $entity . " WHERE Name='" . $escname . "'";
    $result = $this->select($sql);
    $row = $this->fetchRow($result);
    $this->freeResult($result);

    if (empty($row))
    {
      $insert = "INSERT INTO " . $entity . " (Name) VALUES (" .
                "'" . $escname . "')";
      $this->execute($insert);
      $nameid = $this->insertId();
    }
    else
    {
      $nameid = $row['Id'];
    }
    return $nameid;
  }

  protected function getComputerId($computer)
  {
    return $this->getEntityNameId("Computer", $computer);
  }

  protected function getDomainId($domain)
  {
    return $this->getEntityNameId("Domain", $domain);
  }

  protected function getSiteHash($category)
  {
    $site =       $category['Site'];
    $hash =       $category['SiteHash'];
    $categoryid = $category['CategoryId'];

    $escsite = $this->escapeString($site);

    $insert = "INSERT INTO Site (Hash, Dns, CategoryId) VALUES (" .
              "UNHEX('" . $hash . "'), " . 
              "'" . $escsite . "', " .
              sqlNull($categoryid) . ") " .
              "ON DUPLICATE KEY UPDATE CategoryId=VALUES(CategoryId)";
    $this->execute($insert);

    return $hash;
  }

  protected function processEnvironment($env)
  {
    $fp =          $env['fp'];
    $installguid = $env['installguid'];
    $osversionid = $env['osversionid'];
    $computer =    $env['computer'];
    $domain =      $env['domain'];

    $this->beginTransaction();

    // obtain device identifier
    $select = "SELECT Id FROM Device WHERE FingerPrint=UNHEX('" . $fp . "')";
    $result = $this->select($select);
    $row = $this->fetchRow($result);
    $this->freeResult($result);
    if (empty($row))
    {
      $this->rollbackTransaction();
      logError("No device with fingerprint " . $fp);
      $this->processed = false;
      return;
    }
    $deviceid = $row['Id'];

    // obtain computer name identifier
    $computerid = $this->getComputerId($computer);

    // obtain domain name identifier
    $domainid = $this->getDomainId($domain);

    $select = "SELECT Id FROM Environment WHERE " .
            "DeviceId=" . $deviceid . " AND " .
            "InstallGuid=UNHEX('" . $installguid . "') AND " .
            "OSVersionId=" . $osversionid . " AND " .
            "ComputerId=" . $computerid . " AND " .
            "DomainId=" . $domainid;
    $result = $this->select($select);
    $row = $this->fetchRow($result);
    $this->freeResult($result);

    if (empty($row))
    {
      $insert = "INSERT INTO Environment (DeviceId, InstallGuid, OSVersionId, ComputerId, DomainId) VALUES (" .
                $deviceid . ", " .
                "UNHEX('" . $installguid . "'), " .
                $osversionid . ", " .
                $computerid . ", " .
                $domainid . ")";
      $this->execute($insert);
      $envid = $this->insertId();
    }
    else
    {
      $envid = $row['Id'];
    }

    $this->commitTransaction();

    return $envid;
  }
}
?>
