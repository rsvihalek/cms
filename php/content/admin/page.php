<?php
include_once(__DIR__ . '/../../page.php');
include_once(__DIR__ . '/../../dbact.php');
include_once(__DIR__ . '/../../File.php');

class PageAdmin extends Page
{
  public function __construct ()
  {
    parent::__construct();

    $this->convertInvoices();

    $this->texts['Summary'] = '';
    $this->texts['Orders'] = '';
    $this->texts['Accounting'] = '';
    $this->texts['AdminReceived'] = '';
    $this->texts['AdminImportSites'] = '';

    $this->links['AdminSummary'] = '';
    $this->links['AdminOrders'] = '';
    $this->links['AdminReceived'] = '';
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
    $output .= $this->generateALink('AdminReceived', $this->texts['AdminReceived']) . '&nbsp;&nbsp;';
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
    $select = sprintf("SELECT HEX(Uuid) AS Uuid, Name FROM Subject " .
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

  private function convertInvoices(): void
  {
    //sqlBeginTransaction();

    // Altersis
    $email = 'jana.prihodova@altersis.com';
    $customerUuid = 'ba48cc22687c43dba65fbc9ff61363e8';
    $this->convertSubjectInvoices($email, $customerUuid);

    // CoolPeople
    $email = 'tatiana.kralovic@coolpeople.cz';
    $customerUuid = 'eb725d85c3fb4ff7b87ff82bdf4e9a2b';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'jsosovicka@izolplast.sk';
    $customerUuid = '8bc03b2a9720474bbcec491a932205f7';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'j.hanus343@seznam.cz';
    $customerUuid = 'cc5393323e82448092520acb3bffe4b8';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'lazaktomas@gmail.com';
    $customerUuid = '041486235a09421b826336d8dcb206a0';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'economy05@nextra.sk';
    $customerUuid = 'ed0fe7c247ea40a9ae1536ec96a68134';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'mino.hrvola@centrum.sk';
    $customerUuid = '7588a9435635450584d060e37d0c08df';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'phetronius@seznam.cz';
    $customerUuid = '9b80f27200134a1f8cdf32d27f433141';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'david.koci@umgr.eu';
    $customerUuid = '7a8568f2fe9b4d25b6ce3d508651eb7e';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'jasnickyp@gmail.com';
    $customerUuid = '66f9bae4f3bc41cebb207b1ac7ecf95e';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'heizy@centrum.sk';
    $customerUuid = '5c61f09fd4ae4bc9995182085936dbda';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'nemecek@rtsoft.cz';
    $customerUuid = 'b90a2b931ff943f1800b34555ce4c531';
    $this->convertSubjectInvoices($email, $customerUuid);

    $email = 'tomasmanak@centrum.cz';
    $customerUuid = 'f91f933db2a44d88b6fb9c7829e297b2';
    $this->convertSubjectInvoices($email, $customerUuid);

    //sqlCommitTransaction();
  }

  private function convertSubjectInvoices(string $email, string $customerUuid): void
  {
    $select = sprintf("SELECT HEX(Guid) AS Uuid, HEX(PurchaseGuid) AS OrderUuid, Type, LanguageId, Id, VariableSymbol, " .
                      "IssueDate, VatDate, ExpireDate AS DueDate, Payed, Pdf " .
                      "FROM Invoice " .
                      "WHERE Email='%s'",
                      $email);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $invoiceUuid = $row['Uuid'];
      $orderUuid =   $row['OrderUuid'];
      $type =        $row['Type'];
      $langid =      $row['LanguageId'];
      $id =          $row['Id'];
      $varsym =      $row['VariableSymbol'];
      $issuedate =   $row['IssueDate'];
      $vatdate =     $row['VatDate'];
      $duedate =     $row['DueDate'];
      $payed =       $row['Payed'];
      $pdf =         $row['Pdf'];

      $insert = sprintf("INSERT INTO Invoice2 (Uuid, OrderUuid, Type, LanguageId, Id, VariableSymbol, IssueDate, " .
                        "VatDate, DueDate, Payed, CurrencyId, SubjectAccountUuid, CounterpartyUuid) " .
                        "VALUES(0x%s, 0x%s, %d, %d, %s, %s, %s, %s, %s, %d, %d, 0x%s, 0x%s)",
                        $invoiceUuid,
                        $orderUuid,
                        $type,
                        $langid,
                        sqlNullString($id),
                        sqlNullString($varsym),
                        sqlNullString($issuedate),
                        sqlNullString($vatdate),
                        sqlNullString($duedate),
                        $payed,
                        1, // CZK
                        'b6d7bc6fcead4b4b8d0780c1b2200dc6',
                        $customerUuid);
      sqlExecute($insert);

      $insert = sprintf("INSERT INTO Invoice2Item(InvoiceUuid, Label, Quantity, Price, Vat) " .
                        "SELECT InvoiceGuid, Label, Quantity, Price, Vat FROM InvoiceItem WHERE InvoiceGuid=0x%s",
                        $invoiceUuid);
      sqlExecute($insert);

      $delete = sprintf("DELETE FROM InvoiceItem WHERE InvoiceGuid=0x%s",
                        $invoiceUuid);
      sqlExecute($delete);

      if ($type == 1)
      {
        $name = 'proforma';
      }
      else
      {
        $name = 'faktura';
      }
      $name .= "-$id.pdf";
      $file = new FileContent($name, $pdf, 1);

      $insert = sprintf("INSERT INTO Invoice2File(Uuid, InvoiceUuid, FileNamedId, `Order`, Generated) " .
                        "VALUES(0x%s, 0x%s, %d, %d, %d)",
                        $invoiceUuid,
                        $invoiceUuid,
                        $file->getFileNamedId(),
                        1,
                        1);
      sqlExecute($insert);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $delete = sprintf("DELETE FROM Invoice WHERE Email='%s'",
                      $email);
    sqlExecute($delete);
  }
}
?>