<?php
include_once(__DIR__ . '/base.php');

// TODO: will be better to store this directly in the environment
$dbcredentials = array (
  'host'     => 'localhost',
  'user'     => 'actmontest',
  'password' => 'actmontest',
  'database' => 'test',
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
    $mailPath = $this->testPath . '\\email-' . $this->number;

    $this->mailer->Subject = $this->Subject;
    $this->mailer->Body = $this->Body;

    $emailPath = $mailPath . '\\body.generated.eml';
    $this->DumpEml($emailPath);

    // dump e-mail attachments
    foreach ($this->attachments as $name => $content)
    {
      $this->mailer->AddStringAttachment($content, $name);

      $attachmentPath = $mailPath . '\\' . pathinfo($name, PATHINFO_FILENAME) . '.generated.' . pathinfo($name, PATHINFO_EXTENSION);
      $attachmentFile = fopen($attachmentPath, 'wb');
      fwrite($attachmentFile, $content);
      fclose($attachmentFile);
    }

    $emailPath = $mailPath . '\\email.nocompare.generated.eml';
    $this->DumpEml($emailPath);
  }
}

class CmdLineEnvironment extends Environment
{
  protected $testPath =        '';
  protected $queryString =     array();
  protected $postData =        array();
  protected $cookies =         array();
  protected $uuids =           array();
  protected $currentDateTime = null;
  protected $responseHeaders = array();
  protected $responseStatus =  200;

  private $mailerCount = 0;

  public function __construct($args)
  {
    $this->httpHost =      'dev.activitymon.com';
    $this->remoteAddr =    '1.2.3.4';
    $this->phpSelf =       '/' . $_SERVER['PHP_SELF'];
    $this->https =         true;
    $this->requestMethod = 'GET';
    $this->httpUserAgent = 'cmdline';
    $this->authUser =      array_key_exists('authuser', $args) ? $args['authuser'] : '';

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

    $this->currentDateTime = array_key_exists('curtime', $args) ?
      DateTime::createFromFormat("Y-m-d H:i:s", $args["curtime"]) :
      new DateTime();

    $this->testPath = $args['path'];
  }

  public function __destruct()
  {
    // dump generated headers to the file
    $headersFileName = $this->testPath . '\\headers.generated.txt';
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

  private function buildArray($args, $argName, & $mapArray)
  {
    if (array_key_exists($argName, $args))
    {
      $cmdLineArgs = $args[$argName];

      if (is_string($cmdLineArgs))
      {
        $pair = explode('=', $cmdLineArgs);
        $mapArray[$pair[0]] = $pair[1];
      }
      else
      {
        $argsCount = count($cmdLineArgs);
        for ($index = 0; $index < $argsCount; ++$index)
        {
          $pair = explode('=', $cmdLineArgs[$index]);
          $name = $pair[0];
          $value = $pair[1];

          if (array_key_exists($name, $mapArray))
          {
            trigger_error('Duplicate value specified: ' . $name, E_USER_ERROR);
          }
          $mapArray[$name] = $value;
        }
      }
    }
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
  
  public function getQueryString()
  {
    return $this->buildStringFromArray($this->queryString);
  }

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
    return $this->currentDateTime;
  }

  public function getRequestId()
  {
    return 1;
  }

  public function setHeader($header)
  {
    parent::setHeader($header);

    $index = count($this->responseHeaders);
    $this->responseHeaders[$index] = $header;
  }

  public function exit($status)
  {
    $this->responseStatus = $status;

    // call parent implementation
    parent::exit($status);
  }
}

// obtain command line arguments
$options = array(
  'path:',
  'curtime:',
  'authuser:',
  'useragent:',
  'get:',
  'post:',
  'cookie:',
  'uuid:',
);
$args = getopt(null, $options);

$testPath = $args['path'];
$environmentPath = $testPath . '/environment.php';
if (file_exists($environmentPath))
{
  include_once($environmentPath);
  $environment = new TestEnvironment($args);
}
else
{
  $environment = new CmdLineEnvironment($args);
}
?>
