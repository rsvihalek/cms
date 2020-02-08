<?php
include_once(__DIR__ . '/scriptoutput.php');

// initialize twig templating engine stuff
$loader = new \Twig\Loader\FilesystemLoader(__DIR__ . '/twig/templates');
$twig = new \Twig\Environment($loader, [
    'cache' => __DIR__ . '/twig/cache',
]);

$dbcredentials = $environment->createDatabaseCredentials($dbcredentials['database'], $dbcredentials['password']);

class Script extends ScriptOUtput
{
  public function __construct()
  {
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
    global $requestid;

    // create database connection
    if (empty($db))
    {
      sqlConnect();
    }
  
    if (empty($site))
    {
      $host = strtolower($environment->getHttpHost());
      if (substr($host, 0, 4) == 'www.')
      {
        $host = substr($host, 4);
      }
  
      $select = "SELECT HEX(s.Hash) AS Hash, sf.Label, sf.GoogleAnalyticsId FROM SiteFrontend sf " .
                "LEFT OUTER JOIN Site s ON sf.SiteHash=s.Hash " .
                "WHERE s.Dns='" . sqlEscapeString($host) . "'";
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);
  
      if (empty($row))
      {
        logCritical("Unknown site: " . $host);
//      $insert = "INSERT INTO ";
        $environment->exitScript(500);
      }
      else
      {
        $site['id'] =    $row['Hash'];
        $site['label'] = $row['Label'];
        $site['gaid'] =  $row['GoogleAnalyticsId'];
      }
    }
  
    if (empty($requestid))
    {
      $schemeid = $environment->isHttps() ? 1 : 0;
  
      // obtain method
      $method = $environment->getRequestMethod();
      switch ($method) {
      case 'GET':  $methodid = 0; break;
      case 'POST': $methodid = 1; break;
      case 'PUT':  $methodid = 2; break;
      }
  
      // obtain id of the user-agent
      $useragent = $environment->getHttpUserAgent();
      if (!empty($useragent))
      {
        $useragentesc = sqlEscapeString($useragent);
        $select = "SELECT Id, Bot FROM UserAgent WHERE Name='" . $useragentesc . "'";
        $result = sqlSelect($select, sqlConnection());
  
        $row = sqlFetchRow($result);
        if (empty($row))
        {
          // TODO: send e-mail for new user agent?
          logInformation('New UserAgent found: ' . $useragent);
  
          $insert = "INSERT INTO UserAgent (Name) VALUES ('" . $useragentesc . "')";
          sqlExecute($insert);
          $useragentid = sqlInsertId();
          $bot = 0;
        }
        else
        {
          $useragentid = $row['Id'];
          $bot = $row['Bot'];
        }
        sqlFreeResult($result);
      }
  
      // create script request record
      $insert = "INSERT INTO SiteRequest (RemoteAddrId, MethodId, SchemeId, SiteHash, Resource, UserAgentId, QueryString, Post, " .
                "Cookies) VALUES(" .
                actmonRemoteAddrId() . ", " .
                $methodid . ", " .
                $schemeid . ", " .
                "UNHEX('" . $site['id'] . "'), " .
                "'" . $environment->getPhpSelf() . "', " .
                sqlNull($useragentid) . ", " .
                sqlNullString($environment->getQueryString()) . ", " .
                sqlNullString(sqlEscapeString($environment->getPostData())) . ", " .
                sqlNullString(sqlEscapeString($environment->getCookies())) . ")";
      mysqli_query(sqlConnection(), $insert);
//    sqlExecute($insert);
  
      $requestid = sqlInsertId();
      $GLOBALS['requestbot'] = $bot;
    }
  }

  private function stop()
  {
    sqlClose();
  }
};

function scriptProcess()
{
  global $environment;
  global $requestid; // TODO: this should be probably taken from script object

  // create script object
  $script = scriptCreate();

  $status = 500;
  $output = '';

  try {
    // obtain action and let the page to handle it
    $action = $environment->getParam('action');
    if (!empty($action))
    {
      $script->handleAction($action);
    }

    // invoke script processing
    $script->invoke();

    $output = $script->getOutput();
    $status = $script->getStatus();
  }
  catch(Exception $exception)
  {
  }

  // send script's output to the client
  $environment->setHttpStatus($status);
  // TODO: send script's header to the client
  echo($output);

  // store script output if requested
  if ($environment->storeOutput())
  {
    $sql = 'INSERT INTO SiteRequestOutput(RequestId, Status, Output) VALUES (' .
           $requestid . ', ' .
           $status . ', ' .
           '"' . sqlEscapeString($output) . '")';
    sqlExecute($sql);
  }

  $script = null;
}
?>
