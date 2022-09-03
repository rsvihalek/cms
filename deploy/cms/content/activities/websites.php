<?php
/*
 *  Web sites activities page
 *
 *  (c) Copyright 2019 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../charts/ChartPie.php');
include_once(__DIR__ . '/page.php');

class PageActivitiesWebSites extends PageActivities
{
  public function __construct()
  {
    parent::__construct();

    $this->templateName = 'activities/websites.html.twig';
  }

  private function chartWebs(): void
  {
    $dbconn = $this->dbconn;

    $where = $this->getFilterWhere();
    $select = "SELECT s.Dns AS url, SUM(wsu.Duration) AS duration FROM UsageSite wsu " .
              "LEFT OUTER JOIN Site s ON wsu.SiteId=s.Id " .
              "$where " .
              "GROUP BY wsu.UserId, wsu.SiteId " .
              "ORDER BY duration DESC, url ASC";

    $this->datasource = new DataSource($dbconn, 'Webs');
    $this->datasource->setQuery($select, 'si');
    $this->addDataSource($this->datasource);

    $chart = new ChartPie('Webs');
    $chart->attachDataSource($this->datasource);
    $this->addChart($chart);
  }

  protected function generateActivitiesArgs(array &$args): void
  {
    // call parent implementation
    parent::generateActivitiesArgs($args);

    $this->chartWebs();

    // check account status when there are no application data
    $sites = $this->datasource->getRows();
    if (count($sites) == 0)
    {
      $status = $this->getAccountStatus();
    }
    else
    {
      $status = AccountStatus::Ready;
    }

    $args['status'] = $status;
    $args['sites'] =  $sites;
  }
}
$page = new PageActivitiesWebSites();
?>