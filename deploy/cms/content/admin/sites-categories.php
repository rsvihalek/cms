<?php
/*
 *  Sites categories page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminWebSites extends PageAdmin
{
  public function handleAction($action)
  {
    global $environment;

    if ($action == 'assign')
    {
      $siteUuid =     $environment->getParam('site');
      $categoryUuid = $environment->getParam('cagetory');

      logDebug("Site: $siteUuid");
      logDebug("Category: $categoryUuid");

      $update = sprintf("UPDATE Site SET CategoryId=%d WHERE Hash=0x%s",
                        $categoryUuid,
                        $siteUuid);
      sqlExecute($update);

      return true;
    }

    return parent::handleAction($action);
  }
  
  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();
    
    // generate list of uncategorized web sites
    $sites = [];
    $select = "SELECT HEX(Hash) AS Hash, Dns FROM Site WHERE CategoryId IS NULL ORDER BY Dns ASC";
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $hash = $row['Hash'];
      $dns =  $row['Dns'];

      $site = [
        'hash' => $hash,
        'dns'  => $dns
      ];
      array_push($sites, $site);
    }
    sqlFreeResult($result);

    // generate list of web sites categories
    $categories = [];
    $result = $this->categoriesList();
    while ($row = sqlFetchRow($result))
    {
      $id =     $row['Id'];
      $first =  $row['FirstLabel'];
      $second = $row['SecondLabel'];

      if (empty($second))
      {
        $label = $first;
      }
      else
      {
        $label = "&nbsp;&nbsp;&nbsp;" . $second;
      }

      $category = [
        'id' =>    $id,
        'label' => $label
      ];
      array_push($categories, $category);
    }
    sqlFreeResult($result);

    $args = [
      'sites' =>      $sites,
      'categories' => $categories
    ];
    $output .= "\n" . $this->renderTemplate('admin/sites-categories.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminWebSites();
?>