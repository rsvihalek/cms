<?php
use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

include_once(__DIR__ . '/../thirdparties/phpmailer/src/Exception.php');
include_once(__DIR__ . '/../thirdparties/phpmailer/src/PHPMailer.php');
include_once(__DIR__ . '/../thirdparties/phpmailer/src/SMTP.php');

include_once(__DIR__ . '/base.php');
include_once(__DIR__ . '/../actmon.php');
include_once(__DIR__ . '/../version.php');

class HttpEnvironment extends Environment
{
  public function __construct()
  {
    $this->httpHost =      $_SERVER['HTTP_HOST'];
    $this->remoteAddr =    $_SERVER['REMOTE_ADDR'];
    $this->phpSelf =       $_SERVER['PHP_SELF'];
    $this->https =         empty($_SERVER['HTTPS']) ? false : true;
    $this->requestMethod = $_SERVER['REQUEST_METHOD'];
    $this->httpUserAgent = $_SERVER['HTTP_USER_AGENT'];
    $this->authUser =      $_SERVER['PHP_AUTH_USER'];
//    $this->allHeaders =    getallheaders();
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

  public function getQueryString()
  {
    return $_SERVER['QUERY_STRING'];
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
    $mailer = new PHPMailer();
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
    global $requestid;
    return $requestid;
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
}
?>
