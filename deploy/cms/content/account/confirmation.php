<?php
/*
 *  Confirmation page
 *
 *  (c) Copyright 2019 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../confirmation.php');
include_once(__DIR__ . '/../../dbact.php');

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
    return $this->message;
  }

  protected function generateOutput(): void
  {
    global $environment;

    // obtain type of confirmation
    $escapedUuid = sqlEscapeString($this->uuid);
    $select = "SELECT ct.Name AS Type FROM Confirmation c LEFT OUTER JOIN ConfirmationType ct ON c.Type=ct.Id " .
              "WHERE c.Guid=0x$escapedUuid AND (Confirmed IS NULL)";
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

      else if ($type == 'user-child')
      {
        $select = "SELECT DatabaseId, HEX(UserUuid) AS UserUuid, HEX(UserMonitoredUuid) AS UserMonitoredUuid " .
                  "FROM ConfirmationUserMonitoring " .
                  "WHERE ConfirmationUuid=0x$escapedUuid";
        $result = sqlSelect($select);
        if ($row = sqlFetchRow($result))
        {
          $databaseid =  $row['DatabaseId'];
          $useruuid =    $row['UserUuid'];
          $monuseruuid = $row['UserMonitoredUuid'];

          // connect to activities database
          $dbconn = new dbact($databaseid);

          // create new monitored user if needed
          if (empty($monuseruuid))
          {
            $select = "SELECT Name, Domain, DisplayName FROM User WHERE Uuid=0x$useruuid";
            $userresult = $dbconn->select($select);
            $userrow = $dbconn->fetchAssoc($userresult);
            $dbconn->freeResult($userresult);

            $name =        $userrow['Name'];
            $domain =      $userrow['Domain'];
            $displayname = $userrow['DisplayName'];

            if (empty($displayname))
            {
              if (!empty($domain))
              {
                $name = "$domain\$name";
              }
            }
            else
            {
              $name = $displayname;
            }

            $monuseruuid = $environment->generateUuid();
            $escapedname = sqlEscapeString($name);
            $insert = "INSERT INTO UserMonitored (Uuid, Name) " .
                      "VALUES(0x$monuseruuid, '$escapedname')";
            $dbconn->execute($insert);
          }

          $update = "UPDATE User SET UserMonitoredUuid=0x$monuseruuid WHERE Uuid=0x$useruuid";
          $dbconn->execute($update);

          confirmTimestamp($this->uuid);
        }
        sqlFreeResult($result);
      }

      // handle unknown confirmation type
      else
      {

      }
    }
  }

  protected function generateArgs(array &$args): void
  {
    $this->generateOutput();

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