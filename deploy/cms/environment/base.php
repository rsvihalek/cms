<?php
/*
 *  Environment base class
 *
 *  (c) Copyright 2019 - 2023, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

include_once(__DIR__ . '/../session.php');
include_once(__DIR__ . '/../sql.php');

class Environment
{
  protected $httpHost       = 'undefined.cz';
  protected $remoteAddr     = '0.0.0.0';
  protected $https          = true;
  protected $requestMethod  = '';
  protected $requestUri     = '';
  protected $httpReferer    = '';
  protected $httpUserAgent  = 'unknown';
  protected $authUser       = '';
  protected $pathBlobs      = __DIR__ . '/../../blobs/';
  protected $pathCacheTwig  = __DIR__ . '/../../cache/twig/';
  protected $pathCacheSites = __DIR__ . '/../../cache/sites/';
  protected $pathTemp       = __DIR__ . '/../../temp/';
  protected $pathBackup     = __DIR__ . '/../../backup/';
  protected $pathDump       = __DIR__ . '/../../dump/';

  protected $logLevel        = 2;
  protected $logLevelRequest = 2;

  public function __construct()
  {
  }

  public function getHttpHost(): string
  {
    return $this->httpHost;
  }

  public function getHttpReferer(): string
  {
    return empty($this->httpReferer) ? '' : $this->httpReferer;
  }

  public function getRemoteAddr(): string
  {
    return $this->remoteAddr;
  }

  public function isHttps()
  {
    return $this->https;
  }

  public function getRequestMethod()
  {
    return $this->requestMethod;
  }

  public function getRequestUri(): string
  {
    return $this->requestUri;
  }

  public function getHttpUserAgent()
  {
    return $this->httpUserAgent;
  }

  public function getAuthUser()
  {
    return $this->authUser;
  }

  public function setHttpHeader($header, $replace=null, $status=null)
  {
    header($header, $replace, $status);
  }

  public function exitScript($status)
  {
    throw new ExitException($status);
    //exit($status);
  }

  public function createDatabaseCredentials($database, $password)
  {
    $dbCredentials = [
      'host' =>     'localhost',
      'database' => $database,
      'password' => $password,
    ];
    return $dbCredentials;
  }

  public function hasActivity()
  {
    return True;
  }

  public function hasAccounting()
  {
    return sessionIsAdministrator();
  }

  public function storeOutput(): bool
  {
    return True;
  }

  public function getPathBlobs(): string
  {
    return $this->pathBlobs;
  }
  public function getBlobFileName(string $sha1): string
  {
    return $this->getPathBlobs() . strtolower($sha1) . ".bin";
  }

  public function getPathCacheTwig(): string
  {
    return $this->pathCacheTwig;
  }

  public function getPathCacheSites(): string
  {
    return $this->pathCacheSites;
  }

  public function getPathTemp(): string
  {
    return $this->pathTemp;
  }

  public function getPathBackup(): string
  {
    return $this->pathBackup;
  }

  public function getPathOutput(): string
  {
    return $this->pathDump . 'responses/';
  }

  public function getPathActivitiesSuccess(): string
  {
    return $this->pathDump . 'success/';
  }

  public function getPathActivitiesFailed(): string
  {
    return $this->pathDump . 'failed/';
  }

  public function getDatabasesToBackup(): array
  {
    global $dbcredentials;

    return [
      'actmon' => $this->createDatabaseCredentials($dbcredentials['database'], $dbcredentials['password'])
    ];
  }

  public function getDatabasesToSetup(): array
  {
    global $dbcredentials;

    return [
      'actmon' => $this->createDatabaseCredentials($dbcredentials['database'], $dbcredentials['password'])
    ];
  }

  public function getLogLevel(): int
  {
    return $this->logLevel;
  }
  public function setLogLevel($level): void
  {
    $this->logLevel = $level;
  }

  public function getLogLevelRequest(): int
  {
    return $this->logLevelRequest;
  }
  public function setLogLevelRequest($level): void
  {
    $this->logLevelRequest = $level;
  }

  public function getPhpVersion(): string
  {
    return phpversion();
  }
}
?>