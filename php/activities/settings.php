<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../chart.php');

class frontendActivitiesSettings extends frontendActivitiesPage
{
  protected function generateActivitiesBody()
  {
/*    $dbconn = $this->dbconn;
    $select = "SELECT Id, Dns FROM Site";
    $result = $dbconn->select($select);
    $row = $dbconn->fetchRow($result);
    while (!empty($row))
    {
      $id =   $row['Id'];
      $site = $row['Dns'];

      $update = "UPDATE Site SET Hash=UNHEX('" . sha1($site) . "') WHERE Id=" . $id;
      $dbconn->execute($update);

      $row = $dbconn->fetchRow($result);
    }
    $dbconn->freeResult($result);*/

    echo("<p>activities body</p>");
  }
}
$page = new frontendActivitiesSettings();
?>
