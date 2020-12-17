<?php
/*
 *  Cloud processing script
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../../../actmon.php');
include_once(__DIR__ . '/../../../../url.php');
include_once(__DIR__ . '/../../../../dbactprocessing.php');
include_once(__DIR__ . '/../../../../xml.php');

/*function serializeVersion($version)
{
  // calculate version id
  $major = strtok($version, '.');
  $minor = strtok('.');
  $update = strtok('.');
  $build = strtok('.');
  return ($major << 28) | ($minor << 24) | ($update << 16) | $build;
}*/

class xmlDatabase extends dbactprocessing
{
  private $activationguid = '';
  private $subscriptionguid = '';
  private $accountid = 0;

  private $modules = array();

  private $minupdate = 0;
  private $maxupdate = 0;

  public function __construct($act)
  {
    global $environment;

    $select = "SELECT HEX(a.Guid) AS ActivationGuid, HEX(s.Guid) AS SubscriptionGuid, s.AccountId, ad.Name, ad.Password " .
              "FROM Activation a " .
              "LEFT OUTER JOIN Subscription s ON a.SubscriptionGuid=s.Guid " .
              "LEFT OUTER JOIN Account ac ON s.AccountId=ac.Id " .
              "LEFT OUTER JOIN ActivityDatabase ad ON ac.DatabaseId=ad.Id " .
              "WHERE (a.Guid=UNHEX('" . actmonGuid2Bin($act) . "')) AND (a.Deactivated IS NULL)";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (!empty($row))
    {
      $database = $row['Name'];
      $password = $row['Password'];

      if (isset($database) && isset($password))
      {
        // create database connection
        $dbCredentials = $environment->createDatabaseCredentials($database, $password);
        $this->createConnection($dbCredentials);

        if (isset($this->dbconn))
        {
          $this->activationguid =   $row['ActivationGuid'];
          $this->subscriptionguid = $row['SubscriptionGuid'];
          $this->accountid =        $row['AccountId'];

          if (!$this->guidExists($this->activationguid, 'Activation'))
          {
            $insert = "INSERT INTO Activation (Guid, SubscriptionGuid, AccountId) VALUES (" .
                      "UNHEX('" . $this->activationguid . "'), " .
                      "UNHEX('" . $this->subscriptionguid . "'), " .
                      $this->accountid . ")";
            $this->execute($insert);
          }
        }
      }
    }
  }

  private function processCpu($cputag)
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
    $row = $this->fetchRow($result);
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

