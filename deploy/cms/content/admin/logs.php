<?php
/*
 *  Logs page
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminLogs extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();
  }

  protected function title(): string
  {
    // TODO: make the title localizable
    return 'Logy';
  }

  function handleAdminAction($action): bool
  {
    global $environment;

    if ($action == 'filter')
    {
      if (empty($_SESSION['logsorder']))
      {
        $environment->setSession('logsorder', 1);
      }
      $environment->setSession('logsdebug2',   $this->checkParam('debug2'));
      $environment->setSession('logsdebug',    $this->checkParam('debug'));
      $environment->setSession('logsinfo',     $this->checkParam('info'));
      $environment->setSession('logswarn',     $this->checkParam('warn'));
      $environment->setSession('logserror',    $this->checkParam('error'));
      $environment->setSession('logscritical', $this->checkParam('critical'));
      $environment->setSession('logspagesize', 50);

      return true;
    }

    parent::handleAdminAction($action);
  }

  protected function generateAdminBody(): string
  {
    global $environment;
    global $loglevel;

    // call parent implementation
    parent::generateAdminBody();
    
    // obtain filter settings from the session
    $order = $environment->getSession('logsorder');
    if (empty($order))
    {
      $environment->setSession('logsorder', 1);
      $environment->setSession('logsdebug2', 0);
      $environment->setSession('logsdebug', 0);
      $environment->setSession('logsinfo', 1);
      $environment->setSession('logswarn', 1);
      $environment->setSession('logserror', 1);
      $environment->setSession('logscritical', 1);
      $environment->setSession('logspagesize', 50);
  
      $order = $environment->getSession('logsorder');
    }
  
    $debug2 =   $environment->getSession('logsdebug2');
    $debug =    $environment->getSession('logsdebug');
    $info =     $environment->getSession('logsinfo');
    $warn =     $environment->getSession('logswarn');
    $error =    $environment->getSession('logserror');
    $critical = $environment->getSession('logscritical');
    $pagesize = $environment->getSession('logspagesize');
  
    $severities = [];
    array_push($severities, $this->severity(0, 'debug2',   $debug2));
    array_push($severities, $this->severity(1, 'debug',    $debug));
    array_push($severities, $this->severity(2, 'info',     $info));
    array_push($severities, $this->severity(3, 'warn',     $warn));
    array_push($severities, $this->severity(4, 'error',    $error));
    array_push($severities, $this->severity(5, 'critical', $critical));
  
    // generate WHERE claause
    $where = '';
    foreach($severities as $severity)
    {
      if ($severity['checked'])
      {
        if (strlen($where) == 0)
        {
          $where = 'Severity IN (';
        }
        else
        {
          $where .= ',';
        }
        $where .= $severity['id'];
      }
    }
    if (strlen($where) == 0)
    {
      $where = ' 1';
    }
    else
    {
      $where .= ')';
    }
  
  /*  $select = 'SELECT Script FROM Log GROUP BY Script ORDER BY Script ASC';
    $result = sqlSelect($select);
  
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      // obtain script data
      $script = $row['Script'];
  
      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);*/
  
    // obtain logs statistics
    $total = sqlSelectCount('SELECT COUNT(*) AS Count FROM SiteRequest');
//  $filtered = sqlSelectCount('SELECT COUNT(*) AS Count FROM Log WHERE ' . $where);

    $select = 'SELECT sr.Id, sr.Timestamp, s.Dns, sr.Resource, srs.Name AS Scheme, ua.Name AS UserAgent, ' .
              'ra.IpAddress, hm.Method, sr.ResponseStatus, sr.Referer ' .
              'FROM SiteRequest sr LEFT OUTER JOIN Site s ON sr.SiteId=s.Id ' .
              'LEFT OUTER JOIN HttpMethod hm ON sr.MethodId=hm.Id ' .
              'LEFT OUTER JOIN UserAgent ua ON sr.UserAgentId=ua.Id ' .
              'LEFT OUTER JOIN SiteRequestScheme srs ON sr.SchemeId=srs.Id ' .
              'LEFT OUTER JOIN RemoteAddr ra ON sr.RemoteAddrId=ra.Id ' .
              'WHERE sr.Id IN (SELECT RequestId FROM SiteRequestLog WHERE ' . $where . ') ' .
              'ORDER BY sr.Id DESC ' .
              'LIMIT ' . $pagesize;
    $result = sqlSelect($select);

    // do not log each query for the row
    $loglevel = 1;

    // generate table rows
    $requests = [];
    while ($row = sqlFetchRow($result))
    {
      // obtain row data
      $id =        $row['Id'];
      $timestamp = $row['Timestamp'];
      $scheme =    $row['Scheme'];
      $dns =       $row['Dns'];
      $resource =  $row['Resource'];
      $ipaddress = $row['IpAddress'];
      $method =    $row['Method'];
      $useragent = $row['UserAgent'];
      $referer =   $row['Referer'];
      $status =    $row['ResponseStatus'];

      $url = "$scheme://$dns" . $resource;

      $select = "SELECT Timestamp, Severity, Text AS Log FROM SiteRequestLog WHERE $where " . 
                "AND RequestId=$id";
      $logresult = sqlSelect($select);

      // generate table rows
      $logs = [];
      while ($logrow = sqlFetchRow($logresult))
      {
        // obtain row data
        $timestamp = $logrow['Timestamp'];
        $severity =  $logrow['Severity'];
        $logtext =   $logrow['Log'];

        $log = [
          'timestamp' => $timestamp,
          'severity' =>  $severity,
          'text' =>      $logtext
        ];
        array_push($logs, $log);
      }
      sqlFreeResult($logresult);

      $request = [
        'id' =>         $id,
        'timestamp' =>  $timestamp,
        'remoteaddr' => $ipaddress,
        'url' =>        $url,
        'scheme' =>     $scheme,
        'method' =>     $method,
        'dns' =>        $dns,
        'resource' =>   $resource,
        'useragent' =>  $useragent,
        'status' =>     $status,
        'referer' =>    $referer,
        'logs' =>       $logs,
      ];
      array_push($requests, $request);
    }
    sqlFreeResult($result);

    $args = [
      'total' =>      $total,
      'requests' =>   $requests,
      'severities' => $severities,
//      'filtered' => $filtered,
    ];
    return $this->renderTemplate('admin/logs.html.twig', $args);
  }

  private function checkParam($param): int
  {
    global $environment;

    $value = $environment->getParam($param);
    return empty($value) ? 0 : 1;
  }

  private function severity($id, $name, $checked)
  {
    $severity = [
      'id' =>      $id,
      'name' =>    $name,
      'checked' => $checked,
    ];
    return $severity;
  }
}
$page = new PageAdminLogs();
?>