<?php
/*
 *  Web sites activities page
 *
 *  (c) Copyright 2019 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../chart.php');

class PageActivitiesWebSites extends PageActivities
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['ActivitiesChartSites'] = '';

    $this->templateName = 'activities/websites.html.twig';
  }

  protected function generateActivitiesArgs(array &$args): void
  {
    global $account;

    // update application usage statistics for current account
    $dbconn = $this->dbconn;
    //$dbconn->updateApplicationUsage($account['id']);

    // call parent implementation
    parent::generateActivitiesArgs($args);

    $where = $this->getFilterWhere();

    $width = 500;
    $height = 400;

    $select = "SELECT s.Dns AS Label, SUM(wsu.Duration) AS Count FROM UsageSite wsu " .
              "LEFT OUTER JOIN Site s ON wsu.SiteId=s.Id " .
              "$where " .
              "GROUP BY wsu.UserId, wsu.SiteId " .
              "ORDER BY Count DESC, Label ASC";
    $chartapps = 'chart_sites';
    $result = $dbconn->select($select);

    $chartsites = [
      'draw' =>  chartPie($chartapps, $this->texts['ActivitiesChartSites'], $result, $width, $height),
      'place' => chartPlace($chartapps, $width, $height)
    ];

    $sites = [];
    $result = $dbconn->select($select);
    while ($row = $dbconn->fetchRow($result))
    {
      $url =     $row['Label'];
      $duration = $row['Count'];

      $site = [
        'url' =>      $url,
        'duration' => $duration
      ];
      array_push($sites, $site);
    }
    $dbconn->freeResult($result);

    // check account status when there are no application data
    if (count($sites) == 0)
    {
      $status = $this->getAccountStatus();
    }
    else
    {
      $status = AccountStatus::Ready;
    }

    $args['status'] =     $status;
    $args['chartsites'] = $chartsites;
    $args['sites'] =      $sites;
  }
}
$page = new PageActivitiesWebSites();
?>