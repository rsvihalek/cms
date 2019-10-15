<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../chart.php');

class frontendActivitiesWebSites extends frontendActivitiesPage
{
  protected function generateActivitiesBody()
  {
    global $account;

    $dbconn = $this->dbconn;

    // update application usage statistics for current account
    $dbconn->updateApplicationUsage($account['id']);

    $where = $this->getFilterWhere();

    $width = 500;
    $height = 400;

    $select = "SELECT s.Dns AS Label, SUM(wsu.Duration) AS Count FROM WebSiteUsage wsu " .
              "LEFT OUTER JOIN Site s ON wsu.SiteHash=s.Hash " .
              $where . " " .
              "GROUP BY wsu.UserId, wsu.SiteHash " .
              "ORDER BY Count DESC";
    $chartapps = 'chart_sites';
    $result = $dbconn->select($select);
    $drawchart = chartPie($chartapps, 'WebSiteUsage', $result, $width, $height);

    chartGenerate($drawchart);

/*    $select = "SELECT u.String AS Url, wi.Started, wi.Stopped FROM WebInfo wi " .
              "LEFT OUTER JOIN Window w ON wi.WindowGuid=w.Guid " .
              "LEFT OUTER JOIN Process p ON w.ProcessGuid=p.Guid " .
              "LEFT OUTER JOIN Service s ON p.ServiceGuid=s.Guid " .
              "LEFT OUTER JOIN Activation a ON s.ActivationGuid=a.Guid " .
              "LEFT OUTER JOIN Url u ON wi.UrlHash=u.Hash " .
              "WHERE a.AccountId=" . $account['id'] . " " .
              "ORDER BY Started DESC";
    $result = $dbconn->select($select);
    $row = $dbconn->fetchRow($result);
    while (!empty($row))
    {
      $url     = $row['Url'];
      $started = $row['Started'];
      $stopped = $row['Stopped'];

      echo($started . " " . $stopped . " ");
      echo("<a href='" . $url . "'>" . $url . "</a><br />\n");

      $row = $dbconn->fetchRow($result);
    }
    $dbconn->freeResult($result);*/

    echo(chartPlace($chartapps, $width, $height));

    $result = $dbconn->select($select);
    $row = $dbconn->fetchRow($result);
    while (!empty($row))
    {
      $site =     $row['Label'];
      $duration = $row['Count'];

      echo("<a target='_blank' href='http://" . $site . "'>" . $site . "</a> " . frontendDuration($duration) . "<br />\n");

      $row = $dbconn->fetchRow($result);
    }
    $dbconn->freeResult($result);
  }
}
$page = new frontendActivitiesWebSites();
?>
