<?php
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
    $select = sprintf("SELECT s.Id, HEX(s.Hash) AS Hash, s.Dns " .
                      "FROM SiteFrontend sf LEFT OUTER JOIN Site s ON sf.SiteId=s.Id " .
                      "ORDER BY Dns ASC");
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $siteid = $row['Id'];
      $hash =   $row['Hash'];
      $dns =    $row['Dns'];

      $categories = [];
      $select = sprintf("SELECT sfc.Id, cc.Name, sfc.Priority " .
                        "FROM SiteFrontendCategory sfc LEFT OUTER JOIN ContentCategory cc ON sfc.CategoryId=cc.Id " .
                        "WHERE sfc.SiteId=%d " .
                        "ORDER BY Priority ASC",
                        $siteid);
      $catresult = sqlSelect($select);
      while ($catrow = sqlFetchRow($catresult))
      {
        $catid =    $catrow['Id'];
        $name =     $catrow['Name'];
        $priority = $catrow['Priority'];

        $category = [
          'id' =>       $catid,
          'name' =>     $name,
          'priority' => $priority,
        ];
        array_push($categories, $category);
      }
      sqlFreeResult($catresult);

      $site = [
        'id' =>         $siteid,
        'hash' =>       $hash,
        'dns'  =>       $dns,
        'categories' => $categories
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