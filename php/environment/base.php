<?php
include_once(__DIR__ . '/../thirdparties/phpmailer/src/Exception.php');
include_once(__DIR__ . '/../thirdparties/phpmailer/src/PHPMailer.php');
include_once(__DIR__ . '/../thirdparties/phpmailer/src/SMTP.php');

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

include_once(__DIR__ . '/../sql.php');

class Environment
{
  protected $httpHost      = 'undefined.cz';
  protected $remoteAddr    = '0.0.0.0';
  protected $phpSelf       = '/unknown.php';
  protected $https         = 1;
  protected $requestMethod = '';
  protected $httpUserAgent = 'unknown';
  protected $authUser      = '';
//  protected $allHeaders    = array();

  public function getHttpHost()
  {
    return $this->httpHost;
  }

  public function getRemoteAddr()
  {
    return $this->remoteAddr;
  }

  public function getPhpSelf()
  {
    return $this->phpSelf;
  }

  public function isHttps()
  {
    return $this->https;
  }

  public function getRequestMethod()
  {
    return $this->requestMethod;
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
    exit($status);
  }

  public function createDatabaseCredentials($database, $password)
  {
    $dbCredentials = array(
      'host' =>     'localhost',
      'database' => $database,
      'password' => $password,
    );
    return $dbCredentials;
  }

  public function hasActivity()
  {
    return True;
  }

  public function storeOutput()
  {
    return True;
  }
}
?>
