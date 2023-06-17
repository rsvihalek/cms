<?php
/*
 *  Script base class
 *
 *  (c) Copyright 2020 - 2023, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/scriptoutput.php');

$dbcredentials = $environment->createDatabaseCredentials($dbcredentials['database'], $dbcredentials['password']);

class ExitException extends Exception
{
  private $httpStatus = 500;

  public function __construct($status)
  {
    parent::__construct();

    $this->httpStatus = $status;
  }

  public function getHttpStatus(): int
  {
    return $this->httpStatus;
  }
}

class RedirectException extends ExitException
{
  private $url = '';

  public function __construct(string $url, int $status = 303)
  {
    parent::__construct($status);

    $this->url = $url;
  }

  public function getUrl(): string
  {
    return $this->url;
  }
}

class HackerException extends ExitException
{
  public function __construct(int $status = 403)
  {
    parent::__construct($status);
  }
}

class Script extends ScriptOutput
{
  public function __construct()
  {
    parent::__construct();

    $this->start();
  }

  public function __destruct()
  {
    $this->stop();
  }

  private function start()
  {
    global $site;
    global $db;
    global $environment;
    global $request;

    // create database connection
    if (empty($db))
    {
      sqlConnect();
    }
  
    if (empty($site))
    {
      $site = [];
    }

    // obtain site DNS from the request host
    if (!array_key_exists('dns', $site))
    {
      $host = strtolower($environment->getHttpHost());
      if ($pos = strpos($host, ':'))
      {
        $host = substr($host, 0, $pos);
      }
      if (substr($host, 0, 4) == 'www.')
      {
        $host = substr($host, 4);
      }
      $site['dns'] = $host;
    }
  
    // obtain frontend site details
    if (!array_key_exists('id', $site))
    {
      $select = "SELECT s.Id, HEX(s.Hash) AS Hash, sf.Label, sf.DefaultLanguageId, sf.PageTemplate, sf.GoogleAnalyticsId " .
                "FROM SiteFrontend sf LEFT OUTER JOIN Site s ON sf.SiteId=s.Id " .
                "WHERE s.Dns='" . sqlEscapeString($site['dns']) . "'";
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);
  
      if (empty($row))
      {
        $host = $site['dns'];
        logCritical("Unknown site: $host");
        $environment->exitScript(500);
      }
      else
      {
        $site['id'] =           $row['Id'];
        $site['hash'] =         $row['Hash'];
        $site['label'] =        $row['Label'];
        $site['deflangid'] =    $row['DefaultLanguageId'];
        $site['pagetemplate'] = $row['PageTemplate'];
        $site['gaid'] =         $row['GoogleAnalyticsId'];
      }
    }
  
    if (empty($request))
    {
      $schemeid = $environment->isHttps() ? 1 : 0;
  
      // obtain method
      $method = $environment->getRequestMethod();
      switch ($method) {
      case 'GET':     $methodid = 3;    break;
      case 'POST':    $methodid = 1;    break;
      case 'HEAD':    $methodid = 2;    break;
      case 'PUT':     $methodid = 4;    break;
      case 'OPTIONS': $methodid = 5;    break;
      default:        $methodid = null; break;
      }
  
      // obtain id of the user-agent
      $useragent = $environment->getHttpUserAgent();
      if (!empty($useragent))
      {
        sqlBeginTransaction();

        $hash = sha1($useragent);
        $select = "SELECT Id, Bot FROM UserAgent WHERE HashSha1=0x$hash";
        $result = sqlSelect($select, sqlConnection());
  
        $row = sqlFetchRow($result);
        if (empty($row))
        {
          // TODO: send e-mail for new user agent?
          logInformation("New UserAgent found: $useragent");
  
          $useragentesc = sqlEscapeString($useragent);
          $insert = sprintf("INSERT INTO UserAgent (HashSha1, Name) " .
                            "VALUES (0x%s, '%s')",
                            $hash,
                            $useragentesc);
          sqlExecute($insert);
          $useragentid = sqlInsertId();
          $bot = 0;
        }
        else
        {
          $useragentid = $row['Id'];
          $bot =         $row['Bot'];
        }
        sqlFreeResult($result);

        sqlCommitTransaction();
      }

      // obtain request referer
      $referer = $environment->getHttpReferer();
  
      // create script request record
      $datetime = $environment->getCurrentDateTime();
      $remoteaddr = actmonRemoteAddrTransaction();
      $insert = sprintf("INSERT INTO SiteRequest (RemoteAddrId, MethodId, SchemeId, SiteId, Resource, UserAgentId, Post, " .
                        "Cookies, Referer, TimeStamp) " .
                        "VALUES(%d, %s, %d, %d, '%s', %d, %s, %s, %s, '%s')",
                        $remoteaddr['id'],
                        sqlNull($methodid),
                        $schemeid,
                        $site['id'],
                        sqlEscapeString($environment->getRequestUri()),
                        sqlNull($useragentid),
                        sqlNullString(sqlEscapeString($environment->getPostData())),
                        sqlNullString(sqlEscapeString($environment->getCookies())),
                        sqlNullString(sqlEscapeString($referer)),
                        $datetime->format('Y-m-d H:i:s'));
      sqlExecute($insert);
      $requestid = sqlInsertId();

      $request = [
        'id' =>           $requestid,
        'referer' =>      $referer,
        'bot' =>          $bot,
        'useragent' =>    $useragent,
        'remoteaddrid' => $remoteaddr['id']
      ];

      if ($remoteaddr['blacklisted'])
      {
        logWarning("IP address blacklisted: " . $remoteaddr['ipaddr']);
        $environment->exitScript(403);
      }

      if ($remoteaddr['banned'])
      {
        logWarning("IP address banned: " . $remoteaddr['ipaddr']);
        $environment->exitScript(403);
      }

      if (is_null($methodid) || ($methodid == 4))
      {
        logWarning("Unknown method: $method");
        $environment->exitScript(405);
      }
    }
  }

  private function stop()
  {
    sqlClose();
  }

  public function invoke()
  {
    global $environment;

    // obtain action and let the page to handle it
    // TODO: call lambda from some function name => lambda dictionary
    $action = $environment->getParam('action');
    if (!empty($action))
    {
      $this->handleAction($action);
    }
  }
};

function scriptProcess(): void
{
  global $environment;
  global $loglevel;
  global $request;
  global $script;

  $status = 500;
  $output = '';
  $headers = array();

  try {
    // create script object
    $script = scriptCreate();

    // invoke script processing
    $script->invoke();

    $output =  $script->getOutput();
    $status =  $script->getHttpStatus();
    $headers = $script->getHttpHeaders();
  }
  catch(HackerException $exception)
  {
    $status = $exception->getHttpStatus();

    $banneduntil = $environment->getCurrentDateTime();
    $banneduntil->add(DateInterval::createFromDateString('10 minute'));
    $update = sprintf("UPDATE RemoteAddr SET Hacker=1, BannedUntil='%s' " .
                      "WHERE Id=%d",
                      $banneduntil->format('Y-m-d H:i:s'),
                      $request['remoteaddrid']);
    sqlExecute($update);
  }
  catch(RedirectException $exception)
  {
    $status = $exception->getHttpStatus();
    $url = $exception->getUrl();
    logDebug("Redirect exception to URL: $url, status $status");

    $headers = [
      "Location: $url"
    ];
  }
  catch(ExitException $exception)
  {
    $status = $exception->getHttpStatus();
  }
  catch(Exception $exception)
  {
    logWarning($exception->getMessage());
  }
  // send script headers to the client
  foreach($headers as $index => $header)
  {
    $environment->setHttpHeader($header);
  }
  $environment->setHttpStatus($status);

  // send script's output to the client
  echo($output);

  $loglevel = 2;
  $update = sprintf("UPDATE SiteRequest SET ResponseStatus=%d " .
                    "WHERE Id=%d",
                    $status,
                    $request['id']);
  sqlExecute($update);

  // store script output if requested
  if ($environment->storeOutput())
  {
    // store the output into the file
    // TODO: obtain some usable file extensions
    $dumpFile = sprintf('%s%d.htm', $environment->getPathOutput(), $request['id']);
    $file = fopen($dumpFile, 'wb');
    fwrite($file, $output);
    fclose($file);
  }

  $script = null;
}
?>