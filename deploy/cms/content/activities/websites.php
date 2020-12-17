<?php
/*
 *  Web sites page
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../chart.php');

class frontendActivitiesWebSites extends frontendActivitiesPage
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['ActivitiesChartSites'] = '';
  }

  protected function generateActivitiesBody(): string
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

    $chartsites = [
      'draw' =>  chartPie($chartapps, $this->texts['ActivitiesChartSites'], $result, $width, $height),
      'place' => chartPlace($chartapps, $width, $height)
    ];

    $sites = [];
    $result = $dbconn->select($select);
    $row = $dbconn->fetchRow($result);
    while (!empty($row))
    {
      $url =     $row['Label'];
      $duration = $row['Count'];

      $site = [
        'url' =>      $url,
        'duration' => $duration
      ];
      array_push($sites, $site);

      $row = $dbconn->fetchRow($result);
    }
    $dbconn->freeResult($result);

    $args = [
      'chartsites' => $chartsites,
      'sites' =>      $sites
    ];
    return $this->renderTemplate('activities/websites.html.twig', $args);
  }
}
$page = new frontendActivitiesWebSites();
?>
