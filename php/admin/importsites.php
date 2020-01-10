<?php
include_once(__DIR__ . '/page.php');

class frontendAdminImportSites extends frontendAdminPage
{
  function title()
  {
    return $this->texts['AdminImportSites'];
  }

  public function handleAdminAction($action)
  {
    global $environment;

    if ($action == 'import')
    {
      $categoryid = $environment->getParam('category');
      $sites =      $environment->getParam('sites');

      $site = strtok($sites, "\n");
      while (!empty($site))
      {
        $site = str_replace("\r", "", strtolower($site));
        $hash = sha1($site);

        $insert = "INSERT INTO Site (Hash, Dns, CategoryId) VALUES (" .
                  "UNHEX('" . $hash . "'), " .
                  "'" . $site . "', " .
                  sqlNull($categoryid) . ") " .
                  "ON DUPLICATE KEY UPDATE CategoryId=VALUES(CategoryId)";
        sqlExecute($insert);

        $site = strtok("\n");
      }
      return true;
    }

    return parent::handleAdminAction($action);
  }
  
  protected function generateAdminBody()
  {
    // call parent implementation
    parent::generateAdminBody();
    
?>
<form method="post">
  <input type="hidden" name="action" value="import" />
  <textarea name="sites" rows="30" cols="30"></textarea>

  <select name='category' size='30'>
    <option value=''>&lt;bez kategorie&gt;</option>
<?php
    // generate list of web sites categories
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
        $label = "&nbsp;&nbsp;" . $second;
      }

      echo("<option value='" . $id . "'>" . $label . "</option>\n");

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
?>
    </select>

    <input type="submit" value="Importovat" />
  </form>
<?php
  }
}
$page = new frontendAdminImportSites();
?>
