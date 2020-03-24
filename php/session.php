<?php

include_once('db.php');

// session cookies
define('COOKIE_SESSION', 'session');

function sessionHandleInvalid($error)
{
  global $environment;
  
  $redirect = '/user.php';
  logInformation($error . ', generating redirect to ' . $redirect);

  // generate redirect to login.php
  actmonRedirect($redirect);
  $environment->exitScript(307);
}

function sessionCreate()
{
  global $environment;
  global $site;

  // obtain user session identifier
  $sessionuuid = $environment->generateUuid();

  // obtain default language
  // TODO: obtain language from browser or something similar
  $langid = $site['deflangid'];

  global $site;
  $insert = "INSERT INTO AccountUserSession(Guid, SiteFrontendHash, RemoteAddrId, LanguageId) VALUES (" .
    "UNHEX('" . $sessionuuid . "'), " .
    "UNHEX('" . $site['id'] . "'), " .
    actmonRemoteAddrId() . ", " .
    $langid . ")";
  sqlExecute($insert);

  // TODO: the time should be taken from $environment to allow automatic tests
  $environment->setCookie(COOKIE_SESSION, $sessionuuid, time() + (60 * 60), "/");
//  setcookie(COOKIE_SESSION, $sessionid, time() + (60 * 60), "/");

  logInformation('Anonymous session ' . $sessionuuid . ' created');
  return $sessionuuid;
}

function sessionUpdate($sessionid)
{
  global $account;
  global $session;
  global $environment;

  // obtain session record
  $select = "SELECT au.Id AS UserId, au.Login AS User, ra.IpAddress AS RemoteAddr, aus.LanguageId AS LanguageId, " .
            "l.Name AS Language, a.Id AS AccountId, a.Administrator, a.DatabaseId, aus.CartTotal, aus.CartItems " .
            "FROM AccountUserSession aus LEFT OUTER JOIN AccountUser au ON aus.AccountUserId=au.Id " .
            "LEFT OUTER JOIN Account a ON au.AccountId=a.Id " .
            "LEFT OUTER JOIN Language l ON aus.LanguageId=l.Id " .
            "LEFT OUTER JOIN RemoteAddr ra ON aus.RemoteAddrId=ra.Id " .
            "WHERE aus.Guid=UNHEX('" . $sessionid . "')";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  if (empty($row))
  {
    return false;
    // session identifier is invalid, not found in the database
//    sessionHandleInvalid($session . ' session identifier is invalid');
  }

  // obtain session data
  $userid =        $row['UserId'];
  $user =          $row['User'];
  $remoteaddr =    $row['RemoteAddr'];
  $langid =        $row['LanguageId'];
  $lang =          $row['Language'];
  $accountid =     $row['AccountId'];
  $administrator = $row['Administrator'];
  $carttotal =     $row['CartTotal'];
  $cartitems =     $row['CartItems'];
  $dbid =          $row['DatabaseId'];
  sqlFreeResult($result);

  // check for proper remote address
  $serverRemoteAddr = $environment->getRemoteAddr();
  if ($remoteaddr != $serverRemoteAddr)
  {
    // remote address the session was created from is different the current one
    sessionHandleInvalid('Trying to access ' . $session . ' session from ' . $remoteaddr . ' while the session has been created from ' . $serverRemoteAddr);
  }

  // store session data in the globals
  $session['id'] = $sessionid;
  $session['carttotal'] = $carttotal;
  $session['cartitems'] = $cartitems;
  $session['langid'] = $langid;
  $session['lang'] = $lang;
  if (empty($userid))
  {
    logInformation("Anonymous session " . $session['id'] . ": lang=" . $lang);
    $session['userid'] = null;
    $session['user'] = null;
    $account['id'] = null;
    $account['administrator'] = null;
    $account['dbid'] = null;
  }
  else
  {
    logInformation("User's " . $user . "(" . $userid . ") session " . $session['id'] . ": lang=" . $lang . ", administrator=" . $administrator);
    $session['userid'] = $userid;
    $session['user'] = $user;
    $account['id'] = $accountid;
    $account['administrator'] = $administrator;
    $account['dbid'] = $dbid;
  }

  return true;
}

function sessionLogin($user, $password)
{
  return sessionLoginMd5($user, md5($password));
}

