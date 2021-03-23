<?php
/*
 *  Frontend web site page
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminContentSite extends PageAdmin
{
  private $site = '';
  private $siteid = 0;

  public function __construct($parameters)
  {
    parent::__construct();

    $this->site = $parameters[0];
  }

  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'addcategory')
    {
      $categoryid = $environment->getParam('category');
      $priority =   $environment->getParam('priority');

      $this->getSiteId();

      $insert = sprintf("INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) " .
                        "VALUES (%d, %d, %d)",
                        $this->siteid,
                        $priority,
                        $categoryid);
      sqlExecute($insert);

      // make sure the cache will be rebuilt
      actmonCleanupCacheSites();

      return true;
    }

    if ($action == 'delcategory')
    {
      $categoryid = $environment->getParam('category');

      $delete = sprintf("DELETE FROM SiteFrontendCategory " .
                        "WHERE Id=%d",
                        $categoryid);
      sqlExecute($delete);

      // make sure the cache will be rebuilt
      actmonCleanupCacheSites();

      return true;
    }

    return parent::handleAdminAction($action);
  }

  private function getSiteId(): void
  {
    if (empty($this->siteid))
    {
      // generate list of uncategorized web sites
      $select = sprintf("SELECT s.Id " .
                        "FROM SiteFrontend sf LEFT OUTER JOIN Site s ON sf.SiteId=s.Id " .
                        "WHERE s.Dns='%s'",
                        sqlEscapeString($this->site));
      $result = sqlSelect($select);
      if ($row = sqlFetchRow($result))
      {
        $this->siteid = $row['Id'];
      }
      sqlFreeResult($result);
    }
  }

  protected function generateAdminBody(): string
  {
    $this->getSiteId();
    if (empty($this->siteid))
    {
      $website = [];
    }
    else
    {
      $categories = [];
      $select = sprintf("SELECT cc.Id, sfc.Id AS SiteCategoryId, cc.Name, sfc.Priority " .
                        "FROM SiteFrontendCategory sfc LEFT OUTER JOIN ContentCategory cc ON sfc.CategoryId=cc.Id " .
                        "WHERE sfc.SiteId=%d " .
                        "ORDER BY Priority ASC",
                        $this->siteid);
      $catresult = sqlSelect($select);
      while ($catrow = sqlFetchRow($catresult))
      {
        $catid =     $catrow['Id'];
        $sitecatid = $catrow['SiteCategoryId'];
        $name =      $catrow['Name'];
        $priority =  $catrow['Priority'];

        $category = [
          'id' =>        $catid,
          'sitecatid' => $sitecatid,
          'name' =>      $name,
          'priority' =>  $priority,
        ];
        array_push($categories, $category);
      }
      sqlFreeResult($catresult);

      $website = [
        'id' =>         $this->siteid,
        'categories' => $categories
      ];
    }

    $args = [
      'website' =>    $website,
      'categories' => $this->getCategories(),
    ];
    return $this->renderTemplate('admin/site-frontend.html.twig', $args);
  }
}
$page = new PageAdminContentSite($parameters);
?>