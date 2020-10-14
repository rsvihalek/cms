<?php
include_once(__DIR__ . '/../../page.php');
include_once(__DIR__ . '/../../dbact.php');
include_once(__DIR__ . '/../../File.php');

class PageAdmin extends Page
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['Summary'] = '';
    $this->texts['Orders'] = '';
    $this->texts['Accounting'] = '';
    $this->texts['AdminReceived'] = '';
    $this->texts['AdminImportSites'] = '';

    $this->links['AdminSummary'] = '';
    $this->links['AdminOrders'] = '';
    $this->links['AdminAccounting'] = '';
    $this->links['AdminNews'] = '';
    $this->links['AdminSitesCategories'] = '';
    $this->links['AdminSitesImport'] = '';
    $this->links['AdminCoi'] = '';
    $this->links['AdminLogs'] = '';
  }

  public function handleAction($action)
  {
    if (sessionIsAdministrator())
    {
      if ($this->handleAdminAction($action))
      {
        return true;
      }
    }

    return parent::handleAction($action);
  }

  protected function handleAdminAction(string $action): bool
  {
    return false;
  }

  protected function generateBody(): string
  {
    $output = '';
    if (sessionIsAdministrator())
    {
      $output = $this->generateAdminBody();
    }
    else
    {
      // TODO: show access denied information
    }

    return $output;
  }

  protected function generateAdvertisement(): string
  {
    return '';
  }

  protected function generateIndex(): string
  {
    $index = '<h2>' . $this->texts['Administration'] . '</h2>' . PHP_EOL;

    $index .= "<div class='content'>" . PHP_EOL;
    $index .= $this->generateALink('AdminSummary', $this->texts['Summary']) . '<br />' . PHP_EOL;
    $index .= $this->generateALink('AdminOrders', $this->texts['Orders']) . '<br />' . PHP_EOL;
    $index .= $this->generateALink('AdminAccounting', $this->texts['Accounting']) . '<br />' . PHP_EOL;
    $index .= $this->generateALink('AdminNews', 'Novinky') . '<br />' . PHP_EOL;
    $index .= $this->generateALink('AdminSitesCategories', 'Kategorizace webů') . '<br />' . PHP_EOL;
    $index .= $this->generateALink('AdminSitesImport', $this->texts['AdminImportSites']) . '<br />' . PHP_EOL;
    $index .= $this->generateALink('AdminCoi', 'ČOI') . '<br />' . PHP_EOL;
    $index .= $this->generateALink('AdminLogs', 'Logy') . '<br />' . PHP_EOL;
    $index .= "</div>" . PHP_EOL;

    return $index;
  }

  protected function generateAdminBody()
  {
    $output = '';
    return $output;
  }

  protected function categoriesList()
  {
    $select = "SELECT second.Id, IF(second.ParentId IS NULL, second.Label, first.Label) AS FirstLabel, IF(second.ParentId IS NULL, NULL, second.Label) AS SecondLabel FROM SiteCategory second " .
              "LEFT OUTER JOIN SiteCategory first ON second.ParentId=first.Id " .
              "ORDER BY FirstLabel, SecondLabel ASC";
    return sqlSelect($select);
  }

  protected function subjectsList(int $minType, $maxType = null)
  {
    global $account;

    if (empty($maxType))
    {
      $maxType = $minType;
    }

    // obtain list of customers
    $subjects = [];
    $select = sprintf("SELECT HEX(sb.Uuid) AS Uuid, Name " .
                      "FROM Subject s LEFT OUTER JOIN SubjectBilling sb ON (s.Uuid=sb.SubjectUuid AND sb.Invalidated IS NULL) " .
                      "WHERE AccountId=%d AND Type>=%d AND Type<=%d AND NOT Deleted " .
                      "ORDER BY Name ASC",
                      $account['id'],
                      $minType,
                      $maxType);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $uuid = strtolower($row['Uuid']);
      $name = $row['Name'];

      $subject = [
        'uuid' =>  $uuid,
        'label' => $name
      ];
      array_push($subjects, $subject);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    return $subjects;
  }

  protected function getSiteHash($site)
  {
    $hash = sha1($site);
    $escsite = sqlEscapeString($site);

    $insert = "INSERT INTO Site (Hash, Dns) VALUES (" .
              "UNHEX('" . $hash . "'), " .
              "'" . $escsite . "') " .
              "ON DUPLICATE KEY UPDATE Dns=VALUES(Dns)";
    sqlExecute($insert);

    return $hash;
  }
}
?>