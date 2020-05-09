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
//    $this->links['AccountingInvoicesReceived'] = '';
    $this->links['AdminAccounting'] = '';
    $this->links['AdminNews'] = '';
    $this->links['AdminWebSites'] = '';
    $this->links['AdminImportSites'] = '';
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

  protected function generateAdminBody()
  {
    $output = $this->generateALink('AdminSummary', $this->texts['Summary']) . '&nbsp;&nbsp;';
    $output .= $this->generateALink('AdminOrders', $this->texts['Orders']) . '&nbsp;&nbsp;';
//    $output .= $this->generateALink('AdminReceived', $this->texts['AdminReceived']) . '&nbsp;&nbsp;';
    $output .= $this->generateALink('AdminAccounting', $this->texts['Accounting']) . '&nbsp;&nbsp;';
    $output .= $this->generateALink('AdminNews', 'Novinky') . '&nbsp;&nbsp;';
    $output .= $this->generateALink('AdminWebSites', 'Kategorizace webů') . '&nbsp;&nbsp;';
    $output .= $this->generateALink('AdminImportSites', $this->texts['AdminImportSites']) . '&nbsp;&nbsp;';
    $output .= $this->generateALink('AdminCoi', 'ČOI') . '&nbsp;&nbsp;';
    $output .= $this->generateALink('AdminLogs', 'Logy') . '&nbsp;&nbsp;';
    $output .= '<br />';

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