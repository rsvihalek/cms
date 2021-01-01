<?php
/*
 *  Frontend helper functions
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/db.php');

function frontendRedirect($title, $redirecturl)
{
  global $environment;
  
  $head = '<meta http-equiv="Refresh" content="0; url=' . $redirecturl . '" />\n';
  frontendHeader($title);

  echo('<p>Please follow <a href="' . $redirecturl . '">this link</a>.</p>');

  frontendFooter();
  $environment->exitScript(307);
}

function frontendNews($visibility, $langid)
{
  global $site;

  $select = sprintf("SELECT Created, Text FROM Announcement " .
                    "WHERE CategoryId IN (SELECT CategoryId FROM SiteFrontendCategory WHERE SiteId=%d) " .
                    "AND LanguageId=%s AND Visible=%d " .
                    "ORDER BY Created DESC",
                    $site['id'],
                    $langid,
                    $visibility);
  $result = sqlSelect($select);
 
  $block = '';
  $row = sqlFetchRow($result);
  while (!empty($row))
  {
    // retrieve announcement data
    $date = $row['Created'];
    $text = $row['Text'];

    $created = frontendDate($date, $langid);

    $block .= "<p>$created $text</p>" . PHP_EOL;

    $row = sqlFetchRow($result);
  }
  sqlFreeResult($result);

  return $block;
}

function frontendMoney($money, $langid = null, $currencyId = 1)
{
  global $session;

  if (!isset($langid))
  {
    $langid = $session['langid'];
  }

  switch ($currencyId) {

  default:
    logError("Unknown currency id: $currencyId");
    // continue

  case 1: $currency = 'Kč'; break;
  case 2: $currency = '€';  break;

  }

  switch ($langid) {

  default:
  case 1: return number_format($money, 2, ',', ' ') . " $currency";

  case 2: return number_format($money, 2, '.', ',') . " $currency";
    
  }
}

function frontendQuantity($quantity, $langid = null)
{
  global $session;

  if (!isset($langid))
  {
    $langid = $session['langid'];
  }

  switch ($langid) {

  case 0: return number_format($quantity, 0, '.', ',');

  default:
  case 1: return number_format($quantity, 0, ',', ' ');

  }
}

function frontendSize($size, $langid = null): string
{
  global $session;

  if (!isset($langid))
  {
    $langid = $session['langid'];
  }
  // TODO: handle multiple languages
  $decimal = ',';
  $thousands = ' ';

  $unit = ' B';
  if ($size < 1000)
  {
    return sprintf("%u%s", $size, $unit);
  }
  $size /= 1024;

  $unit = ' kB';
  if ($size < 10)
  {
    return number_format($size, 2, $decimal, $thousands) . $unit;
  }

  if ($size < 1000)
  {
    return sprintf("%u%s", $size, $unit);
  }
  $size /= 1024;

  $unit = ' MB';
  if ($size < 10)
  {
    return number_format($size, 2, $decimal, $thousands) . $unit;
  }

  if ($size < 1000)
  {
    return sprintf("%u%s", $size, $unit);
  }
  $size /= 1024;

  $unit = ' GB';
  if ($size < 10)
  {
    return number_format($size, 2, $decimal, $thousands) . $unit;
  }

    return sprintf("%u%s", $size, $unit);
}

function frontendDate($date, $langid = null): string
{
  global $session;

  if (empty($date))
  {
    return '';
  }

  if (!isset($langid))
  {
    $langid = $session['langid'];
  }

  $year =  strtok($date, '-');
  $month = strtok('-');
  $day =   strtok('-');

  switch ($langid) {

  case 1: // czech
    return $day . '.' . $month . '. ' . $year;

  case 2: // english
    return $month . '/' . $day . '/' . $year;

  }
}

function frontendUnits($quantity, $unit): string
{
  switch ($unit) {
    case 1: $unitname = 'Computer'; break;
    case 2: $unitname = 'User';     break;
  }
  if ($quantity == 1)
  {
    $unitname .= '1';
  }
  else if ($quantity < 5)
  {
    $unitname .= '2';
  }
  else
  {
    $unitname .= '5';
  }
  return $unitname;
}

function frontendDuration($duration)
{
  $seconds = $duration % 60;
  $duration /= 60;
  $minutes = $duration % 60;
  $duration /= 60;
  $hours = $duration % 60;
  $days = intval($duration / 24);

  $str = '';
  if ($days > 0)
  {
    $str .= $days . " ";
  }
  $str .= $hours . ":" . $minutes . ":" . $seconds;
  return $str;
}

function frontendLoadHtml(&$html, $langid = null): void
{
  global $session;

  if (sizeof($html) == 0)
  {
    return;
  }

  if (is_null($langid))
  {
    $langid = $session['langid'];
  }

  // create loading query
  $names = "";
  foreach ($html as $name => $content)
  {
    if (!empty($names))
    {
      $names .= ",";
    }
    $names .= "'" . $name . "'";
  }

  $select = "SELECT Name, Content FROM Html WHERE Name IN (" . $names . ") AND " .
            "((LanguageId=" . $langid . ") OR (LanguageId IS NULL))";
  $result = sqlSelect($select);

  while ($row = sqlFetchRow($result))
  {
    $name =    $row['Name'];
    $content = $row['Content'];

    $html[$name] = $content;
  }
  sqlFreeResult($result);

  frontendWarnEmpty($html);
}

function frontendAntivirGuides()
{
  // load HTML for antiviruses guides
  $html = [
    'avast' => '',
    'avg'   => '',
    'nav'   => '',
    'cis'   => ''
  ];
  frontendLoadHtml($html);
  return $html;
}

function frontendResolveLinks(array &$links, int $langid): void
{
  // create loading query
  $names = "";
  foreach ($links as $name => $link)
  {
    if (!empty($names))
    {
      $names .= ",";
    }
    $names .= "'" . $name . "'";
  }

  $languages = [
    1 => 'cs',
    2 => 'en'
  ];

  $select = sprintf("SELECT c.Name, ccp.Path, ccp.LanguageId FROM " .
                    "Content c LEFT OUTER JOIN ContentCategoryPath ccp ON ((c.Id = ccp.ContentId) AND (LanguageId=%d OR (LanguageId IS NULL))) " .
                    "WHERE ccp.PathType=%d AND c.Name IN (%s)",
                    $langid,
                    1, // primary content path
                    $names);
  $result = sqlSelect($select);

  while ($row = sqlFetchRow($result))
  {
    $name =   $row['Name'];
    $path =   $row['Path'];
    $langid = $row['LanguageId'];

    if (array_key_exists($langid, $languages))
    {
      $path = '/' . $languages[$langid] . '/' . $path;
    }
    else
    {
      $path = '/' . $path;
    }

    $links[$name] = $path;
  }
  sqlFreeResult($result);
}

function frontendWarnEmpty($texts): void
{
  $empty = [];
  foreach($texts as $key => $value)
  {
    if (empty($value))
    {
      array_push($empty, $key);
    }
  }

  if (count($empty) > 0)
  {
    logWarning("There are empty keys: " . join(", ", $empty));
  }
}
?>