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
  public $Subject = '';
  public $Body = '';

  private $number = 0;

  public function __construct($number)
  {
    $this->number = $number;
  }

  public function SetFrom($email, $name=null)
  {
  }

  public function AddAddress($email, $name=null)
  {
  }

  public function AddBCC($email, $name=null)
  {
  }

  public function AddStringAttachment($attachment, $name)
  {
  }

  public function Send()
  {
    // TODO: dump mail content into the file
  }
}

class CmdLineEnvironment extends Environment
{
  protected $testPath =     '';
  protected $queryString =  array();
  protected $postData =     array();
  protected $cookies =      array();
  protected $uuids =        array();

  private $mailerCount = 0;

  public function __construct($args)
  {
    $this->httpHost =      'dev.activitymon.com';
    $this->remoteAddr =    '1.2.3.4';
    $this->phpSelf =       '/' . $_SERVER['PHP_SELF'];
    $this->https =         true;
    $this->requestMethod = 'GET';
    $this->httpUserAgent = 'cmdline';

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

    $this->testPath = $args['path'];
  }

  public function __destruct()
  {
    // dump generated headers to the file
    $headersFileName = $this->testPath . '\\headers.generated.txt';
    $headersFile = fopen($headersFileName, "w");

    $cookies = $this->getCookies();
    fwrite($headersFile, 'Set-Cookie: ' . $cookies);

    fclose($headersFile);
  }

  private function buildArray($args, $argName, & $mapArray)
  {
//    print(var_dump($args));
    if (array_key_exists($argName, $args))
    {
      $cmdLineArgs = $args[$argName];

      if (is_string($cmdLineArgs))
      {
        $pair = explode('=', $cmdLineArgs);
        $mapArray[$pair[0]] = $pair[1];
//        print($pair[0] . ' => ' . $mapArray[$pair[0]]);
      }
      else
      {
        $argsCount = count($cmdLineArgs);
        for ($index = 0; $index < $argsCount; ++$index)
        {
          $pair = explode('=', $cmdLineArgs[$index]);
          $mapArray[$pair[0]] = $pair[1];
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

    return '';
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
    return new CmdLineMailer(++$this->mailerCount);
  }

  public function getPathOnServer()
  {
    return 'ftp\development';
  }
}

// obtain command line arguments
$options = array(
  'path:',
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
