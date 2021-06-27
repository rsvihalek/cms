<?php
/*
 *  Applications activities page
 *
 *  (c) Copyright 2019 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../chart.php');

class PageActivitiesApplications extends PageActivities
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['ActivitiesChartApps'] = '';

    $this->templateName = 'activities/applications.html.twig';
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

    $select = "SELECT m.Description AS Label, ROUND(SUM(au.Duration) / 1000) AS Count FROM UsageApplication au " .
              "LEFT OUTER JOIN Module m ON au.ModuleId=m.Id $where " .
              "GROUP BY au.UserId, Label " .
              "ORDER BY Count DESC";
    $chartapps = 'chart_apps';
    $result = $dbconn->select($select);

    $chartapps = [
      'draw' =>  chartPie($chartapps, $this->texts['ActivitiesChartApps'], $result, $width, $height),
      'place' => chartPlace($chartapps, $width, $height)
    ];

    $apps = [];
    $result = $dbconn->select($select);
    while ($row = $dbconn->fetchRow($result))
    {
      $description = $row['Label'];
      $duration =    $row['Count'];

      $app = [
        'description' => $description,
        'duration' =>    $duration
      ];
      array_push($apps, $app);
    }
    $dbconn->freeResult($result);

    // check account status when there are no application data
    if (count($apps) == 0)
    {
      $status = $this->getAccountStatus();
    }
    else
    {
      $status = AccountStatus::Ready;
    }

    $args['status'] =    $status;
    $args['chartapps'] = $chartapps;
    $args['apps'] =      $apps;
  }
}
$page = new PageActivitiesApplications();
?>