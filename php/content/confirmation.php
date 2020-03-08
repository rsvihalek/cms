<?php
include_once(__DIR__ . '/../page.php');
include_once(__DIR__ . '/../confirmation.php');

class PageConfirmation extends Page
{
  private $uuid = '';
  private $message = '';

  public function __construct($params)
  {
    parent::__construct();

    $this->uuid = $params[0];

    $this->texts['TitleConfirmation'] = '';
    $this->texts['InvalidConfirmation'] = '';
    $this->texts['AccountCreated'] = '';
    $this->texts['PasswordReset'] = '';
  }

  protected function title(): string
  {
    return $this->texts['TitleConfirmation'];
  }

  protected function generateHead(): string
  {
    global $environment;

    // obtain type of confirmation
    $select = "SELECT ct.Name AS Type FROM Confirmation c LEFT OUTER JOIN ConfirmationType ct ON c.Type=ct.Id " .
              "WHERE c.Guid=UNHEX('" . sqlEscapeString($this->uuid) . "') AND (Confirmed IS NULL)";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    if (!empty($row))
    {
      $type = $row['Type'];
    }
    sqlFreeResult($result);

    if (empty($type))
    {
      // TODO: make this string localizable
      $this->message = 'Neznámé nebo již použité potvrzení';
    }
    else
    {
      // handle account confirmation
      if ($type == 'account')
      {
        if ($this->typeAccount())
        {
          $url = 'https://' . $environment->getHttpHost() . '/summary.php';
        }
      }

      else if ($type == 'account-shop')
      {
        if ($this->typeAccount())
        {
          $url = 'https://' . $environment->getHttpHost() . '/shop.php?show=contact';
        }
      }

      else if ($type == 'account-reset')
      {
        $row = $this->confirmAccountUserPswd();
        if (empty($row))
        {
          $this->message = $this->texts['InvalidConfirmation'];
        }
        else
        {
          // obtain confirmation e-mail and password
          $email =   $row['Email'];
          $pswdmd5 = $row['PasswordMd5'];
    
          // reset the account password
          $update = "UPDATE AccountUser SET PasswordMd5=UNHEX('" . $pswdmd5 . "') " .
                    "WHERE Login='" . strtolower($email) . "'";
          sqlExecute($update);

          sessionLoginMd5($email, $pswdmd5);

          $this->message = $this->texts['PasswordReset'];
          $url = 'https://' . $environment->getHttpHost() . '/summary.php';
        }
      }

      // handle unknown confirmation type
      else
      {

      }
    }

    // call parent implementation
    $output = parent::generateHead();

    if (!empty($url))
    {
      $output .= "\n<META http-equiv='Refresh' content='5;URL=" . $url . "' />";
    }

    return $output;
  }

  protected function generateBody(): string
  {
    return $this->message;
  }

  private function confirmAccountUserPswd()
  {
    // obtain account confirmation details
    $select = "SELECT Email, HEX(PasswordMd5) AS PasswordMd5 " .
              "FROM ConfirmationAccount ca LEFT OUTER JOIN Confirmation c ON ca.ConfirmationGuid=c.Guid " .
              "WHERE ConfirmationGuid=UNHEX('" . sqlEscapeString($this->uuid) . "') AND (c.Confirmed IS NULL)";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    // store confirmation timestamp
    if (!empty($row))
    {
      confirmTimestamp($this->uuid);
    }

    return $row;
  }

  private function typeAccount()
  {
    global $session;

    // obtain account confirmation details
    $row = $this->confirmAccountUserPswd();
    if (empty($row))
    {
      // TODO: generate some message to the user
      return false;
    }
    $email =   $row['Email'];
    $pswdmd5 = $row['PasswordMd5'];
/*    $select = "SELECT Email, HEX(PasswordMd5) AS PasswordMd5 FROM ConfirmationAccount WHERE ConfirmationGuid=UNHEX('" . $confirmation . "')";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    if (empty($row))
    {
      // TODO: terminate processing, the request must be there
    }
    $email = $row['Email'];
    $pswdmd5 = $row['PasswordMd5'];
    sqlFreeResult($result);

    // store confirmation timestamp
    confirmTimestamp($confirmation);*/

    // create account
    $insert = "INSERT INTO Account (Status, Administrator, InvoiceEmail) VALUES (" .
              "1, " .
              "0, " .
              "'" . strtolower($email) . "')";
    sqlExecute($insert);
    $accountid = sqlInsertId();

    // create account user
    $insert = "INSERT INTO AccountUser (Login, PasswordMd5, AccountId, LanguageId) VALUES (" .
              "'" . strtolower($email) . "', " .
              "UNHEX('" . $pswdmd5 . "'), " .
              $accountid . ", " .
              $session['langid'] . ")";
    sqlExecute($insert);

    sessionLoginMd5($email, $pswdmd5);

    $this->message = $this->texts['AccountCreated'];
    return true;
  }
}
$page = new PageConfirmation($parameters);
?>