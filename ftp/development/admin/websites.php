<?php
include_once(__DIR__ . '/page.php');

class frontendAdminWebSites extends frontendAdminPage
{
/*  public function handleAction($action)
  {
    parent::handleAction($action);
  }
  
  function title()
  {
    return frontendText('Invoices');
  }*/

  protected function generateAdminBody()
  {
    // call parent implementation
    parent::generateAdminBody();
    
/*    $select = "SELECT HEX(Hash) AS Hash, String FROM UrlUnknown";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $hash = $row['Hash'];
      $url  = $row['String'];

      $site = urlSite($url);

      $sitehash = $this->getSiteHash($site);

      $update = "UPDATE UrlUnknown SET SiteHash=UNHEX('" . $sitehash . "') WHERE Hash=UNHEX('" . $hash . "')";
      sqlExecute($update);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);*/

    // generate list of uncategorized web sites
    echo("<select name='site' size='30'>\n");
    $select = "SELECT HEX(Hash) AS Hash, Dns FROM Site WHERE CategoryId IS NULL ORDER BY Dns ASC";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $hash = $row['Hash'];
      $site = $row['Dns'];

      echo("<option value='" . $hash . "'>" . $site . "</option>\n");

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
    echo("</select>\n");

    // generate list of web sites categories
    echo("<select name='cagetory' size='30'>\n");
    $label = "&lt;bez kategorie&gt;";
    echo("<option>" . $label . "</option>\n");
    $result = $this->categoriesList();
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $id =     $row['Id'];
      $first =  $row['FirstLabel'];
      $second = $row['SecondLabel'];

      if (empty($second))
      {
        $label = $first;
      }
      else
      {
        $label = "&nbsp;&nbsp;&nbsp;" . $second;
      }

      echo("<option value='" . $id . "'>" . $label . "</option>\n");

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
    echo("</select>\n");
  }
}
$page = new frontendAdminWebSites();
?>
