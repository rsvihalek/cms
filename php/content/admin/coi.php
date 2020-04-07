<?php
include_once(__DIR__ . '/page.php');

class frontendAdminCoi extends frontendAdminPage
{
  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'add')
    {
      $site =    $environment->getParam('site');
      $date =    $environment->getParam('date');
      $warning = $environment->getParam('warning');

      $hash = $this->getSiteHash($site);

      $insert = "INSERT INTO SiteCoi (SiteHash, Date, Warning) VALUES (" .
                "UNHEX('" . $hash . "'), " .
                "'" . $date . "', " .
                "'" . sqlEscapeString($warning) . "') " .
                "ON DUPLICATE KEY UPDATE Date=VALUES(Date), Warning=VALUES(Warning)";
      sqlExecute($insert);

      return true;
    }

    return parent::handleAdminAction($action);
  }
  
/*  function title()
  {
    return frontendText('Invoices');
  }*/

  protected function generateAdminBody()
  {
    // call parent implementation
    parent::generateAdminBody();
    
?>
<form method="post">
  <input type="hidden" name="action" value="add" /><br />
  <input type="text" name="site" /><br />
  <input type="text" name="date" /><br />
  <textarea name="warning" rows="10" cols="80"></textarea><br />

  <input type="submit" value="Přidat" />
</form>
<?php
  }
}
$page = new frontendAdminCoi();
?>
