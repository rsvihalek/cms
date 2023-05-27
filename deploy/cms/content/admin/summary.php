<?php
/*
 *  Administration summary page
 *
 *  (c) Copyright 2019 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../charts/ChartArea.php');
include_once(__DIR__ . '/../../charts/ChartPie.php');
include_once(__DIR__ . '/page.php');

class PageAdminSummary extends PageAdmin
{
  private $dbconn = null;
  private $monthAgo = null;
  private $monthAgoString = '';

  public function __construct ()
  {
    global $environment;

    // call parent implementation
    parent::__construct();

    $this->dbconn = new dbconn(sqlConnection());

    // create 1 month ago string
    $currentDateTime = $environment->getCurrentDateTime();
    $this->monthAgo = clone $currentDateTime;
    $this->monthAgo->sub(DateInterval::createFromDateString('1 month'));
    $this->monthAgoString = $this->monthAgo->format('Y-m-d');

    $this->chartOsVersions();
    $this->chartAppVersions();

    $this->chartUpdateRequests();
    $this->chartSiteRequests();
  }

  private function chartOsVersions(): void
  {
    $select = "SELECT osv.Label AS Label, COUNT(*) AS Count " .
              "FROM UpdateRequest ur LEFT OUTER JOIN OSVersion osv ON ur.OSVersionId=osv.Id " .
              "WHERE DATE(ur.Timestamp)>='$this->monthAgoString' " .
              "GROUP BY ur.OSVersionId " .
              "ORDER BY osv.Major DESC, osv.Minor DESC, osv.RoleId ASC, osv.Build DESC, osv.ArchitectureId DESC";

    $data = new DataSource($this->dbconn, 'OsVersions');
    $data->setQuery($select, 'si');
    $this->addDataSource($data);

    $chart = new ChartPie('OsVersions');
    $chart->attachDataSource($data);
    $this->addChart($chart);
  }

  private function chartAppVersions(): void
  {
    $select = "SELECT sv.Label AS Label, COUNT(*) AS Count " .
              "FROM UpdateRequest ur LEFT OUTER JOIN SetupVersion sv ON ur.AppVersionId=sv.Id " .
              "WHERE DATE(ur.Timestamp)>='$this->monthAgoString' " .
              "GROUP BY sv.Label " .
              "ORDER BY sv.Label DESC";

    $data = new DataSource($this->dbconn, 'AppVersions');
    $data->setQuery($select, 'si');
    $this->addDataSource($data);

    $chart = new ChartPie('AppVersions');
    $chart->attachDataSource($data);
    $this->addChart($chart);
  }

  private function chartUpdateRequests(): void
  {
    $select = "SELECT DATE(ur.Timestamp) AS Date, COUNT(*) AS Count " .
              "FROM UpdateRequest ur " .
              "WHERE DATE(ur.Timestamp)>='$this->monthAgoString' " .
              "GROUP BY DATE(ur.Timestamp) " .
              "ORDER BY DATE(ur.Timestamp) ASC";

    $data = new DataSource($this->dbconn, 'UpdateRequests');
    $data->setQuery($select, 'di');
    $this->addDataSource($data);

    $chart = new ChartArea('UpdateRequests');
    $chart->attachDataSource($data);
    $this->addChart($chart);
  }

  private function chartSiteRequests(): void
  {
    $select = "SELECT Date, SUM(IF(sr.ResponseCategory=2, 1, 0)) AS Status200, " .
              "SUM(IF(sr.ResponseCategory=3, 1, 0)) AS Status300, " .
              "SUM(IF(sr.ResponseCategory=4, 1, 0)) AS Status400, " .
              "SUM(IF(sr.ResponseCategory=5, 1, 0)) AS Status500 " .
              "FROM (SELECT DATE(Timestamp) AS Date, CAST(ResponseStatus/100 AS INT) AS ResponseCategory FROM SiteRequest WHERE DATE(Timestamp)>='$this->monthAgoString') sr " .
              "GROUP BY Date " .
              "ORDER BY Date ASC";

    $data = new DataSource($this->dbconn, 'SiteRequests');
    $data->setQuery($select, 'diiii');
    $this->addDataSource($data);

    $chart = new ChartArea('SiteRequests');
    $chart->attachDataSource($data);
    $this->addChart($chart);
  }

  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'cleancache')
    {
      actmonCleanupCacheTwig();
      actmonCleanupCacheSites();
      // TODO: show notification on the page
  
      return true;
    }

    return parent::handleAdminAction($action);
  }
    
  protected function generateAdminBody(): string
  {
    global $dbcredentials;
    global $environment;

/*    $select = "SELECT up.Name AS Label, COUNT(*) AS Count FROM ".
              "UpdateRequest ur LEFT OUTER JOIN SetupRelease url ON ur.SetupReleaseId=url.Id " .
              "LEFT OUTER JOIN SetupProduct up ON url.SetupProductId=up.Id " .
              "GROUP BY up.Name";
    $chartproduct = 'chart_product';
    $drawchart .= chartPie($chartproduct, 'Products', $select, $width, $height);

    $select = "SELECT l.Name AS Label, COUNT(*) AS Count FROM " .
              "UpdateRequest ur LEFT OUTER JOIN SetupRelease url ON ur.SetupReleaseId=url.Id " .
              "LEFT OUTER JOIN Language l ON url.LanguageId=l.Id " .
              "GROUP BY l.Id";
    $chartlang = 'chart_lang';
    $drawchart .= chartPie($chartlang, 'Languages', $select, $width, $height);*/

    $version = $environment->getVersion();
    $info = [
      'database' =>   $dbcredentials['database'],
      'serverpath' => $environment->getPathOnServer(),
      'phpversion' => $environment->getPhpVersion(),
      'dbversion' =>  $environment->getDbInfo(),
      'cmsversion' => $version['label'] . ', ' . frontendDate($version['released']),
      'intmax' =>     PHP_INT_MAX,
      'intmin' =>     PHP_INT_MIN,
    ];

    $args = [
      'info' => $info,
    ];
    return $this->renderTemplate('admin/summary.html.twig', $args);
  }
}
$page = new PageAdminSummary();
?>