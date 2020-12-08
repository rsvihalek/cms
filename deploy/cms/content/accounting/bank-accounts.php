<?php
include_once(__DIR__ . '/../../chart.php');
include_once(__DIR__ . '/page.php');

class PageAccountingBankAccounts extends PageAccounting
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

  protected function generateArgs(array &$args): void
  {
    parent::generateArgs($args);

    $script = [
      'type' => 'text/javascript',
      'src' =>  'https://www.gstatic.com/charts/loader.js',
    ];
    array_push($args['scripts'], $script);
  }

  protected function generateAdminBody(): string
  {
    global $dbcredentials;
    global $environment;

    // call parent implementation
    $output = parent::generateAdminBody();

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

    $args = [
      'categories' => $categories
    ];
    $output .= $this->renderTemplate('accounting/bank-accounts.html.twig', $args);
    return $output;
  }
}
$page = new PageAccountingBankAccounts();
?>