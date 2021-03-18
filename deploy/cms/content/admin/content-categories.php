<?php
/*
 *  Content categories page
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminContentCategories extends PageAdmin
{
  public function __construct()
  {
    parent::__construct();
  }
  
  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'create')
    {
      $name =     $environment->getParam('name');
      $copyfrom = $environment->getParam('from');

      // create new content category record
      $insert = sprintf("INSERT INTO ContentCategory (Name) " .
                        "VALUES ('%s')",
                        sqlEscapeString($name));
      sqlExecute($insert);
      $categoryid = sqlInsertId();

      // copy paths from existing content category
      if (!empty($copyfrom))
      {
        $insert = sprintf("INSERT INTO ContentCategoryPath (CategoryId, Path, ContentId, LanguageId, Published, PathType, Http) " .
                          "SELECT %d, Path, ContentId, LanguageId, Published, PathType, Http FROM ContentCategoryPath WHERE CategoryId=%d",
                          $categoryid,
                          $copyfrom);
        sqlExecute($insert);
      }

      $uri = path('AdminContentCategory') . "/" . $categoryid;
      throw new RedirectException($uri);
    }

    if ($action == 'delete')
    {
      $category = $environment->getParam('category');

      sqlBeginTransaction();

      // delete category paths
      $delete = sprintf("DELETE FROM ContentCategoryPath WHERE CategoryId=%d",
                        $category);
      sqlExecute($delete);

      // delete category announcements
      $delete = sprintf("DELETE FROM Announcement WHERE CategoryId=%d",
                        $category);
      sqlExecute($delete);

      // delete main category record
      $delete = sprintf("DELETE FROM ContentCategory WHERE Id=%d",
                        $category);
      sqlExecute($delete);

      sqlCommitTransaction();

      return true;
    }

    // call parent implementation
    return parent::handleAdminAction($action);
  }

  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $categories = [];
    $select = "SELECT Id, Name FROM ContentCategory ORDER BY Name ASC";
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $id =   $row['Id'];
      $name = $row ['Name'];

      $category = [
        'id' =>   $id,
        'name' => $name
      ];
      array_push($categories, $category);
    }
    sqlFreeResult($result);

    $args = [
      'categories' => $categories
    ];
    $output .= $this->renderTemplate('admin/content-categories.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminContentCategories();
?>