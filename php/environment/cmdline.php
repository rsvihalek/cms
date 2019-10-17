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
//  private $fromAddress = array();
//  private $toAddresses = array();
//  private $bccAddresses = array();
//  private $attachments = array();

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
//    $this->fromAddress[$email] = $name;
  }

  public function AddAddress($email, $name='')
  {
    $this->mailer->AddAddress($email, $name);
//    $this->toAddresses[$email] = $name;
  }

  public function AddBCC($email, $name='')
  {
    $this->mailer->AddBCC($email, $name);
//    $this->bccAddresses[$email] = $name;
  }

  public function AddStringAttachment($name, $attachment)
  {
    $this->mailer->AddStringAttachment($name, $attachment);
//    $this->attachments[$attachment] = $name;
  }

/*  private function DumpAddresses($file, $label, $addresses)
  {
    $output = $label . ":\n";
    foreach ($addresses as $address => $name)
    {
      if (empty($name))
      {
        $output .= $address;
      }
      else
      {
        $output .= $name . ' <' . $address . '>';
      }
      $output .= "\n";
    }
    $output .= "\n";

    fwrite($file, $output);
  }*/

  public function Send()
  {
    $this->mailer->Subject = $this->Subject;
    $this->mailer->Body = $this->Body;
    
    $this->mailer->PreSend();
    $email = $this->mailer->GetSentMIMEMessage();

    $emailPath = $this->testPath . '\\email-' . $this->number . '.generated.eml';
    $emailFile = fopen($emailPath, 'w');
    fwrite($emailFile, $email);
    fclose($emailFile);
/*    $mailPath = $this->testPath . '\\email-' . $this->number;

    // dump mail header
    $headerPath = $mailPath . '\\header.generated.txt';
    $headerFile = fopen($headerPath, 'w');
    $this->DumpAddresses($headerFile, 'From', $this->fromAddress);
    $this->DumpAddresses($headerFile, 'To', $this->toAddresses);
    $this->DumpAddresses($headerFile, 'Bcc', $this->bccAddresses);
    fwrite($headerFile, "Subject:\n" . $this->Subject);
    fclose($headerFile);

    // dump mail content into the file
    $bodyPath = $mailPath . '\\body.generated.htm';
    $bodyFile = fopen($bodyPath, 'w');
    fwrite($bodyFile, $this->Body);
    fclose($bodyFile);

    // dump e-mail attachments
    foreach ($this->attachments as $name => $content)
    {
      $attachmentPath = $mailPath . '\\' . pathinfo($name, PATHINFO_FILENAME) . '.generated.' . pathinfo($name, PATHINFO_EXTENSION);
      $attachmentFile = fopen($attachmentPath, 'wb');
      fwrite($attachmentFile, $content);
      fclose($attachmentFile);
    }*/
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
    return new CmdLineMailer(++$this->mailerCount, $this->testPath);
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
