<?php
/*
 *  URL helper functions
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once 'sql.php';

/*function urlScheme($schema)
{
  if (empty($schema))
  {
    $schema = "http";
  }
  $sqlschema = strtolower(sqlEscapeString($schema));

  $select = "SELECT Id FROM UrlSchema WHERE Name='" . $sqlschema . "'";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (empty($row))
  {
    $insert = "INSERT INTO UrlSchema (Name) VALUE (" .
              "'" . $sqlschema . "')";
    sqlExecute($insert);
    $schemaid = sqlInsertId();
  }
  else
  {
    $schemaid = $row['Id'];
  }
  return $schemaid;
}*/

function urlGetSiteHash($site)
{
  $hash = sha1($site);

  // TODO: use INSERT OR UPDATE
  $select = "SELECT HEX(Hash) FROM Site WHERE Hash=UNHEX('" . $hash . "')";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (empty($row))
  {
    $insert = "INSERT INTO Site (Hash, Dns) VALUE (" .
              "UNHEX('" . $hash . "'), " .
              "'" . sqlEscapeString($site) . "')";
    sqlExecute($insert);
  }

  return $hash;
}

/*function urlUrl($fullurl)
{
  $url = parse_url($fullurl);

  $schemeid = urlScheme($url['scheme']);
  $siteid =   urlSite($url['host']);

  return $urlid;
}*/

function urlSite($url)
{
  // obtain host component of the URL
  $components = parse_url($url);
  $site = $components['host'];
  if (empty($site))
  {
    $components = parse_url("http://" . $url);
    $site = $components['host'];
  }

  // we handle web site just in the lower case
  $site = strtolower($site);

  // remove "www." if present
  if (substr($site, 0, 4) == "www.")
  {
    $site = substr($site, 4);
  }

  return $site;
}

function urlSites($site)
{
  $number = 0;
  $subsite = strtok($site, ".");
  do {
//    logDebug($subsite);
    $components[++$number] = $subsite;
    $subsite = strtok(".");
  } while (!empty($subsite));

  for ($site = 0; $site < $number; $site++)
  {
    // create full site name
    $dns = "";
    for ($i = $site + 1; $i <= $number; $i++)
    {
      if (!empty($dns))
      {
        $dns .= ".";
      }
      $dns .= $components[$i];
    }

//    logDebug($site . ": " . $dns);
    $sites[$site] = $dns;
  }
  return $sites;
}

function urlCategorize($url)
{
  // obtain all sites
  $site = urlSite($url);
  $sites = urlSites($site);

  $i = 0;
  $dns = $sites[$i++];
  $ret['Site'] = $dns;
  do {
    logDebug($dns);
    $sitehash = sha1($dns);
    $select = "SELECT CategoryId FROM Site WHERE Hash=UNHEX('" . $sitehash . "')";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (!empty($row))
    {
      $ret['Site'] = $dns;
//      $row['SiteHash'] = $sitehash;
      $ret['CategoryId'] = $row['CategoryId'];
      break;
    }

    $dns = $sites[$i++];
  } while (!empty($dns));

  $sitehash = sha1($ret['Site']);
  $ret['SiteHash'] = $sitehash;

  // TODO: use INSERT OR UPDATE
  $hash = sha1($url);
  $select = "SELECT HEX(Hash) FROM UrlUnknown WHERE Hash=UNHEX('" . $hash . "')";
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (empty($row))
  {
    urlGetSiteHash($sites[0]);

    $insert = "INSERT INTO UrlUnknown (Hash, SiteHash, String) VALUES (" .
              "UNHEX('" . $hash . "'), " .
              "UNHEX('" . $sitehash . "'), " .
              "'" . sqlEscapeString($url) . "')";
    sqlExecute($insert);
  }

  return $ret;
}
?>
