<?php
include_once(__DIR__ . '/page.php');

function severity($value, $label, $name, $check)
{
  echo('      <input type="checkbox" id="' . $name . '" name="' . $name . '" value="1"');
  if ($check)
  {
    echo(' checked');

    $where = $GLOBALS['where'];
    if (strlen($where) == 0)
    {
      $where = 'Severity IN (';
    }
    else
    {
      $where = $where . ',';
    }
    $where = $where . $value;
    $GLOBALS['where'] = $where;
  }
  echo(" />\n");

  echo('      <label for="' . $name . '">' . $label . '</label>' . "\n");
}

class frontendAdminLogs extends frontendAdminPage
{
  function title()
  {
    return frontendText('Logs');
  }

  function handleAction($action)
  {
    if ($action == 'filter')
    {
      if (empty($_SESSION['logsorder']))
      {
        $_SESSION['logsorder'] = 1;
      }
      $_SESSION['logsdebug2'] = $_GET['debug2'];
      $_SESSION['logsdebug'] = $_GET['debug'];
      $_SESSION['logsinfo'] = $_GET['info'];
      $_SESSION['logswarn'] = $_GET['warn'];
      $_SESSION['logserror'] = $_GET['error'];
      $_SESSION['logscritical'] = $_GET['critical'];
      $_SESSION['logspagesize'] = 50;

      return;
    }

    parent::handleAction($action);
  }

