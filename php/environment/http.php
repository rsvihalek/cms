<?php
use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

include_once(__DIR__ . '/../thirdparties/phpmailer/src/Exception.php');
include_once(__DIR__ . '/../thirdparties/phpmailer/src/PHPMailer.php');
include_once(__DIR__ . '/../thirdparties/phpmailer/src/SMTP.php');

include_once(__DIR__ . '/base.php');
include_once(__DIR__ . '/../actmon.php');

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

  public function generateUuid()
  {
    return actmonGenerateGuid();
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
}

$environment = new HttpEnvironment;
?>