function sessionLoginMd5($user, $pswdmd5)
{
  global $session;

  $loggedin = false;

  $select = "SELECT Id, HEX(PasswordMd5) AS PasswordMd5, LanguageId FROM AccountUser WHERE LOWER(Login)='" . strtolower($user) . "'";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  if (!empty($row))
  {
    // check for proper password
    if (strtolower($pswdmd5) == strtolower($row['PasswordMd5']))
    {
      $userid = $row['Id'];
      $langid = $row['LanguageId'];

      logDebug("User '" . $user . "' (" . $userid . ") authorization was successfull");

      // remove all current sessions of the user
      // TODO: do it in better way, call sessionDestroy() for each session
      $delete = "DELETE FROM AccountUserSession WHERE AccountUserId=" . $userid;
      sqlExecute($delete);

      // set user id into the current session
      $sessionid = $session['id'];
      $update = "UPDATE AccountUserSession SET AccountUserId=" . $userid . ", LanguageId=" . $langid . " " .
                "WHERE Guid=UNHEX('" . $sessionid . "')";
      sqlExecute($update);

      sessionUpdate($sessionid);
      $loggedin = true;
    }
    else
    {
      logInformation('Invalid password password for user name ' . $user);
    }
  }
  else
  {
    logInformation('Unable to login, unknown user name: ' . $user);
  }
  sqlFreeResult($result);

  return $loggedin;
}

function sessionLogout()
{
  global $session;

  // set user id into the current session
  $sessionid = $session['id'];
  $update = "UPDATE AccountUserSession SET AccountUserId=NULL WHERE Guid=UNHEX('" . $sessionid . "')";
  sqlExecute($update);

  sessionUpdate($sessionid);
}

function sessionHandle()
{
  global $environment;

  // obtain session identifier
  $session = $environment->getParam('session');
  if (empty($session))
  {
    $session = $environment->getCookie(COOKIE_SESSION);
//    logInformation('Cookie session: ' . $session);
  }
  if (empty($session))
  {
    // create anonymous session
    $session = sessionCreate();

    // no session identifier provided
//  sessionHandleInvalid('No session identifier found');
  }

  // TODO: delete expired sessions

  // update last access timestamp
  $currentdatetime = $environment->getCurrentDateTime();
  $update = "UPDATE AccountUserSession SET LastAccess='" . $currentdatetime->format('Y-m-d') . "' " .
            "WHERE Guid=UNHEX('" . $session . "')";
  sqlExecute($update);

  if (!sessionUpdate($session))
  {
    $session = sessionCreate();
    sessionUpdate($session);
  }

  $environment->setCookie(COOKIE_SESSION, $session, time() + (60 * 60), "/");
//  setcookie(COOKIE_SESSION, $session, time() + (60 * 60), "/");
}

function sessionDestroy($session)
{
  $delete = "DELETE FROM AccountUserSession WHERE Id=UNHEX('" . $session . "')";
  sqlExecute($delete);
}

function sessionIsAnonymous()
{
  global $session;
  return empty($session['userid']);
}

function sessionIsAdministrator()
{
  global $account;
  return $account['administrator'];
}

function sessionUpdateCart()
{
  global $environment;
  global $session;

  // TODO: obtain pricelist in better way, shop.php it already has
  $currentdatetime = $environment->getCurrentDateTime();
  $select = "SELECT Id FROM Pricelist WHERE ValidFrom<='" . $currentdatetime->format('Y-m-d') . "' " .
            "ORDER BY ValidFrom DESC LIMIT 1";
  $pricelistid = sqlSelectId($select);

  $total = 0.0;
  $items = 0;
  $discount = 0.0;
  $select = "SELECT HEX(ci.Guid) AS Uuid, HEX(ci.ProductShopGuid) AS ProductShopUuid, ci.Quantity, pp.Price FROM " .
            "CartItem ci LEFT OUTER JOIN ProductShop ps ON ci.ProductShopGuid=ps.Guid " .
            "LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
            "LEFT OUTER JOIN ProductPrice pp ON (pp.PricelistId=" . $pricelistid . " AND ps.Guid=pp.ProductShopGuid AND pp.MinLicenses<=ci.Quantity AND pp.MaxLicenses>=ci.Quantity) " .
            "WHERE ci.UserSessionGuid=UNHEX('" . $session['id'] . "')";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  while (!empty($row))
  {
    //$uuid =        $row['Uuid'];
    $productUuid = strtolower($row['ProductShopUuid']);
    $quantity =    $row['Quantity'];
    $price =       $row['Price'];

    // check for discount coupon
    if ($productUuid == '87a5b7a4700b417394a78c32eb73b90a')
    {
      $discount = 0.3;
      //$couponUuid = $uuid;
    }
    else
    {
      $total += $quantity * $price;
      $items += 1;
    }

    $row = sqlFetchRow($result);
  }
  sqlFreeResult($result);

  // apply discount
  $total *= (1 - $discount);

  $update = "UPDATE AccountUserSession SET CartTotal=" . $total . ", CartItems=" . $items . " " .
            "WHERE Guid=UNHEX('" . $session['id'] . "')";
  sqlExecute($update);

  $session['carttotal'] = $total;
  $session['cartitems'] = $items;
}
?>
