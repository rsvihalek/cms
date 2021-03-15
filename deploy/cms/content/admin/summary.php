<?php
/*
 *  Administration summary page
 *
 *  (c) Copyright 2019 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../chart.php');
include_once(__DIR__ . '/page.php');

class PageAdminSummary extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['OperatingSystems'] = '';
  }

  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'cleancache')
    {
      actmonCleanupCacheTwig();
      actmonCleanupCacheSites();
  
      return true;
    }

    return parent::handleAdminAction($action);
  }
    
  protected function generateArgs(array &$args): void
  {
    parent::generateArgs($args);

    $script = [
      'type' => 'text/javascript',
      'src' =>  'https://www.gstatic.com/charts/loader.js',
    ];
    array_push($args['scripts'], $script);
  }

  protected function generateAdminBody(): string
  {
    global $dbcredentials;
    global $environment;

    // call parent implementation
    $output = parent::generateAdminBody();

    $width = 300;
    $height = 200;

    $charts = [];
    $select = "SELECT osv.Label AS Label, COUNT(*) AS Count FROM " .
              "UpdateRequest ur LEFT OUTER JOIN OSVersion osv ON ur.OSVersionId=osv.Id " .
              "GROUP BY ur.OSVersionId " .
              "ORDER BY osv.Major DESC, osv.Minor DESC, osv.RoleId ASC, osv.Build DESC, osv.ArchitectureId DESC";
    $chartos = 'chart_os';
    $result = sqlSelect($select);
    $chart1 = [
      'draw' => chartPie($chartos, $this->texts['OperatingSystems'], $result, $width, $height),
      'place' => chartPlace($chartos, $width, $height)
    ];

    $select = "SELECT sv.Label AS Label, COUNT(*) AS Count FROM " .
              "UpdateRequest ur LEFT OUTER JOIN SetupVersion sv ON ur.AppVersionId=sv.Id " .
              "GROUP BY sv.Label " .
              "ORDER BY sv.Label DESC";
    $chartver = 'chart_ver';
    $result = sqlSelect($select);
    $chart2 = [
      'draw' => chartPie($chartver, 'Versions', $result, $width, $height),
      'place' => chartPlace($chartver, $width, $height)
    ];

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
      'phpversion' => phpversion(),
      'dbversion' =>  $environment->getDbInfo(),
      'cmsversion' => $version['label'] . ', ' . frontendDate($version['released']),
      'intmax' =>     PHP_INT_MAX,
      'intmin' =>     PHP_INT_MIN,
    ];

    $args = [
      'info' => $info,
      'chartos' => $chart1,
      'chartver' => $chart2,
    ];
    $output .= $this->renderTemplate('admin/summary.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminSummary();
?>