<?php
/*
 *  Update check script
 *
 *  (c) Copyright 2018 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../../script.php');

class ScriptUpdate extends Script
{
  public function invoke()
  {
    global $environment;
    global $request;

    // allow access just for 
    $useragent = $environment->getHttpUserAgent();
    if ($useragent != 'ActivityMon')
    {
      $log = 'Access denied, user agent is not ActivityMon: ' . $useragent;
      if ($request['bot'])
      {
        logInformation($log);
      }
      else
      {
        logWarning($log);
      }
      $environment->exitScript(401);
    }

    // load update version info from the query string
    $version = $environment->getParam('version');
    $lang =    $environment->getParam('lang');

    $this->setHttpHeader('Content-type: application/xml');

    // handle obsolete versions, there was no version specification in the query string
    if (empty($version))
    {
      // TODO: this should be obtained from the database
      $appversion="2.0.3.155";

      $xml = "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\" ?>\n";
      if ($lang == "cz")
      {
        $xml .= "<UpdateInfo version=\"0\">\n" . 
                "  <PackageUrl version=\"" . $appversion . "\" file=\"ActivityMonCommercialCZ.exe\">http://downloads.activitymon.com/ActivityMonCommercialCZ.exe</PackageUrl>\n" .
                "</UpdateInfo>";
      }
      else
      {
        $xml .= "<UpdateInfo version=\"0\">\n" . 
                "  <PackageUrl version=\"" . $appversion . "\" file=\"ActivityMonCommercialEN.exe\">http://downloads.activitymon.com/ActivityMonCommercialEN.exe</PackageUrl>\n" .
                "</UpdateInfo>";
      }
    }

    // current update check version 
    else if ($version == 1)
    {
      // load update request
      $src =         $environment->getParam('src');
      $product =     $environment->getParam('product');
      $os =          $environment->getParam('os');
      $appver =      $environment->getParam('appver');
      $fingerprint = $environment->getParam('fp');
      $guid =        $environment->getParam('guid');
      $act =         $environment->getParam('act');
      $cn =          $environment->getParam('cn');
      $akh =         $environment->getParam('akh');
      $nav =         $environment->getParam('nav');
      $nis =         $environment->getParam('nis');
      $n360 =        $environment->getParam('n360');
      $nss =         $environment->getParam('nss');
      $ngc =         $environment->getParam('ngc');
      $avast =       $environment->getParam('avast');
      $avg =         $environment->getParam('avg');
      $eset =        $environment->getParam('eset');
      $sedpc =       $environment->getParam('sedpc');
      $avira =       $environment->getParam('avira');
      $bitd =        $environment->getParam('bitd');
      $wdf =         $environment->getParam('wdf');

      // commercial product is the default one
      if (empty($product))
      {
        $product = "commercial";
      }

      // obtain language identifier
      $langid = 2;
      if (!empty($lang))
      {
        $select = sprintf("SELECT Id, AliasId FROM Language WHERE Name='%s'",
                          sqlEscapeString($lang));
        $result = sqlSelect($select);

        $row = sqlFetchRow($result);
        if (!empty($row))
        {
          $aliasid = $row['AliasId'];
          $langid = empty($aliasid) ? $row['Id'] : $aliasid;
        }
        sqlFreeResult($result);
      }

      // obtain product identifier
      $select = "SELECT Id, AliasId FROM SetupProduct WHERE Name='" . $product . "'";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        $productid = $row['Id'];
        $aliasid = $row['AliasId'];

        if (isset($aliasid))
        {
          $productid = $aliasid;
        }
      }
      sqlFreeResult($result);

      // terminate processing for unknown product
      if (empty($productid))
      {
        logWarning("Update for unknown product requested: " . $product);
        // TODO: send warning e-mail
        $environment->exitScript(400);
      }

      // obtain XML for the update
      $select = "SELECT srf.Id, srf.SetupXml FROM SetupReleaseFile srf LEFT OUTER JOIN SetupRelease sr ON srf.SetupReleaseId=sr.Id " .
                "WHERE sr.Published=1 AND sr.SetupProductId=" . $productid . " AND srf.LanguageId=" . $langid . " " .
                "ORDER BY sr.Released DESC LIMIT 1";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        $setupreleaseid = $row['Id'];
        $xml = $row['SetupXml'];
      }
      sqlFreeResult($result);

      // check for not available released update
      if (empty($xml))
      {
        logWarning("No released update available for requested valid product: " . $product);
        // TODO: send warning e-mail
        $environment->exitScript(400);
      }

      // store update information
      $insert = "INSERT INTO UpdateRequest (RemoteAddrId, SetupReleaseFileId, MachineFingerprint, InstallationGuid, " .
                "AppVersionId, Source, Activation, CustomerNo, Hash, OSVersionId, " .
                "nav, nis, n360, nss, ngc, avast, avg, eset, sedpc, avira, bitd, wdf) " .
                "VALUES (" .
                $request['remoteaddrid'] . ", " .
                $setupreleaseid . ", " .
                (empty($fingerprint) ? "NULL" : "UNHEX('" . $fingerprint . "')") . ", " .
                "UNHEX(REPLACE('" . $guid . "', '-', '')), " .
                (empty($appver) ? "NULL" : actmonAppVersionId($appver)) . ", " . 
                sqlNullString($src) . ", " .
                (empty($act) ? "NULL" : ("UNHEX(REPLACE('" . $act . "', '-', ''))")) . ", " .
                sqlNull($cn) . ", " .
                sqlNull($akh) . ", " .
                (empty($os) ? "NULL" : actmonOSVersionId($os)) . ", " .
                sqlNull($nav) . ", " .
                sqlNull($nis) . ", " .
                sqlNull($n360) . ", " .
                sqlNull($nss) . ", " .
                sqlNull($ngc) . ", " .
                sqlNull($avast) . ", " .
                sqlNull($avg) . ", " .
                sqlNull($eset) . ", " .
                sqlNull($sedpc) . ", " .
                sqlNull($avira) . ", " .
                sqlNull($bitd) . ", " .
                sqlNull($wdf) . ")";
      sqlExecute($insert);
    }

    // send obtained XML to the client
    $this->appendToOutput($xml);
    logInformation('Update request successfully handled');
  }
}
function scriptCreate()
{
  return new ScriptUpdate();
}

scriptProcess();
?>