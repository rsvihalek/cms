<?php
/*
 *  Cloud processing script
 *
 *  (c) Copyright 2019 - 2021, ActivityMon Software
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
  private $minupdate = 0;
  private $maxupdate = 0;

  public function __construct($act)
  {
    global $environment;

    $uuid = actmonGuid2Bin($act);
    $select = "SELECT HEX(a.Guid) AS ActivationGuid, HEX(s.Guid) AS SubscriptionGuid, s.AccountId, ad.Name, ad.Password " .
              "FROM Activation a LEFT OUTER JOIN Subscription s ON a.SubscriptionGuid=s.Guid " .
              "LEFT OUTER JOIN Account ac ON s.AccountId=ac.Id " .
              "LEFT OUTER JOIN ActivityDatabase ad ON ac.DatabaseId=ad.Id " .
              "WHERE (a.Guid=0x$uuid) AND (a.Deactivated IS NULL)";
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
          $this->activationuuid =   $row['ActivationGuid'];
          $this->subscriptionguid = $row['SubscriptionGuid'];
          $this->accountid =        $row['AccountId'];

          if (!$this->guidExists($this->activationuuid, 'Activation'))
          {
            $insert = "INSERT INTO Activation (Guid, SubscriptionGuid, AccountId) VALUES (" .
                      "UNHEX('" . $this->activationuuid . "'), " .
                      "UNHEX('" . $this->subscriptionguid . "'), " .
                      $this->accountid . ")";
            $this->execute($insert);
          }
        }
      }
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
                "StartEventId, Started, StopEventId, Stopped) " .
                "VALUES (0x$guid, $pid, 0x$serviceguid, " .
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

      $startevent = $wndtag->attributes['startevnt'];
      $started =    $wndtag->attributes['started'];
      $stopevent =  $wndtag->attributes['stopevnt'];
      $stopped =    $wndtag->attributes['stopped'];

      $insert = "INSERT INTO Window (Guid, ProcessGuid, StartEventId, Started, StopEventId, Stopped) VALUES (" .
                "UNHEX('" . $guid . "'), " .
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

  private function synchronizeFocus($focustag): void
  {
    $guid = actmonGuid2Bin($focustag->attributes['guid']);

    $started = $focustag->attributes['started'];
    $stopped = $focustag->attributes['stopped'];

  // check for existing focus
    // TODO: use INSERT INTO ON DUPLICATE statement
    if ($this->guidExists($guid, 'Focus'))
    {
      $this->updateBlock($focustag, 'Focus');
    }
    else
    {
      $windowuuid = actmonGuid2Bin($focustag->attributes['window']);

      $insert = "INSERT INTO Focus (Guid, WindowGuid, Started, Stopped) " .
                "VALUES (0x$guid, 0x$windowuuid, '$started', '$stopped')";
      $this->execute($insert);
    }
    
    // store date as needed to be recalculated
    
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
    $select = "SELECT HEX(Hash) AS Hash FROM Caption WHERE Hash=0x$hash";
    logDebug2($select);
    $result = $this->select($select);
    $row = $this->fetchAssoc($result);
    $this->freeResult($result);

    // store the path when not exists
    if (empty($row))
    {
      $escapedCaption = $this->escapeString($caption);
      $insert = "INSERT INTO Caption (Hash, Text) ".
                "VALUES (0x$hash, '$escapedCaption')";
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

  private function processCaption($captiontag): void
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
  if (!$db->isValid())
  {
    return false;
  }

  if (!$db->synchronizeXml($root))
  {
      return false;
  }

  return true;
}
?>
