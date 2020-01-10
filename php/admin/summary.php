<?php
include_once(__DIR__ . '/../chart.php');
include_once(__DIR__ . '/page.php');

class frontendAdminSummary extends frontendAdminPage
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['OperatingSystems'] = '';
    $this->texts['Statistics'] = '';
  }

  function title()
  {
    return $this->texts['Summary'];
  }

  public function generateHead()
  {
    parent::generateHead();
?>
<script type="text/javascript" src="https://www.gstatic.com/charts/loader.js"></script>
<?php
  }

  protected function generateAdminBody()
  {
    global $environment;

    // call parent implementation
    parent::generateAdminBody();

    global $dbcredentials;
    echo("<p>Database used: " . $dbcredentials['database'] . "<br />\n");
    echo("Server path: " . $environment->getPathOnServer() . "</p>\n");

    $width = 300;
    $height = 200;

    $select = "SELECT osv.Label AS Label, COUNT(*) AS Count FROM " .
              "UpdateRequest ur LEFT OUTER JOIN OSVersion osv ON ur.OSVersionId=osv.Id " .
              "GROUP BY ur.OSVersionId " .
              "ORDER BY osv.Major DESC, osv.Minor DESC, osv.Build DESC, osv.ArchitectureId DESC";
    $chartos = 'chart_os';
    $result = sqlSelect($select);
    $drawchart = chartPie($chartos, $this->texts['OperatingSystems'], $result, $width, $height);

    $select = "SELECT sv.Label AS Label, COUNT(*) AS Count FROM " .
              "UpdateRequest ur LEFT OUTER JOIN SetupVersion sv ON ur.AppVersionId=sv.Id " .
              "GROUP BY sv.Label " .
              "ORDER BY sv.Label DESC";
    $chartver = 'chart_ver';
    $result = sqlSelect($select);
    $drawchart .= chartPie($chartver, 'Versions', $result, $width, $height);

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
                  
    chartGenerate($drawchart);
?>
    <!--Div that will hold the pie chart-->
    <table><caption><?php echo $this->texts['Statistics']; ?></caption><tr>
    <td><?php echo(chartPlace($chartos, $width, $height)); ?></td>
    <td><?php echo(chartPlace($chartver, $width, $height)); ?></td>
    </tr> <!-- <tr>
    <td><?php /*echo(chartPlace($chartproduct, $width, $height));*/ ?></td>
    <td><?php /*echo(chartPlace($chartlang, $width, $height));*/ ?></td>
    </tr> --> </table>
<?php

    echo("<table>\n");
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
      if ($prevcategoryid != $categoryid)
      {
        // dump previous category
        if (isset($prevcategoryid))
        {
          echo("<tr><th>" . $categoryname . "</th><th>" . frontendMoney($categorytotal) . "</th><th></th><th></th></tr>\n");
          echo($categoryrows . "\n");
        }

        $prevcategoryid = $categoryid;
        $categorytotal = 0.0;
        $categoryrows = "";
      }

      $accountid =    $row['Id'];
      $name =         $row['Name'];
      $categoryname = $row['CategoryName'];
      $status =       $row['Status'];
      $number =       $row['Number'];
      $bankid =       $row['BankId'];

      $categoryrows .= "<tr><td>" . $name . "</td>";
      $categoryrows .= "<td>" . frontendMoney($status) . "</td>";
      $categoryrows .= "<td>" . $number . "</td>";
      $categoryrows .= "<td>" . $bankid . "</td></tr>\n";
      $categorytotal += $status;

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    // dump last category
    echo("<tr><th>" . $categoryname . "</th><th>" . frontendMoney($categorytotal) . "</th><th></th><th></th></tr>\n");
    echo($categoryrows . "\n");

    echo("</table>\n");
  }
}
$page = new frontendAdminSummary();
?>
