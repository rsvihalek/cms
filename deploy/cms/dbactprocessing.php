<?php
/*
 *  ActivityMon activities database connection
 *
 *  (c) Copyright 2019 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/dbact.php');

class dbactprocessing extends dbact
{
  protected $subscriptionuuid = '';
  protected $accountid = 0;
  protected $environmentid = '';
  protected $processed = true;
  protected $modules = [];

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
    $row = $this->fetchAssoc($result);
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

  private function getUserId(string $user): string
  {
    $select = "SELECT Id FROM User WHERE Uuid=0x$user";
    $result = $this->select($select);
    $row = $this->fetchAssoc($result);
    $this->freeResult($result);

    if (empty($row))
    {
      logError("User $user not found");
      $this->process = false; // TODO: throw exception
    }
    else
    {
      $userid = $row['Id'];
    }
    return $userid;
  }

  private function getOSVersionId($os)
  {
    // obtain operating system version
    $mainos = strtok($os, ',');
    $architecture = strtok(',');
    $role = strtok(',');
    $major = strtok(',');
    $minor = strtok(',');
    $build = strtok(',');
  
    // currently just Windows
    $osid = 1;
  
    // obtain architecture id
    switch ($architecture) {
    case 'x86':     $architectureid = 1; break;
    case 'Itanium': $architectureid = 2; break;
    case 'x64':     $architectureid = 3; break;
    }
  
    // obtain role id
    switch ($role) {
    case 'wrk': $roleid = 1; break;
    case 'srv': $roleid = 2; break;
    }
  
    $select = 'SELECT Id FROM OSVersion WHERE ' .
              '(OSId=' . $osid . ') AND ' .
              '(ArchitectureId=' . $architectureid . ') AND ' .
              '(RoleId=' . $roleid . ') AND ' .
              '(Major=' . $major . ') AND ' .
              '(Minor=' . $minor . ') AND ' .
              '(Build=' . $build . ')';
    $result = $this->select($select);
    $row = $this->fetchAssoc($result);
    if (!empty($row))
    {
      $osversionid = $row['Id'];
    }
    $this->freeResult($result);
  
    // insert new record when not found
    if (empty($osversionid))
    {
      $insert = "INSERT INTO OSVersion (Label, OSId, ArchitectureId, RoleId, Major, Minor, Build) VALUES (" .
                "'" . actmonOSLabel($mainos, $architecture, $role, $major, $minor, $build) . "', " .
                $osid . ", " .
                $architectureid . ", " .
                $roleid . ", " .
                $major . ", " .
                $minor . ", " .
                $build . ")";
      $result = $this->execute($insert); 
      $osversionid = $this->insertId();
    }
  
    return $osversionid;
  }

  protected function getSiteHash($category): string
  {
    $site =       $category['Site'];
    $hash =       $category['SiteHash'];
    $categoryid = $category['CategoryId'];

    $escsite = $this->escapeString($site);

    $insert = "INSERT INTO Site (Hash, Dns, CategoryId) " ."
              VALUES (0x$hash, '$escsite', " .
              sqlNull($categoryid) . ") " .
              "ON DUPLICATE KEY UPDATE CategoryId=VALUES(CategoryId)";
    $this->execute($insert);

    return $hash;
  }

  protected function processEnvironment($env): void
  {
    $fp =          $env['fp'];
    $installguid = $env['installguid'];
    $osversionid = $env['osversionid'];
    $computer =    $env['computer'];
    $domain =      $env['domain'];

    $this->beginTransaction();

    // obtain device identifier
    $select = "SELECT Id FROM Device WHERE FingerPrint=0x$fp";
    $result = $this->select($select);
    $row = $this->fetchAssoc($result);
    $this->freeResult($result);
    if (empty($row))
    {
      $this->rollbackTransaction();
      logError("No device with fingerprint $fp");
      $this->processed = false;
      // TODO: throw exception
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
    $row = $this->fetchAssoc($result);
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

    $this->environmentid = $envid;
  }

  protected function getAttributeUuidRequired($node, string $attribute): string
  {
    $uuid = $this->getAttributeStringRequired($node, $attribute);
    // TODO: validate retrieved UUID
    return $uuid;
  }

  protected function getAttributeString($node, string $attribute, string $default = ''): string
  {
    return array_key_exists($attribute, $node->attributes) ? $node->attributes[$attribute] : $default;
  }

  protected function getAttributeStringRequired($node, string $attribute): string
  {
    if (!array_key_exists($attribute, $node->attributes))
    {
      $name = $node->name;
      logError("Node $name: required $attribute attribute missing");
      $this->processed = false; // TODO: throw exception
      return '';
    }

    return $node->attributes[$attribute];
  }

  private function updateEventBlock($blocktag, $entity): bool
  {
    $result = true;
    $guid = actmonGuid2Bin($blocktag->attributes['guid']);

    $started = $blocktag->attributes['started'];
    $stopped = $blocktag->attributes['stopped'];

    $update = "UPDATE " . $entity . " SET StartEventId=" . $blocktag->attributes['startevnt'] . ", Started='" . $started . "' " .
              "WHERE (Guid=UNHEX('" . $guid . "')) AND (Started>'" . $started . "')";
    if (!$this->execute($update))
    {
      $result = false;
    }

    $update = "UPDATE " . $entity . " SET StopEventId=" . $blocktag->attributes['stopevnt'] . ", Stopped='" . $stopped . "' " .
              "WHERE (Guid=UNHEX('" . $guid . "')) AND (Stopped<'" . $stopped . "')";
    if (!$this->execute($update))
    {
      $result = false;
    }

    return true;
  }

  private function synchronizeCpu($cputag): int
  {
    // obtain CPU name and identifier
    $cpuname = '';
    $cpuid = '';
    for ($child = 0; $child < $cputag->childCount; $child++)
    {
      $node = $cputag->children[$child];

      switch (strtolower($node->name)) {

      case 'name':
        $cpuname = $node->value;
        break;

      case 'identifier':
        $cpuid = $node->value;
        break;

      default:
        logWarning("Unknown Cpu tag: " . $node->name);
        break;
  
      }
    }

    // obtain id of existing CPU record
    $select = "SELECT Id FROM Cpu WHERE (Name='" . $cpuname . "') AND (Identifier='" . $cpuid . "')";
    $result = $this->select($select);
    $row = $this->fetchAssoc($result);
    $this->freeResult($result);
    if (!empty($row))
    {
      return $row['Id'];
    }

    // CPU is not in the database, insert it
    $insert = "INSERT INTO Cpu (Name, Identifier) VALUES (" .
              sqlNullString($cpuname) . ", " .
              sqlNullString($cpuid) . ")";
    $this->execute($insert);
    return $this->insertId();
  }

  private function synchronizeDevice($devtag): void
  {
    $fp =   $devtag->attributes['fp'];
    $type = $devtag->attributes['type'];

    // obtain type identifier
    switch ($type) {
    case 'computer': $typeid = 1; break;

    default:
      $this->processed = false;
      logWarning("Unknown device type: " . $type);
      $typeid = 0;
      break;
    }

    // check for existing device
    $select = "SELECT Id FROM Device WHERE " .
              "FingerPrint=UNHEX('" . $fp . "') AND TypeId=" . $typeid;
    $result = $this->select($select);
    $row = $this->fetchAssoc($result);
    $this->freeResult($result);
    if (empty($row))
    {
      $insert = "INSERT INTO Device (FingerPrint, TypeId) VALUES (" .
                "UNHEX('" . $fp . "'), " .
                $typeid . ")";
      $this->execute($insert);
      $deviceid = $this->insertId();

      // process CPUs
      for ($child = 0; $child < $devtag->childCount; $child++)
      {
        // obtain child node to be processed
        $node = $devtag->children[$child];

        switch (strtolower($node->name)) {

        case 'cpu':
          // obtain CPU identifier
          $cpuid = $this->synchronizeCpu($node);

          $insert = "INSERT INTO DeviceCpu (DeviceId, Number, CpuId) VALUES (" .
                    $deviceid . ", " .
                    $node->attributes['number'] . ", " .
                    $cpuid . ")";
          $this->execute($insert);
          break;

        default:
          logWarning("Unknown Device tag: " . $node->name);
          $this->processed = false;
          break;

        }
      }
    }
    else
    {
      $deviceid = $row['Id'];
    }
  }

  private function synchronizeService($svctag): void
  {
    $guid = actmonGuid2Bin($svctag->attributes['guid']);

    $computer =    $svctag->attributes['computer'];
    $domain =      $svctag->attributes['domain'];
    $os =          $svctag->attributes['os'];
    $installguid = actmonGuid2Bin($svctag->attributes['installation']);
    $version =     $svctag->attributes['version'];
    $fp =          $svctag->attributes['fp'];

    $osversionid = $this->getOSVersionId($os);

    // obtain environment identifier
    $env['fp'] =          $fp;
    $env['installguid'] = $installguid;
    $env['osversionid'] = $osversionid;
    $env['computer'] =    $computer;
    $env['domain'] =      $domain;
    $this->processEnvironment($env);
    
    // check for existing service
    if (!$this->guidExists($guid, 'Service'))
    {
      $computerid = $this->getComputerId($computer, $domain);
      $versionserialized = 0; // TODO: obtain real serialized version
      $insert = "INSERT INTO Service (Guid, ActivationGuid, EnvironmentId, Version) " .
                "VALUES (0x$guid, " .
                "UNHEX('" . $this->activationuuid . "'), $this->environmentid, $versionserialized)";
      $this->execute($insert);
    }
  }

  private function synchronizeServiceBlock($blocktag): void
  {
//    logDebug('ServiceBlock tag');

    $guid = actmonGuid2Bin($blocktag->attributes['guid']);

    // check for existing service block
    if ($this->guidExists($guid, 'ServiceBlock'))
    {
      $this->updateEventBlock($blocktag, 'ServiceBlock');
    }
    else
    {
      $serviceguid = actmonGuid2Bin($blocktag->attributes['service']);

      $startevent = $blocktag->attributes['startevnt'];
      $started =    $blocktag->attributes['started'];
      $stopevent =  $blocktag->attributes['stopevnt'];
      $stopped =    $blocktag->attributes['stopped'];
      
      $insert = "INSERT INTO ServiceBlock (Guid, ServiceGuid, StartEventId, Started, StopEventId, Stopped) VALUE (" .
                "UNHEX('" . $guid . "'), " .
                "UNHEX('" . $serviceguid . "'), " .
                $startevent . ", " .
                "'" . $started . "', " .
                $stopevent . ", " .
                "'" . $stopped . "')";
      $this->execute($insert);
    }
  }

  private function synchronizeSession($sessiontag): void
  {
//    logDebug('Session tag');

    $uuid = $sessiontag->attributes['uuid'];

    // check for existing session
    if (!$this->guidExists($uuid, 'Session'))
    {
      $serviceguid = actmonGuid2Bin($sessiontag->attributes['service']);
      $user =        $this->getAttributeUuidRequired($sessiontag, 'user');
      //$sessionid =   $sessiontag->attributes['id'];

      $userid = $this->getUserId($user);

      $insert = "INSERT INTO Session (Guid, ServiceGuid, UserId) " .
                "VALUES (0x$uuid, 0x$serviceguid, $userid)";
      $this->execute($insert);
    }
  }
 
  private function synchronizeSessionBlock($blocktag): void
  {
//    logDebug('SessionBlock tag');

    $guid = actmonGuid2Bin($blocktag->attributes['guid']);

    // check for existing session block
    if ($this->guidExists($guid, 'SessionBlock'))
    {
      $this->updateEventBlock($blocktag, 'SessionBlock');
    }
    else
    {
      $sessionguid = actmonGuid2Bin($blocktag->attributes['session']);

      $startevent = $blocktag->attributes['startevnt'];
      $started =    $blocktag->attributes['started'];
      $stopevent =  $blocktag->attributes['stopevnt'];
      $stopped =    $blocktag->attributes['stopped'];
      
      $insert = "INSERT INTO SessionBlock (Guid, SessionGuid, StartEventId, Started, StopEventId, Stopped) VALUE (" .
                "UNHEX('" . $guid . "'), " .
                "UNHEX('" . $sessionguid . "'), " .
                $startevent . ", " .
                "'" . $started . "', " .
                $stopevent . ", " .
                "'" . $stopped . "')";
      $this->execute($insert);
    }
  }

  private function synchronizeUser($usertag): void
  {
    $uuid = $this->getAttributeUuidRequired($usertag, "uuid");
    $name = $this->getAttributeStringRequired($usertag, "name");
    $domain = $this->getAttributeString($usertag, "domain");

    $hash = null;
    $displayname = null;
    for ($child = 0; $child < $usertag->childCount; $child++)
    {
      // obtain child node to be processed
      $node = $usertag->children[$child];

      $nodename = $node->name;
      switch (strtolower($nodename)) {

      case 'sidsha1hash':
        $hash = $node->value;
        break;

      case 'displayname':
        $displayname = $node->value;
        break;
        
      default:
        logWarning("Unknown User tag: $nodename");
        $this->processed = false;
        break;

      }
    }

    $escapedname = sqlEscapeString($name);
    $escapeddomain = sqlNullString($domain);
    $escapeddisplayname = sqlNullString($displayname);
    $insert = "INSERT INTO User(Uuid, SidSha1Hash, Name, Domain, DisplayName, AccountId) " .
              "VALUES (0x$uuid, 0x$hash, '$escapedname', $escapeddomain, $escapeddisplayname, $this->accountid) " .
              "ON DUPLICATE KEY UPDATE SidSha1Hash=VALUES(SidSha1Hash), Name=VALUES(Name), Domain=VALUES(Domain), DisplayName=VALUES(DisplayName)";
    $this->execute($insert);
  }

  private function getPathHash($path): string
  {
    $hash = sha1($path);

    // check if the hash exists
    $select = "SELECT HEX(Hash) FROM Path WHERE Hash=UNHEX('" . $hash . "')";
    logDebug2($select);
    $result = $this->select($select);
    $row = $this->fetchAssoc($result);
    $this->freeResult($result);

    // store the path when not exists
    if (empty($row))
    {
      $insert = "INSERT INTO Path (Hash, Full) VALUES (" .
                "UNHEX('" . $hash . "'), " .
                "'" . $this->escapeString($path) . "')";
      $this->execute($insert);
    }

    return $hash;
  }

  private function nullStringCondition($moduletag, $property): string
  {
    if (array_key_exists($property, $moduletag->attributes))
    {
      return '=' . sqlNullString($moduletag->attributes[$property]);
    }

    return ' IS NULL';
  }

  private function synchronizeModule($moduletag): bool
  {
//    logDebug('Module tag');

    // obtain module path and description
    for ($child = 0; $child < $moduletag->childCount; $child++)
    {
      $node = $moduletag->children[$child];
      switch (strtolower($node->name)) {

      case 'path':
        $path = $node->value;
        break;

      case 'description':
        $description = $node->value;
        break;

      default:
        logWarning("Unknown Module tag: " . $node->name);
        $result = false;
        break;

      }
    }
    $pathhash = $this->getPathHash($path);

    // check if the module exists
    $guid =   actmonGuid2Bin($moduletag->attributes['guid']);
    $size =   $moduletag->attributes['size'];
    $select = sprintf("SELECT Id FROM Module " .
                      "WHERE (PathHash=0x$pathhash) AND (Size=$size) AND " .
                      "(ProductVersion%s) AND (FileVersion%s)",
                      $this->nullStringCondition($moduletag, 'prodver'),
                      $this->nullStringCondition($moduletag, 'filever'));
    logDebug2($select);
    $result = $this->select($select);
    if (!$result)
    {
      return false;
    }
    $row = $this->fetchAssoc($result);
    $this->freeResult($result);

    if (empty($row))
    {
      $filever = array_key_exists('filever', $moduletag->attributes) ? $moduletag->attributes['filever'] : null;
      $prodver = array_key_exists('prodver', $moduletag->attributes) ? $moduletag->attributes['prodver'] : null;
      $insert = "INSERT INTO Module (PathHash, Size, ProductVersion, FileVersion, Description) VALUES (" .
                "UNHEX('" . $pathhash . "'), " .
                $size . ", " .
                sqlNullString($prodver) . ", " .
                sqlNullString($filever) . ", " .
                "'" . sqlEscapeString($description, $this->dbconn) . "')";
      logDebug2($insert);
      if (!$this->execute($insert))
      {
        return false;
      }
      $moduleid = $this->insertId();
    }
    else
    {
      $moduleid = $row['Id'];
    }
    $this->modules[$guid] = $moduleid;

    return true;
  }

  private function synchronizeUsageModule($node): void
  {
    $useruuid = $this->getAttributeUuidRequired($node, "user");
    $date = $this->getAttributeStringRequired($node, "date");
    $duration = $this->getAttributeString($node, "duration");
    $module = $this->getAttributeString($node, "module");

    $userid = $this->getUserId($useruuid);
    $moduleid = empty($module) ? null : $this->modules[$module];

    $insert = "INSERT INTO UsageModule(EnvironmentId, UserId, ModuleId, Date, Duration) " .
              "VALUES($this->environmentid, $userid, $moduleid, '$date', $duration) " .
              "ON DUPLICATE KEY UPDATE Duration=$duration";
    $this->execute($insert);
  }
  
  private function synchronizeUsageSite($node): void
  {
    $useruuid = $this->getAttributeUuidRequired($node, "user");
    $date = $this->getAttributeStringRequired($node, "date");
    $duration = $this->getAttributeString($node, "duration");
    $site = $this->getAttributeString($node, "site");

    $userid = $this->getUserId($useruuid);
    $siteret = siteCategorize($site);

    $siteid =     $siteret['SiteId'];
    $sitehash =   $siteret['SiteHash'];
    $categoryid = $siteret['CategoryId'];

    $insert = "INSERT INTO Site(Id, Hash, Dns, CategoryId) " .
              "VALUES($siteid, 0x$sitehash, '$site', $categoryid)" .
              "ON DUPLICATE KEY UPDATE CategoryId=$categoryid";
    $this->execute($insert);

    $insert = "INSERT INTO UsageSite(EnvironmentId, UserId, SiteId, Date, Duration) " .
              "VALUES($this->environmentid, $userid, $siteid, '$date', $duration) " .
              "ON DUPLICATE KEY UPDATE Duration=$duration";
    $this->execute($insert);
  }
  
  public function synchronizeXml($root): bool
  {
    // check the root tag
    // TODO: check the root tag version
    if (strtolower($root->name) != 'activities')
    {
      logError('Invalid root tag');
      $this->processed = false;
      return false;
    }

    for ($child = 0; $child < $root->childCount; $child++)
    {
      // obtain child node to be processed
      $node = $root->children[$child];

      $tagresult = true;
      switch (strtolower($node->name)) {

      case 'user':
        $this->synchronizeUser($node);
        break;

      case 'device':
        $this->synchronizeDevice($node);
        break;

      case 'service':
        $this->synchronizeService($node);
        break;

      case 'serviceblock':
        $this->synchronizeServiceBlock($node);
        break;
 
      case 'session':
        $this->synchronizeSession($node);
        break;

      case 'sessionblock':
        $this->synchronizeSessionBlock($node);
        break;

      case 'module':
        $tagresult = $this->synchronizeModule($node);
        break;

/*      case 'process':
        $tagresult = $this->processProcess($node);
        break;

      case 'window':
        $tagresult = $this->processWindow($node);
        break;

      case 'caption':
        $this->processCaption($node);
        break;

      case 'focus':
        $this->synchronizeFocus($node);
        break;

      case 'web':
        $this->processWeb($node);
        break;*/

      case 'event':
        $tagresult = $this->processEvent($node);
        break;

      case 'usagemodule':
        $this->synchronizeUsageModule($node);
        break;

      case 'usagesite':
        $this->synchronizeUsageSite($node);
        break;

      default:
        logWarning("Unknown tag: " . $node->name);
        $this->processed = false;
        break;

      }

      if (!$tagresult)
      {
        $this->processed = false;
      }
    }
    return $this->processed;
  }
}
?>