<?php
/*
 *  Frontend web sites page
 *
 *  (c) Copyright 2020 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminContentSites extends PageAdmin
{
  protected function generateAdminBody(): string
  {
    // generate list of uncategorized web sites
    $select = sprintf("SELECT s.Id AS id, HEX(s.Hash) AS hash, s.Dns AS dns, sf.PageTemplate AS template " .
                      "FROM SiteFrontend sf LEFT OUTER JOIN Site s ON sf.SiteId=s.Id " .
                      "ORDER BY Dns ASC");
    $args = [
      'sites' => $this->sqlQueryToArray($select),
    ];
    
    return $this->renderTemplate('admin/sites-frontend.html.twig', $args);
  }
}
$page = new PageAdminContentSites();
?>