<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../chart.php');

class frontendActivitiesApplications extends frontendActivitiesPage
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

    $select = "SELECT m.Description AS Label, SUM(au.Duration) AS Count FROM ApplicationUsage au " .
              "LEFT OUTER JOIN Module m ON au.ModuleId=m.Id " .
              $where . " " .
              "GROUP BY au.UserId, au.ModuleId " .
              "ORDER BY Count DESC";
    $chartapps = 'chart_apps';
    $result = $dbconn->select($select);
    $drawchart = chartPie($chartapps, 'ApplicationUsage', $result, $width, $height);

    chartGenerate($drawchart);
/*    $idle =	"SELECT SUM(MIN(FocusEnd,si.End)-MAX(FocusStart,si.Start)) AS Idle " .
					  "FROM [SessionIdle] si " .
            "WHERE %IDLEWHERE%(MAX(FocusStart,si.Start) < MIN(FocusEnd,si.End))";
            
    $window =	"SELECT WindowId, FocusEnd-FocusStart AS Duration, " .
              "0 " . //"(" . $idle .  ") " .
              "AS Idle FROM " .
					    "(SELECT f.WindowId, MIN(?2,f.End) AS FocusEnd, MAX(?1,f.Start) AS FocusStart " .
              "FROM Focus f%WINDOWWHERE%)";
          
    $windowsum = "SELECT ww.ProcessId, gw.Duration, gw.Idle FROM " .
					       "(SELECT w.WindowId, SUM(w.Duration) AS Duration, SUM(w.Idle) AS Idle " .
					       "FROM (" . $window . ") w GROUP BY w.WindowId) gw " .
                 "LEFT OUTER JOIN Window ww ON gw.WindowId=ww.Id";
          
    $modulesum = "SELECT p.ModuleId, SUM(ws.Duration) AS Duration, SUM(ws.Idle) AS Idle " .
					       "FROM (" . $windowsum . ") ws " .
					       "LEFT OUTER JOIN Process p ON ws.ProcessId=p.Id " .
                 "GROUP BY p.ModuleId";
          
    $module =	"SELECT mod.ModuleId, mod.Duration, mod.Idle, pt.Full AS Path, m.Description " .
					    "FROM (" . $modulesum . ") mod " .
					    "LEFT OUTER JOIN Module m ON mod.ModuleId=m.Id " .
              "LEFT OUTER JOIN Path pt ON m.PathId=pt.Id";*/
              
    echo(chartPlace($chartapps, $width, $height));

    $result = $dbconn->select($select);
    $row = $dbconn->fetchRow($result);
    while (!empty($row))
    {
      $description = $row['Label'];
      $duration =    $row['Count'];

      echo($description . " " . frontendDuration($duration) . "<br />\n");

      $row = $dbconn->fetchRow($result);
    }
    $dbconn->freeResult($result);
  }
}
$page = new frontendActivitiesApplications();
?>
