<?php
/*
 *  ActivityMon CMS specific functions
 *
 *  (c) Copyright 2018 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/sql.php');
include_once(__DIR__ . '/notification.php');

// configuration properties - Config table
define('propertyBackEndAddr', 'BackEndAddr');

function actmonGetProperty($property)
{
  global $environment;

  $select = "SELECT Value FROM Config WHERE Property='$property'";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  if (empty($row))
  {
    logError("Unknown property requested: $property");
    $environment->exitScript(500);
  }

  $value = $row['Value'];
  sqlFreeResult($result);

  return $value;
}

function actmonIsBackEndAddr()
{
  global $environment;

  $backendaddr = actmonGetProperty(propertyBackEndAddr);
  $remoteaddr = $environment->getRemoteAddr();

  return ($remoteaddr == $backendaddr) ? 1 : 0;
}

function actmonBackEndAddrOnly()
{
  global $environment;

  if (!actmonIsBackEndAddr())
  {
    $backendaddr = actmonGetProperty(propertyBackEndAddr);
    $remoteaddr = $environment->getRemoteAddr();
  
    logWarning("Backend (IP address '$backendaddr') script access denied for remote address: $remoteaddr");
    $environment->exitScript(403);
  }
}

function actmonRemoteAddr()
{
  global $environment;
  $addr = $environment->getRemoteAddr();

  // try to find existing record
  $currentdatetime = $environment->getCurrentDateTime();
  $escapedAddr = sqlEscapeString($addr);
  $select = sprintf("SELECT Id, Blacklisted, BannedUntil>'%s' AS Banned FROM RemoteAddr WHERE IpAddress='%s'",
                    $currentdatetime->format('Y-m-d H:i:s'),
                    $escapedAddr);
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (empty($row))
  {
    $insert = "INSERT INTO RemoteAddr (IpAddress) VALUES (" .
              "'" . $escapedAddr . "')";
    sqlExecute($insert);

    $remoteaddr = [
      'id' =>          sqlInsertId(),
      'blacklisted' => 0,
      'banned' =>      0,
    ];
  }
  else
  {
    $remoteaddr = [
      'id' =>          $row['Id'],
      'blacklisted' => $row['Blacklisted'],
      'banned' =>      $row['Banned'],
    ];
  }
  $remoteaddr['ipaddr'] = $addr;

  return $remoteaddr;
}

function actmonRemoteAddrTransaction()
{
  sqlBeginTransaction();
  $remoteaddr = actmonRemoteAddr();
  sqlCommitTransaction();

  return $remoteaddr;
}

function actmonSerializeVersion($version)
{
  // calculate version id
  $major = strtok($version, '.');
  $minor = strtok('.');
  $update = strtok('.');
  $build = strtok('.');
  return ($major << 28) | ($minor << 24) | ($update << 16) | $build;
}

function actmonAppVersionId($version)
{
  $serialized = actmonSerializeVersion($version);

  // try to find existing record
  $select = "SELECT Id FROM SetupVersion WHERE Label='" . $version . "'";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
//  $insert = empty($row);
  if (!empty($row))
  {
    $versionid = $row['Id'];
  }
  sqlFreeResult($result);

  // insert new record when not found
//  if ($insert)
  if (empty($versionid))
  {
    $insert = "INSERT INTO SetupVersion (Label, Serialized) VALUES (" .
//              $versionid . ", " .
              "'" . $version . "', " .
              $serialized . ")";
    sqlExecute($insert);

    $versionid = sqlInsertId();
  }

  return $versionid;
}

function actmonPurchase($source, $test = 0, $accountid = null)
{
  global $environment;
  global $request;

  // obtain Id of the purchase source
  $select = "SELECT Id FROM PurchaseSource WHERE Name='" . $source . "'";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  if (empty($row))
  {
    logError('Purchase source not found: ' . $name . ' (' . $source . ')');
    $environment->exitScript(500);
  }
  $sourceid = $row['Id'];
  logDebug("'" . $source . "' purchase source has " . $sourceid . " id");
  sqlFreeResult($result);

  // obtain purchase guid
  $purchaseguid = $environment->generateUuid();

  // create purchase record
  $datetime = $environment->getCurrentDateTime();
  $insert = "INSERT INTO Purchase (Guid, Timestamp, RemoteAddrId, AccountId, SourceId, Test) VALUES (" .
    "UNHEX('" . $purchaseguid . "'), " .
    "'" . $datetime->format('Y-m-d H:i:s') . "', ".
    $request['remoteaddrid'] . ", " .
    sqlNull($accountid) . ", " .
    $sourceid . ", " .
    $test . ")";
  sqlExecute($insert);

  logDebug('Purchase ' . $purchaseguid . ' created (source: ' . $source . ', test: ' . ($test ? 'true' : 'false') . ')');
  return $purchaseguid;
}

function actmonRedirect($url)
{
  header("Location: $url", TRUE, 307);
}

function actmonOSLabel($os, $architecture, $role, $major, $minor, $build): string
{
  // obtain operating system
  switch ($os) {
  case 'win': $label = 'Windows'; break;
  }
  $label .= ' ';

  switch ($role) {

  case 'wrk': // append workstation
    switch ($major) {

    case 5:
      switch ($minor) {
      case 1: $label .= 'XP'; break;
      }
      break;
  
    case 6:
      switch ($minor) {
      case 0: $label .= 'Vista'; break;
      case 1: $label .= '7';     break;
      case 2: $label .= '8';     break;
      case 3: $label .= '8.1';   break;
      }
      break;
  
    case 10:
      if ($build < 22000)
      {
        $label .= '10, build ' . $build;
        break;
      }
      return $label . '11';
  
    }
    break;
    
  case 'dc':
  case 'ser': // append server
    switch ($major) {

    case 5:
      switch ($minor) {
      case 1: $label .= 'Server 2003'; break;
      }
      break;
  
    case 6:
      switch ($minor) {
      case 0: $label .= 'Server 2008';    break;
      case 1: $label .= 'Server 2008 R2'; break;
      case 2: $label .= 'Server 2012';    break;
      case 3: $label .= 'Server 2012 R2'; break;
      }
      break;
  
    case 10:
      if ($build < 17763)
      {
        $label .= "Server 2016";
        break;
      }
      if ($build < 20348)
      {
        $label .= "Server 2019";
        break;
      }
      $label .= "Server 2022";
    }
    break;
    
  }
  
  // append architecture
  $label .= " ($architecture)";

  return $label;
}

function actmonOSVersionId($os)
{
  // obtain operating system version
  $mainos = strtok($os, ',');
  $architecture = strtok(',');
  $role = strtok(',');
  $major = strtok(',');
  $minor = strtok(',');
  $build = strtok(',');

  // currently just Windows
  $osid = 1;

  // obtain architecture id
  switch ($architecture) {
  case 'x86':     $architectureid = 1; break;
  case 'Itanium': $architectureid = 2; break;
  case 'x64':     $architectureid = 3; break;
  }

  // obtain role id
  switch ($role) {
  case 'wrk': $roleid = 1; break;
  case 'ser': $roleid = 2; break;
  case 'dc':  $roleid = 3; break;
  }

  sqlBeginTransaction();

  $select = 'SELECT Id, CorrectId FROM OSVersion WHERE ' .
            '(OSId=' . $osid . ') AND ' .
            '(ArchitectureId=' . $architectureid . ') AND ' .
            '(RoleId=' . $roleid . ') AND ' .
            '(Major=' . $major . ') AND ' .
            '(Minor=' . $minor . ') AND ' .
            '(Build=' . $build . ')';
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  if (!empty($row))
  {
    $osversionid = $row['Id'];
    $correctid = $row['CorrectId'];

    if (isset($correctid))
    {
      $osversionid = $correctid;
    }
  }
  sqlFreeResult($result);

  // insert new record when not found
  if (empty($osversionid))
  {
    $insert = "INSERT INTO OSVersion (Label, OSId, ArchitectureId, RoleId, Major, Minor, Build) VALUES (" .
              "'" . actmonOSLabel($mainos, $architecture, $role, $major, $minor, $build) . "', " .
              $osid . ", " .
              $architectureid . ", " .
              $roleid . ", " .
              $major . ", " .
              $minor . ", " .
              $build . ")";
    sqlExecute($insert);

    $osversionid = sqlInsertId();
  }

  sqlCommitTransaction();

  return $osversionid;
}

function actmonBin2Guid($bin)
{
  $hex = substr($bin, 0, 8);
  $hex .= '-';
  $hex .= substr($bin, 8, 4);
  $hex .= '-';
  $hex .= substr($bin, 12, 4);
  $hex .= '-';
  $hex .= substr($bin, 16, 4);
  $hex .= '-';
  $hex .= substr($bin, 20, 12);

  return $hex;
}

function actmonGuid2Bin($guid)
{
  return str_replace("-", "", $guid);
}

function actmonReplace(&$text, $params)
{
  if (!empty($params))
  {
    foreach ($params as $param => $replace)
    {
      $text = str_replace($param, $replace, $text);
    }
  }
}

function actmonIsVatIdValid($vatid)
{
  switch (strtoupper(substr($vatid, 0, 2))) {
  case 'AT': // Rakousko
  case 'BE': // Belgie
  case 'BG': // Bulharsko
  case 'CY': // Kypr
  case 'CZ': // Česká republika
  case 'DE': // Německo
  case 'DK': // Dánsko
  case 'EE': // Estonsko
  case 'EL': // Řecko
  case 'ES': // Španělsko
  case 'FI': // Finsko
  case 'FR': // Francie
  case 'GB': // Velká Británie
  case 'HR': // Chorvatsko
  case 'HU': // Maďarsko
  case 'IE': // Irsko
  case 'IT': // Itálie
  case 'LT': // Litva
  case 'LU': // Lucembursko
  case 'LV': // Lotyšsko
  case 'MT': // Malta
  case 'NL': // Nizozemsko
  case 'PL': // Polsko
  case 'PT': // Portugal
  case 'RO': // Rumunsko
  case 'SE': // Švédsko
  case 'SI': // Slovinsko
  case 'SK': // Slovensko
    return true;
  }

  return false;
}

function actmonLanguageId($lang)
{
  if (empty($lang))
  {
    $lang = "en";
  }

  switch ($lang) {

  case "en": $langid = 0; break;

  case "cs":
  case "cz": $langid = 1; break;

  }

  return $langid;
}

function actmonGenerateUuid()
{
  $data = openssl_random_pseudo_bytes(16);
  $data[6] = chr(ord($data[6]) & 0x0f | 0x40);    // set version to 0100
  $data[8] = chr(ord($data[8]) & 0x3f | 0x80);    // set bits 6-7 to 10
  return bin2hex($data);
//  return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($data), 4));
}

function actmonGetArrayValue($array, $name, $default=null)
{
  return array_key_exists($name, $array) ? $array[$name] : $default;
}

function actmonRemoveDirectory($path)
{
  $path .= "/";

  $items = scandir($path);
  foreach ($items as $item)
  {
    if (($item == '.') || ($item == '..'))
    {
      continue;
    }

    $itemPath = $path . $item;
    if (is_dir($itemPath))
    {
      actmonRemoveDirectory($itemPath);
    }
    else
    {
      unlink($itemPath);
    }
  }
  rmdir($path);
}

function actmonCleanupCacheTwig(): void
{
  global $environment;

  $path = $environment->getPathCacheTwig();
  $items = scandir($path);
  foreach ($items as $item)
  {
    if (($item == '.') || ($item == '..'))
    {
      continue;
    }

    $itemPath = $path . $item;
    if (is_dir($itemPath))
    {
      logInformation("Removing $itemPath directory");
      actmonRemoveDirectory($itemPath);
    }
  }
}

function actmonCleanupCacheSites(): void
{
  global $environment;

  $path = $environment->getPathCacheSites();
  $items = scandir($path);
  foreach ($items as $item)
  {
    if (($item == '.') || ($item == '..') || ($item == '.gitignore'))
    {
      continue;
    }

    $itemPath = $path . $item;
    if (is_dir($itemPath))
    {
      logInformation("Removing $itemPath directory");
      actmonRemoveDirectory($itemPath);
    }
    else
    {
      logInformation("Removing $itemPath file");
      unlink($itemPath);
    }
  }
}

function actmonIsEmail(string $email): bool
{
  return filter_var($email, FILTER_VALIDATE_EMAIL);
}

function actmonUninstallSurvey($product, $reason, $email, $comment, $resultid=null): void
{
  global $environment;
  global $request;

  $currentdatetime = $environment->getCurrentDateTime();

  $escapedEmail = sqlEscapeString($email);
  $escapedComment = sqlEscapeString($comment);
  $insert = sprintf("INSERT INTO SurveyUninstall(Timestamp, RemoteAddrId, Product, Reason, Email, Comment, SetupResultId) " .
                    "VALUES('%s', %d, '%s', '%s', %s, %s, %s)",
                    $currentdatetime->format('Y-m-d H:i:s'),
                    $request['remoteaddrid'],
                    sqlEscapeString($product),
                    sqlEscapeString($reason),
                    sqlNullString($escapedEmail),
                    sqlNullString($escapedComment),
                    sqlNull($resultid));
  sqlExecute($insert);

  // send e-mail notification when e-mail provided during the uninstall
  if (!empty($email))
  {
    $mail = "<!DOCTYPE html>\n" .
            "<html>\n" .
            "<head><meta http-equiv=\"Content-Type\" content=\"text/html; charset=utf-8\" /></head>\n" .
            "<body>\n" .
            "<p>$product</p>\n" .
            "<p>$email</p>\n" .
            "<p>$reason</p>\n" .
            "<p>$comment</p>\n" .
            "</body>\n" .
            "</html>\n";

    // TODO: use some template mechanism for mailing
    notificationMail('Uninstall comment', $mail);
  }
}
?>