<?php
/*
 *  Applications activities page
 *
 *  (c) Copyright 2019 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../charts/ChartPie.php');
include_once(__DIR__ . '/page.php');

class PageActivitiesApplications extends PageActivities
{
  private $datasource = null;

  public function __construct()
  {
    parent::__construct();

    $this->templateName = 'activities/applications.html.twig';
  }

  private function chartApplications(): void
  {
    $dbconn = $this->dbconn;

    $where = $this->getFilterWhere();
    $select = "SELECT m.Description AS description, ROUND(SUM(au.Duration) / 1000) AS duration FROM UsageModule au " .
              "LEFT OUTER JOIN Module m ON au.ModuleId=m.Id $where " .
              "GROUP BY au.UserId, description " .
              "ORDER BY duration DESC";

    $this->datasource = new DataSource($dbconn, 'Applications');
    $this->datasource->setQuery($select, 'si');
    $this->addDataSource($this->datasource);

    $chart = new ChartPie('Applications');
    $chart->attachDataSource($this->datasource);
    $this->addChart($chart);
  }

  protected function generateActivitiesArgs(array &$args): void
  {
    // call parent implementation
    parent::generateActivitiesArgs($args);

    $this->chartApplications();

    // check account status when there are no application data
    $apps = $this->datasource->getRows();
    if (count($apps) == 0)
    {
      $status = $this->getAccountStatus();
    }
    else
    {
      $status = AccountStatus::Ready;

    }

    $args['status'] = $status;
    $args['apps'] =   $apps;
  }
}
$page = new PageActivitiesApplications();
?>