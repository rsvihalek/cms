<?php
/*
 *  Confirmation page
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../confirmation.php');

class PageAccountConfirmation extends PageAccount
{
  private $message = '';
  private $uuid = '';
  private $url = '';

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

  protected function generateBody(): string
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
          $this->url = 'https://' . $environment->getHttpHost() . path('Account');
        }
      }

      else if ($type == 'account-shop')
      {
        if ($this->typeAccount())
        {
          $this->url = 'https://' . $environment->getHttpHost() . path('ShopContact');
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
          $this->url = 'https://' . $environment->getHttpHost() . path('Account');
        }
      }

      // handle unknown confirmation type
      else
      {

      }
    }

    return $this->message;
  }

  protected function generateArgs(array &$args): void
  {
    parent::generateArgs($args);

    if (!empty($this->url))
    {
      $meta = [
        'equiv' =>   'Refresh',
        'content' => "5;URL=$this->url",
      ];
      array_push($args['metas'], $meta);
    }
  }

  private function confirmAccountUserPswd()
  {
    // obtain account confirmation details
    $select = "SELECT Email, HEX(PasswordMd5) AS PasswordMd5, HEX(CartUuid) AS CartUuid " .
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
    $email =    strtolower($row['Email']);
    $pswdmd5 =  $row['PasswordMd5'];
    $cartUuid = $row['CartUuid'];

    // obtain activities database id
    $databaseId = 1;

    // create account
    $insert = sprintf("INSERT INTO Account (Status, Administrator, Email, DatabaseId) " .
                      "VALUES (1, 0, '%s', %d)",
                      sqlEscapeString($email),
                      $databaseId);
    sqlExecute($insert);
    $accountid = sqlInsertId();

    // create account user
    $insert = "INSERT INTO AccountUser (Login, PasswordMd5, AccountId, LanguageId) VALUES (" .
              "'" . strtolower($email) . "', " .
              "UNHEX('" . $pswdmd5 . "'), " .
              $accountid . ", " .
              $session['langid'] . ")";
    sqlExecute($insert);

    // assign existing ShareIt purchases to the created account
    $update = sprintf("UPDATE Purchase p LEFT OUTER JOIN PurchaseShareIt ps ON p.Guid=ps.PurchaseGuid " .
                      "SET AccountId=%d " .
                      "WHERE LOWER(ps.EMAIL)='%s'",
                      $accountid,
                      $email);
    sqlExecute($update);
    $update = sprintf("UPDATE ActivationKey SET AccountId=%d " .
                      "WHERE PurchaseGuid IN (SELECT PurchaseGuid FROM PurchaseShareIt WHERE LOWER(EMAIL)='%s')",
                      $accountid,
                      $email);
    sqlExecute($update);

    sessionLoginMd5($email, $pswdmd5);

    if (!empty($cartUuid))
    {
      $update = sprintf("UPDATE AccountUserSession SET CartUuid=0x%s " .
                        "WHERE Guid=0x%s",
                        $cartUuid,
                        $session['id']);
      sqlExecute($update);

      $cart = new Cart($cartUuid);

      $update = sprintf("UPDATE ConfirmationAccount SET CartUuid=NULL " .
                        "WHERE ConfirmationGuid=0x%s",
                        $session['id']);
      sqlExecute($update);
    }
    confirmTimestamp($this->uuid);

    $this->message = $this->texts['AccountCreated'];
    return true;
  }
}
$page = new PageAccountConfirmation($parameters);
?>