  function generateAdminBody()
  {
    // call parent implementation
    parent::generateAdminBody();
    
    // obtain filter settings from the session
    $order = $_SESSION['logsorder'];
    if (empty($order))
    {
      $_SESSION['logsorder'] = 1;
      $_SESSION['logsdebug2'] = 0;
      $_SESSION['logsdebug'] = 0;
      $_SESSION['logsinfo'] = 1;
      $_SESSION['logswarn'] = 1;
      $_SESSION['logserror'] = 1;
      $_SESSION['logscritical'] = 1;
      $_SESSION['logspagesize'] = 50;
  
      $order = $_SESSION['logsorder'];
    }
  
    $debug2 = $_SESSION['logsdebug2'];
    $debug = $_SESSION['logsdebug'];
    $info = $_SESSION['logsinfo'];
    $warn = $_SESSION['logswarn'];
    $error = $_SESSION['logserror'];
    $critical = $_SESSION['logscritical'];
    $pagesize = $_SESSION['logspagesize'];
?>
  <form action="logs.php" method="get">
    <input type="hidden" id="action" name="action" value="filter" />
  
    <table>
      <tr><td>
  <?php
  
    // generate severity checkboxes
    $GLOBALS['where'] = '';
    severity(0, $GLOBALS['fe_LogDebug2'],      'debug2',   $debug2);
    severity(1, $GLOBALS['fe_LogDebug'],       'debug',    $debug);
    severity(2, $GLOBALS['fe_LogInformation'], 'info',     $info);
    severity(3, $GLOBALS['fe_LogWarning'],     'warn',     $warn);
    severity(4, $GLOBALS['fe_LogError'],       'error',    $error);
    severity(5, $GLOBALS['fe_LogCritical'],    'critical', $critical);
  
    // prepare where statement
    $where = $GLOBALS['where'];
    if (strlen($where) == 0)
    {
      $where = ' 1';
    }
    else
    {
      $where = $where . ')';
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
  ?>
      </td></tr>
  
      <tr><td>
        <input type="submit" value="<?php frontendEchoText('Filter'); ?>" />
      </td></tr>
    </table>
  
  </form>
  
  <?php echo($filtered); ?> filtered log records from <?php echo($total); ?> total.<br />
  
  <table>
  <?php
    // TODO: allow user to select type of logs view
    if (true)
    {
  ?>
  <tr>
  <!-- <th>Timestamp</th><th>Script</th><th>IP Address</th><th>Method</th> -->
  <!-- <th>Severity</th> -->
  <th>Log</th></tr>
  <?php
    $select = 'SELECT sr.Id, sr.Timestamp, s.Host, s.Path, sr.RemoteAddr, srm.Method, sr.Https, ua.Name AS UserAgent FROM ' .
              'SiteRequest sr LEFT OUTER JOIN Script s ON sr.ScriptId=s.Id ' .
              'LEFT OUTER JOIN HttpMethod hm ON sr.MethodId=hm.Id ' .
              'LEFT OUTER JOIN UserAgent ua ON sr.UserAgentId=ua.Id ' .
              'WHERE sr.Id IN (SELECT RequestId FROM SiteRequestLog WHERE ' . $where . ') ' .
              ' ORDER BY sr.Id DESC ' .
              'LIMIT ' . $pagesize;
    $result = sqlSelect($select);

    // do not log each query for the row
    $GLOBALS['loglevel'] = 1;

    // generate table rows
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      // obtain row data
      $reqid = $row['Id'];
      $timestamp = $row['Timestamp'];
      $host = $row['Host'];
      $path = $row['Path'];
      $remoteaddr = $row['RemoteAddr'];
      $method = $row['Method'];
      $https = $row['Https'];
      $useragent = $row['UserAgent'];

      $url = ($https ? "https://" : "http://") . $host . $path;
/*      echo("<tr>" .
            "<td>" . $timestamp . "</td>" .
            "<td>" . ($https ? "https://" : "http://") . $host . $path . "</td>" .
            "<td>" . $remoteaddr . "</td>" .
            "<td>" . $method . "</td><td>");*/

      $select = 'SELECT Severity, Text AS Log FROM ScriptRequestLog WHERE ' .
                $where . 
                ' AND RequestId=' . $reqid;
      $logresult = sqlSelect($select);

      // generate table rows
      $logs = '';
      $logrow = sqlFetchRow($logresult);
      while (!empty($logrow))
      {
        // obtain row data
        $severity = $logrow['Severity'];
        $log = $logrow['Log'];

        $logs .= htmlentities($log) . "<br />";

        $logrow = sqlFetchRow($logresult);
      }
      sqlFreeResult($logresult);

/*      echo("</td>" .
            "</tr>\n");*/
?>
<tr><td><table><tr>

<td><table>
<tr><td><table><tr>
<td><?php echo($timestamp); ?></td>
<td><?php echo($method); ?></td>
<td><a href="<?php echo($url); ?>"><?php echo($url); ?></a></td>
<td><?php echo($remoteaddr); ?></td>
</tr></table></td></tr>
<tr><td><?php echo($useragent); ?></td></tr>
<tr><td><?php echo($logs); ?></td></tr>
</table></td>

</tr></table></td></tr>
<?php
        $row = sqlFetchRow($result);
      }
      sqlFreeResult($result);
    }
    else
    {
?>
<tr><th>Timestamp</th><th>Script</th><th>IP Address</th><th>Severity</th><th>Log</th></tr>
<?php
      $select = 'SELECT Timestamp, Script, RemoteAddr, Severity, Text AS Log FROM Log ' .
                $where .
                ' ORDER BY Timestamp DESC';
      $result = sqlSelect($select);
  
      // generate table rows
      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        // obtain row data
        $timestamp = $row['Timestamp'];
        $script = $row['Script'];
        $remoteaddr = $row['RemoteAddr'];
        $severity = $row['Severity'];
        $log = $row['Log'];
  
        echo("<tr>" .
             "<td>" . $timestamp . "</td>" .
             "<td>" . $script . "</td>" .
             "<td>" . $remoteaddr . "</td>" .
             "<td>" . $severity . "</td>" .
             "<td>" . $log . "</td>" .
             "</tr>\n");
  
        $row = sqlFetchRow($result);
      }
  
      sqlFreeResult($result);
    }
?>
</table>
<?php
  }
}
$page = new frontendAdminLogs();
?>
