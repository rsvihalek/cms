<?php
/*
 *  HTTP environment base class
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/base.php');
include_once(__DIR__ . '/../actmon.php');
include_once(__DIR__ . '/../version.php');

class HttpEnvironment extends Environment
{
  public function __construct()
  {
    parent::__construct();

    $this->httpHost =      $_SERVER['HTTP_HOST'];
    $this->remoteAddr =    $_SERVER['REMOTE_ADDR'];
    $this->phpSelf =       $_SERVER['PHP_SELF'];
    $this->https =         empty($_SERVER['HTTPS']) ? false : true;
    $this->requestMethod = $_SERVER['REQUEST_METHOD'];
    $this->requestUri =    $_SERVER['REQUEST_URI'];
    $this->httpReferer =   $_SERVER['HTTP_REFERER'];
    $this->httpUserAgent = $_SERVER['HTTP_USER_AGENT'];
    $this->authUser =      $_SERVER['PHP_AUTH_USER'];
  }

  public function getParam($param)
  {
    $value = $_GET[$param];
    if (!isset($value))
    {
      $value = $_POST[$param];
    }
    return $value;
  }

  public function getPostData()
  {
    return file_get_contents("php://input");
  }

  public function getCookies()
  {
    return getallheaders()['Cookie'];
  }

  public function getCookie($cookie)
  {
    return $_COOKIE[$cookie];
  }

  public function setCookie($cookie, $value, $expires=0, $path='/')
  {
    setcookie($cookie, $value, $expires, $path);
  }

  public function setHttpStatus($status)
  {
    http_response_code($status);
  }

  public function generateUuid()
  {
    return actmonGenerateUuid();
  }

  public function createMailer()
  {
    $mailer = new PHPMailer\PHPMailer\PHPMailer();
    $mailer->CharSet = 'UTF-8';
    $mailer->IsHTML(true);
    return $mailer;
  }

  public function getPathOnServer()
  {
    return __DIR__;
  }

  public function getCurrentDateTime()
  {
    return new DateTime();
  }

  public function getRequestId()
  {
    global $request;
    return $request['id'];
  }

  public function createDatabaseCredentials($database, $password)
  {
    // call parent implementaion
    $dbCredentials = parent::createDatabaseCredentials($database, $password);

    $dbCredentials['user'] = $database;
    return $dbCredentials;
  }

  public function getVersion()
  {
    global $version;
    return $version;
  }

  public function getFiles()
  {
    return $_FILES;
  }

  public function moveUploadedFile($uploadedFile, $destPath): void
  {
    move_uploaded_file($uploadedFile, $destPath);
  }

  public function getDbInfo(): string
  {
    return mysqli_get_server_info(sqlConnection());
  }

  public function getDatabasesToBackup(): array
  {
    $databases = parent::getDatabasesToBackup();

    $databases['actmonmantis'] = $this->createDatabaseCredentials('actmonmantis', 'Klkoj082&kjh');
    $databases['actmoncloud'] =  $this->createDatabaseCredentials('actmoncloud001', 'GRnip3Mq*sozRl81');

    return $databases;
  }

  public function getSession($key): string
  {
    return isset($_SESSION[$key]) ? $_SESSION[$key] : '';
  }

  public function setSession($key, $value): void
  {
    $_SESSION[$key] = $value;
  }
}
?>
