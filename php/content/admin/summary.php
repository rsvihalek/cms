<?php
//include_once(__DIR__ . '/../../version.php');
include_once(__DIR__ . '/../../chart.php');
include_once(__DIR__ . '/page.php');

class frontendAdminSummary extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['OperatingSystems'] = '';
    $this->texts['Statistics'] = '';
  }

  function title(): string
  {
    return $this->texts['Summary'];
  }

  public function generateHead(): string
  {
    $output = parent::generateHead();
    $output .= "\n<script type='text/javascript' src='https://www.gstatic.com/charts/loader.js'></script>";
    return $output;
  }

  protected function generateAdminBody()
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

    $categories = [];
    $accounts = [];
    $select = 'SELECT ba.Id, ba. Priority, ba.Name, ba.CategoryId, bac.Priority AS CategoryPriority, bac.Name AS CategoryName, ' .
              'bas.Status, ba.Number, ba.BankId FROM BankAccount ba ' .
              'LEFT OUTER JOIN BankAccountCategory bac ON ba.CategoryId=bac.Id ' .
              'LEFT OUTER JOIN BankAccountStatus bas ON (ba.Id=bas.AccountId and bas.Month=0) ' .
              'ORDER BY CategoryPriority ASC, Priority ASC';
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    $prevcategoryid = null;
    while (!empty($row))
    {
      $categoryid = $row['CategoryId'];
      $categoryname = $row['CategoryName'];
      if ($prevcategoryid != $categoryid)
      {
        if (!empty($category))
        {
          $category['total'] = frontendMoney($category['total']);
          $category['accounts'] = $accounts;
          array_push($categories, $category);
        }

        $prevcategoryid = $categoryid;
        $accounts = [];
        $category = [
          'name' => $categoryname,
          'total' => 0.0,
        ];
      }

      $accountid =    $row['Id'];
      $name =         $row['Name'];
      $balance =      $row['Status'];
      $number =       $row['Number'];
      $bankid =       $row['BankId'];

      $account = [
        'name' => $name,
        'number' => $number,
        'balance' => frontendMoney($balance),
        'bankid' => $bankid,
      ];
      array_push($accounts, $account);

      $category['total'] += $balance;

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    // dump last category
    $category['total'] = frontendMoney($category['total']);
    $category['accounts'] = $accounts;
    array_push($categories, $category);

    $version = $environment->getVersion();
    $info = [
      'database' =>   $dbcredentials['database'],
      'serverpath' => $environment->getPathOnServer(),
      'phpversion' => phpversion(),
      'dbversion' =>  mysqli_get_server_info(sqlConnection()),
      'cmsversion' => $version['label'] . ', ' . frontendDate($version['released']),
    ];

    $args = [
      'info' => $info,
      'chartos' => $chart1,
      'chartver' => $chart2,
      'categories' => $categories
    ];
    $output .= $this->renderTemplate('admin/summary.html.twig', $args);
    return $output;
  }
}
$page = new frontendAdminSummary();
?>