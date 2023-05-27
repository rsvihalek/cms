<?php
/*
 *  Command line environment implementation
 *
 *  (c) Copyright 2019 - 2023, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/base.php');

// TODO: will be better to store this directly in the environment
$dbcredentials = array (
  'database' => 'test',
  'password' => 'actmontest',
);

class CmdLineMailer
{
  # these public members are accessed directly
  public $Subject = '';
  public $Body = '';

  private $number = 0;
  private $testPath = '';
  private $mailer = null;
  private $attachments = array();
//  private $fromAddress = array();
//  private $toAddresses = array();
//  private $bccAddresses = array();

  public function __construct($number, $testPath)
  {
    $this->number = $number;
    $this->testPath = $testPath;

    $this->mailer = new PHPMailer\PHPMailer\PHPMailer();
    $this->mailer->CharSet = 'UTF-8';
    $this->mailer->IsHTML(true);
  }

  public function SetFrom($email, $name='')
  {
    $this->mailer->SetFrom($email, $name);
  }

  public function AddAddress($email, $name='')
  {
    $this->mailer->AddAddress($email, $name);
  }

  public function AddBCC($email, $name='')
  {
    $this->mailer->AddBCC($email, $name);
  }

  public function AddStringAttachment($name, $attachment)
  {
    $this->attachments[$attachment] = $name;
  }

  private function DumpEml($outputFileName)
  {
    $this->mailer->PreSend();
    $email = $this->mailer->GetSentMIMEMessage();

    $outputFile = fopen($outputFileName, 'w');
    fwrite($outputFile, $email);
    fclose($outputFile);
  }

  public function Send()
  {
    $mailPath = $this->testPath . '/email-' . $this->number;

    $this->mailer->Subject = $this->Subject;
    $this->mailer->Body = $this->Body;

    $emailPath = $mailPath . '/body.generated.eml';
    $this->DumpEml($emailPath);

    // dump e-mail attachments
    foreach ($this->attachments as $name => $content)
    {
      $this->mailer->AddStringAttachment($content, $name);

      $attachmentPath = $mailPath . '/' . pathinfo($name, PATHINFO_FILENAME) . '.generated.' . pathinfo($name, PATHINFO_EXTENSION);
      $attachmentFile = fopen($attachmentPath, 'wb');
      fwrite($attachmentFile, $content);
      fclose($attachmentFile);
    }

    $emailPath = $mailPath . '/email.nocompare.generated.eml';
    $this->DumpEml($emailPath);
  }
}

class CmdLineEnvironment extends Environment
{
  protected $testPath =        '';
  protected $queryString =     [];
  protected $postData =        [];
  protected $session =         [];
  protected $files =           [];
  protected $cookies =         [];
  protected $uuids =           [];
  protected $currentDateTime = null;
  protected $responseHeaders = [];
  protected $responseStatus =  200;

  private $mailerCount = 0;

  public function __construct($args)
  {
    parent::__construct();

    $this->setLogLevel(0);
    $this->setLogLevelRequest(0);

    $this->httpReferer =   $args['referer'];
    $this->httpHost =      $args['host'];
    $this->remoteAddr =    $args['remoteaddr'];
    $this->phpSelf =       '/' . $_SERVER['PHP_SELF'];
    $this->https =         strcmp($args['scheme'], 'https') == 0;
    $this->requestMethod = $args['method'];
    $this->requestUri =    $args['requesturi'];
    $this->httpUserAgent = 'cmdline';
    $this->authUser =      array_key_exists('authuser', $args) ? $args['authuser'] : '';
    $this->testPath =      $args['path'];

    $this->buildArray($args, 'get', $this->queryString);
    $this->buildArray($args, 'post', $this->postData);
    $this->buildArray($args, 'cookie', $this->cookies);
    if (array_key_exists('uuid', $args))
    {
      if (is_string($args['uuid']))
      {
        $this->uuids[0] = $args['uuid'];
      }
      else
      {
        $this->uuids = $args['uuid'];
      }
    }

    if (array_key_exists('useragent', $args))
    {
      $this->httpUserAgent = $args['useragent'];
    }

    $this->buildArray($args, 'file', $this->files);
    $this->rebuildFiles();

    $this->currentDateTime = array_key_exists('curtime', $args) ?
      DateTime::createFromFormat("Y-m-d H:i:s", $args["curtime"]) :
      new DateTime();
  }

  public function __destruct()
  {
    // dump generated headers to the file
    $headersFileName = $this->testPath . '/headers.generated.txt';
    $headersFile = fopen($headersFileName, "w");

    fwrite($headersFile, $this->responseStatus . "\r\n");

    foreach($this->responseHeaders as $index => $header)
    {
      fwrite($headersFile, $header . "\r\n");
    }

    $cookies = $this->getCookies();
    if (!empty($cookies))
    {
      fwrite($headersFile, 'Set-Cookie: ' . $cookies . "\r\n");
    }

    fclose($headersFile);
  }

  private function nameValueToArray($value, & $array)
  {
    $pair = explode('=', $value);
    $name =  $pair[0];
    $value = $pair[1];

    if (array_key_exists($name, $array))
    {
      trigger_error('Duplicate value specified: ' . $name, E_USER_ERROR);
    }

    // check for file path
    if (substr($value, 0, 7) == "file://")
    {
      $filePath = substr($value, 7);

      $valueFile = fopen($filePath, "r");
      $value = fread($valueFile, filesize($filePath));
      fclose($valueFile);
    }

    $array[$name] = $value;
  }

  private function buildArray($args, $argName, & $mapArray)
  {
    if (array_key_exists($argName, $args))
    {
      $cmdLineArgs = $args[$argName];

      if (is_string($cmdLineArgs))
      {
        $this->nameValueToArray($cmdLineArgs, $mapArray);
      }
      else
      {
        $argsCount = count($cmdLineArgs);
        for ($index = 0; $index < $argsCount; ++$index)
        {
          $this->nameValueToArray($cmdLineArgs[$index], $mapArray);
        }
      }
    }
  }

  private function rebuildFiles(): void
  {
    $files = [];
    foreach($this->files as $tag => $fileName)
    {
      // create temporary file
      $filePath = $this->testPath . '/' . $fileName;
      $info = pathinfo($filePath);
      $tmpFilePath = ($info['dirname'] ? $info['dirname'] . DIRECTORY_SEPARATOR : '') . $info['filename'] . '.nocompare.generated.tmp';
      //logDebug($filePath . ' => ' . $tmpFilePath);
      copy($filePath, $tmpFilePath);

      $file = [
        'name' =>     $filePath,
        'size' =>     filesize($tmpFilePath),
        'tmp_name' => $tmpFilePath,
        'error' =>    UPLOAD_ERR_OK
      ];
      $files[$tag] = $file;
    }

    $this->files = $files;
  }

  public function getParam($param)
  {
    if (array_key_exists($param, $this->queryString))
    {
      return $this->queryString[$param];
    }
    if (array_key_exists($param, $this->postData))
    {
      return $this->postData[$param];
    }

    return null;
  }

  private function buildStringFromArray($array)
  {
    $str = '';
    foreach ($array as $name => $value)
    {
      if (!empty($str))
      {
        $str .= '&';
      }
      $str .= $name . '=' . urlencode($value);
    }
    return $str;
  }
  
/*  public function getQueryString()
  {
    return $this->buildStringFromArray($this->queryString);
  }*/

  public function getPostData()
  {
    return $this->buildStringFromArray($this->postData);
  }

  public function getCookies()
  {
    return $this->buildStringFromArray($this->cookies);
  }

  public function getCookie($cookie)
  {
    return array_key_exists($cookie, $this->cookies) ? $this->cookies[$cookie] : '';
  }

  public function setCookie($cookie, $value, $expires=0, $path='/')
  {
    // TODO: handle $expires/$path parameters
    $this->cookies[$cookie] = $value;
  }

  public function generateUuid()
  {
    if (count($this->uuids) == 0)
    {
      var_dump(debug_backtrace());
      trigger_error('No more UUID available', E_USER_ERROR);
    }

    for ($index = 0;; ++$index)
    {
      if (array_key_exists($index, $this->uuids))
      {
        $uuid = $this->uuids[$index];
        unset($this->uuids[$index]);
        return $uuid;
      }
    }
  }

  public function createMailer()
  {
    return new CmdLineMailer(++$this->mailerCount, $this->testPath);
  }

  public function getPathOnServer()
  {
    return 'ftp\development';
  }

  public function getCurrentDateTime()
  {
    return clone $this->currentDateTime;
  }

  public function getRequestId()
  {
    return 1;
  }

  public function setHttpStatus($status)
  {
    $this->responseStatus = $status;
  }

  public function setHttpHeader($header, $replace=null, $status=null)
  {
    parent::setHttpHeader($header, $replace, $status);

    // TODO: handle $replace variable
    $index = count($this->responseHeaders);
    $this->responseHeaders[$index] = $header;

    if (isset($status))
    {
      $this->responseStatus = $status;
    }
  }

  public function exitScript($status)
  {
    $this->responseStatus = $status;

    // call parent implementation
    parent::exitScript($status);
  }

  public function createDatabaseCredentials($database, $password)
  {
    // call parent implementaion
    $dbCredentials = parent::createDatabaseCredentials($database, $password);

    $dbCredentials['user'] = 'actmontest';
    return $dbCredentials;
  }

  public function getVersion()
  {
    $version['label'] =    'cmdline';
    $version['released'] = '2021-01-01';
    return $version;
  }

  public function getFiles()
  {
    return $this->files;
  }

  public function moveUploadedFile($uploadedFile, $destPath): void
  {
    rename($uploadedFile, $destPath);
  }

  public function getDbInfo(): string
  {
    return explode('-', mysqli_get_server_info(sqlConnection()))[0];
  }

  public function getDatabasesToBackup(): array
  {
    $databases = parent::getDatabasesToBackup();

    $databases['actmoncloud'] = $this->createDatabaseCredentials('testcloud', 'actmontest');

    return $databases;
  }

  public function getDatabasesToSetup(): array
  {
    $databases = parent::getDatabasesToBackup();

    $databases['actmoncloud'] = $this->createDatabaseCredentials('testcloud', 'actmontest');

    return $databases;
  }

  public function getSession($key): string
  {
    return array_key_exists($key, $this->session) ? $this->session[$key] : '';
  }

  public function setSession($key, $value): void
  {
    $this->session[$key] = $value;
  }

  public function getPhpVersion(): string
  {
    return '7.4.3';
  }
}

// obtain command line arguments
$options = array(
  'path:',
  'method:',
  'scheme:',
  'requesturi:',
  'curtime:',
  'authuser:',
  'useragent:',
  'referer:',
  'host:',
  'remoteaddr:',
  'get:',
  'post:',
  'file:',
  'cookie:',
  'uuid:',
);
$args = getopt(null, $options);

$testPath = $args['path'];
/*$environmentPath = $testPath . '/environment.php';
if (file_exists($environmentPath))
{
  include_once($environmentPath);
  $environment = new TestEnvironment($args);
}
else
{*/
  $environment = new CmdLineEnvironment($args);
//}
?>