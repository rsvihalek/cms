<?php
/*
 *  Frontend web sites page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminContentSites extends PageAdmin
{
/*  public function handleAction($action)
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
  }*/
  
  protected function generateAdminBody(): string
  {
    // generate list of uncategorized web sites
    $sites = [];
    $select = sprintf("SELECT s.Id, HEX(s.Hash) AS Hash, s.Dns, sf.PageTemplate " .
                      "FROM SiteFrontend sf LEFT OUTER JOIN Site s ON sf.SiteId=s.Id " .
                      "ORDER BY Dns ASC");
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $siteid =   $row['Id'];
      $hash =     $row['Hash'];
      $dns =      $row['Dns'];
      $template = $row['PageTemplate'];

      $site = [
        'id' =>        $siteid,
        'hash' =>      $hash,
        'dns'  =>      $dns,
        'template'  => $template,
      ];
      array_push($sites, $site);
    }
    sqlFreeResult($result);

    $args = [
      'sites' => $sites,
    ];
    return $this->renderTemplate('admin/sites-frontend.html.twig', $args);
  }
}
$page = new PageAdminContentSites();
?>