  private function getUserId($user, $domain)
  {
    $domainid = $this->getDomainId($domain);

    $select = "SELECT Id FROM User WHERE (DomainId=" . $domainid . ") AND (Name='" . $user . "')";
    $result = $this->select($select);
    $row = $this->fetchRow($result);
    $this->freeResult($result);

    if (empty($row))
    {
      $insert = "INSERT INTO User (DomainId, Name) VALUES (" .
                $domainid . ", " .
                "'" . $user . "')";
      $this->execute($insert);
      $userid = $this->insertId();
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
    $row = $this->fetchRow($result);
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

  private function processDevice($devtag)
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
    $row = $this->fetchRow($result);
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
          $cpuid = $this->processCpu($node);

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

  private function processService($svctag)
  {
    $guid = actmonGuid2Bin($svctag->attributes['guid']);

    // check for existing service
    if (!$this->guidExists($guid, 'Service'))
    {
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
      $envid = $this->processEnvironment($env);

      $computerid = $this->getComputerId($computer, $domain);
      $versionserialized = 0; // TODO: obtain real serialized version
      $insert = "INSERT INTO Service (Guid, ActivationGuid, EnvironmentId, Version) VALUES (" .
                "UNHEX('" . $guid . "'), " .
                "UNHEX('" . $this->activationguid . "'), " .
                $envid . ", " .
                $versionserialized . ")";
      $this->execute($insert);
    }
  }

  private function updateBlock($blocktag, $entity)
  {
    $guid = actmonGuid2Bin($blocktag->attributes['guid']);

    $started = $blocktag->attributes['started'];
    $stopped = $blocktag->attributes['stopped'];

    $update = "UPDATE " . $entity . " SET Started='" . $started . "' " .
              "WHERE (Guid=UNHEX('" . $guid . "')) AND (Started>'" . $started . "')";
    if (!$this->execute($update))
    {
      $this->processed = false;
    }

    $update = "UPDATE " . $entity . " SET Stopped='" . $stopped . "' " .
              "WHERE (Guid=UNHEX('" . $guid . "')) AND (Stopped<'" . $stopped . "')";
    if (!$this->execute($update))
    {
      $this->processed = false;
    }
  }

  private function updateEventBlock($blocktag, $entity)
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

  private function processServiceBlock($blocktag)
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

  private function processSession($sessiontag)
  {
//    logDebug('Session tag');

    $guid = actmonGuid2Bin($sessiontag->attributes['guid']);

    // check for existing session
    if (!$this->guidExists($guid, 'Session'))
    {
      $serviceguid = actmonGuid2Bin($sessiontag->attributes['service']);
      $user =      $sessiontag->attributes['user'];
      $domain =    $sessiontag->attributes['domain'];
      $sessionid = $sessiontag->attributes['id'];

      $userid = $this->getUserId($user, $domain);

      $insert = "INSERT INTO Session (Guid, ServiceGuid, SessionId, UserId) VALUES (" .
                "UNHEX('" . $guid . "'), " .
                "UNHEX('" . $serviceguid . "'), " .
                $sessionid . ", " .
                $userid . ")";
      $this->execute($insert);
    }
  }
 
  private function processSessionBlock($blocktag)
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

  private function getPathHash($path)
  {
    $hash = sha1($path);

    // check if the hash exists
    $select = "SELECT HEX(Hash) FROM Path WHERE Hash=UNHEX('" . $hash . "')";
    logDebug2($select);
    $result = $this->select($select);
    $row = $this->fetchRow($result);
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

  private function processModule($moduletag)
  {
//    logDebug('Module tag');

    // obtain module path and description
    $result = true;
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
    $guid =    actmonGuid2Bin($moduletag->attributes['guid']);
    $size =    $moduletag->attributes['size'];
    $filever = $moduletag->attributes['filever'];
    $prodver = $moduletag->attributes['prodver'];
    $select = "SELECT Id FROM Module " .
              "WHERE (PathHash=UNHEX('" . $pathhash . "')) AND (Size=" . $size . ") AND " .
              "(ProductVersion='" . $prodver . "') AND (FileVersion='" . $filever . "')";
    logDebug2($select);
    $result = $this->select($select);
    if (!$result)
    {
      return false;
    }
    $row = $this->fetchRow($result);
    $this->freeResult($result);

    if (empty($row))
    {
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

    return $result;
  }

  private function processProcess($processtag)
  {
//    logDebug('Process tag');

    $guid = actmonGuid2Bin($processtag->attributes['guid']);

    // check for existing process
    if ($this->guidExists($guid, 'Process'))
    {
      $result = $this->updateEventBlock($processtag, 'Process');

      $update = "UPDATE Process SET Modified=1 WHERE Guid=UNHEX('" . $guid . "')";
      $this->execute($update);
    }
    else
    {
      $result = true;

      $serviceguid = actmonGuid2Bin(actmonGetArrayValue($processtag->attributes, 'service'));
      $sessionguid = actmonGuid2Bin(actmonGetArrayValue($processtag->attributes, 'session'));
      $module =      actmonGuid2Bin(actmonGetArrayValue($processtag->attributes, 'module'));

      $pid =        actmonGetArrayValue($processtag->attributes, 'id');
      $moduleerr =  actmonGetArrayValue($processtag->attributes, 'moderr');
      $startevent = actmonGetArrayValue($processtag->attributes, 'startevnt');
      $started =    actmonGetArrayValue($processtag->attributes, 'started');
      $stopevent =  actmonGetArrayValue($processtag->attributes, 'stopevnt');
      $stopped =    actmonGetArrayValue($processtag->attributes, 'stopped');

      $moduleid = empty($module) ? null : $this->modules[$module];

      // session GUID has to be provided as we receive processes with the window only
      if (empty($sessionguid))
      {
        logWarning("Process " . $guid . " has no session");
        $result = false;
      }

      $insert = "INSERT INTO Process (Guid, PID, ServiceGuid, ModuleId, ModuleError, SessionGuid, " .
                "StartEventId, Started, StopEventId, Stopped) VALUES (" .
                "UNHEX('" . $guid . "'), " .
                $pid . ", " .
                "UNHEX('" . $serviceguid . "'), " .
                sqlNull($moduleid) . ", " .
                sqlNull($moduleerr) . ", " .
                (empty($sessionguid) ? "NULL" : ("UNHEX('" . $sessionguid . "')")) . ", " .
                $startevent . ", " .
                "'" . $started . "', " .
                $stopevent . ", " .
                "'" . $stopped . "')";
      logDebug2($insert);
      if (!$this->execute($insert))
      {
        $result = false;
      }
    }
    return $result;
  }

  private function processWindow($wndtag)
  {
//    logDebug('Window tag');

    $guid = actmonGuid2Bin($wndtag->attributes['guid']);

    // check for existing window
    if ($this->guidExists($guid, 'Window'))
    {
      $result = $this->updateEventBlock($wndtag, 'Window');
    }
    else
    {
      $result = true;

      $processguid = actmonGuid2Bin($wndtag->attributes['process']);

      $hwnd =       $wndtag->attributes['hwnd'];
      $startevent = $wndtag->attributes['startevnt'];
      $started =    $wndtag->attributes['started'];
      $stopevent =  $wndtag->attributes['stopevnt'];
      $stopped =    $wndtag->attributes['stopped'];

      $insert = "INSERT INTO Window (Guid, HWND, ProcessGuid, StartEventId, Started, StopEventId, Stopped) VALUES (" .
                "UNHEX('" . $guid . "'), " .
                $hwnd . ", " .
                "UNHEX('" . $processguid . "'), " .
                $startevent . ", " .
                "'" . $started . "', " .
                $stopevent . ", " .
                "'" . $stopped . "')";
      logDebug2($insert);
      if (!$this->execute($insert))
      {
        $result = false;
      }
    }
    return $result;
  }

  private function processFocus($focustag)
  {
//    logDebug('Focus tag');

    $guid = actmonGuid2Bin($focustag->attributes['guid']);

    // check for existing focus
    if ($this->guidExists($guid, 'Focus'))
    {
      $this->updateBlock($focustag, 'Focus');
    }
    else
    {
      $windowguid = actmonGuid2Bin($focustag->attributes['window']);

      $started =    $focustag->attributes['started'];
      $stopped =    $focustag->attributes['stopped'];

      $insert = "INSERT INTO Focus (Guid, WindowGuid, Started, Stopped) VALUES (" .
                "UNHEX('" . $guid . "'), " .
                "UNHEX('" . $windowguid . "'), " .
                "'" . $started . "', " .
                "'" . $stopped . "')";
      $this->execute($insert);
    }
  }

  private function getUrlHash($url)
  {
    $hash = sha1($url);

    $category = urlCategorize($url);
    $sitehash = $this->getSiteHash($category);

    $insert = "INSERT INTO Url (Hash, String, SiteHash) VALUES (" .
              "UNHEX('" . $hash . "'), " .
              "'" . $this->escapeString($url) . "', " .
              "UNHEX('" . $sitehash . "')) " .
              "ON DUPLICATE KEY UPDATE SiteHash=VALUES(SiteHash)";
    $this->execute($insert);

    return $hash;
  }

  private function getCaptionHash($caption)
  {
    $hash = sha1($caption);

    // check if the hash exists
    $select = "SELECT HEX(Hash) AS Hash FROM Caption WHERE Hash=UNHEX('" . $hash . "')";
    logDebug2($select);
    $result = $this->select($select);
    $row = $this->fetchRow($result);
    $this->freeResult($result);

    // store the path when not exists
    if (empty($row))
    {
      $insert = "INSERT INTO Caption (Hash, Text) VALUES (" .
                "UNHEX('" . $hash . "'), " .
                "'" . $this->escapeString($caption) . "')";
      $this->execute($insert);
    }

    return $hash;
  }

  private function processWeb($webtag)
  {
    $this->beginTransaction();

    $guid = actmonGuid2Bin($webtag->attributes['guid']);

    // check for existing web info
    if ($this->guidExists($guid, 'WebInfo'))
    {
      $this->updateBlock($webtag, 'WebInfo');
    }
    else
    {
      $windowguid = actmonGuid2Bin($webtag->attributes['window']);

      for ($child = 0; $child < $webtag->childCount; $child++)
      {
        $node = $webtag->children[$child];
        switch (strtolower($node->name)) {

        case 'url':
          $url = $node->value;
          break;

        case 'title':
          $title = $node->value;
          break;

        default:
          logWarning("Unknown Web tag: " . $node->name);
          $this->processed = false;
          break;

        }
      }
      $urlhash = $this->getUrlHash($url);
      if (!empty($title))
      {
        $captionhash = $this->getCaptionHash($title);
      }

      $started = $webtag->attributes['started'];
      $stopped = $webtag->attributes['stopped'];

      $insert = "INSERT INTO WebInfo (Guid, WindowGuid, UrlHash, CaptionHash, Started, Stopped) VALUES (" .
                "UNHEX('" . $guid . "'), " .
                "UNHEX('" . $windowguid . "'), " .
                "UNHEX('" . $urlhash . "'), " .
                (empty($captionhash) ? "NULL" : ("UNHEX('" . $captionhash . "')")) . ", " .
                "'" . $started . "', " .
                "'" . $stopped . "')";
      $this->execute($insert);
    }

    $this->commitTransaction();
  }

  private function processCaption($captiontag)
  {
//    logDebug('Caption tag');

    $windowguid = actmonGuid2Bin($captiontag->attributes['window']);
    $timestamp = $captiontag->attributes['timestamp'];

    $captionhash = $this->getCaptionHash($captiontag->value);

    $insert = "INSERT INTO WindowCaption (WindowGuid, Timestamp, CaptionHash) VALUES (" .
              "UNHEX('" . $windowguid . "'), " .
              "'" . $timestamp . "', " .
              "UNHEX('" . $captionhash . "'))";
    $this->execute($insert);
  }

  private function processEvent($evnttag)
  {
    logWarning('Event tag - not yet implemented');

    // TODO: implement this

    return true;
  }

  public function processXml($root)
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

      case 'device':
        $this->processDevice($node);
        break;

      case 'service':
        $this->processService($node);
        break;

      case 'serviceblock':
        $this->processServiceBlock($node);
        break;
 
      case 'session':
        $this->processSession($node);
        break;

      case 'sessionblock':
        $this->processSessionBlock($node);
        break;

      case 'module':
        $tagresult = $this->processModule($node);
        break;

      case 'process':
        $tagresult = $this->processProcess($node);
        break;

      case 'window':
        $tagresult = $this->processWindow($node);
        break;

      case 'caption':
        $this->processCaption($node);
        break;

      case 'focus':
        $this->processFocus($node);
        break;

      case 'web':
        $this->processWeb($node);
        break;

      case 'event':
        $tagresult = $this->processEvent($node);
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

function processXml($activation, $xml)
{
  // parse received XML
  $parser = new xmlParser();
  if (!$parser->parse($xml))
  {
    return false;
  }
  $root = $parser->getRoot();

  // store parsed XML in the database
  $db = new xmlDatabase($activation);
  if (!$db->processXml($root))
  {
      return false;
  }

  return true;
}
?>
