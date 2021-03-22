<?php
/*
 *  Content node page
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminContentPage extends PageAdmin
{
  private $id = 0;

  public function __construct($parameters)
  {
    parent::__construct();

    $this->id = $parameters[0];
  }

  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'save')
    {
      $name =       $environment->getParam('name');
      $type =       $environment->getParam('type');
      $script =     $environment->getParam('script');
      $parameters = $environment->getParam('parameters');

      $escapedScript = sqlEscapeString($script);
      $update = sprintf("UPDATE Content SET Name='%s', Type=%d, Script=%s, Parameters=%d " .
                        "WHERE Id=%d",
                        sqlEscapeString($name),
                        $type,
                        empty($script) ? 'NULL' : "'$escapedScript'",
                        $parameters,
                        $this->id);
      sqlExecute($update);

      // make sure the cache will be rebuilt
      actmonCleanupCacheSites();

      return true;
    }

    if ($action == 'adduri')
    {
      $uri =        $environment->getParam('uri');
      $uritype =    $environment->getParam('type');
      $langid =     $environment->getParam('lang');
      $http =       $environment->getParam('http');
      $categoryid = $environment->getParam('category');

      $insert = sprintf("INSERT INTO ContentCategoryPath(ContentId, CategoryId, Path, LanguageId, PathType, Http) " .
                        "VALUES(%d, %d, '%s', %d, %d, %d)",
                        $this->id,
                        $categoryid,
                        sqlEscapeString($uri),
                        $langid,
                        $uritype,
                        empty($http) ? 0 : 1);
      sqlExecute($insert);

      // make sure the cache will be rebuilt
      actmonCleanupCacheSites();

      return true;
    }

    if ($action == 'deltemplate')
    {
      $template = $environment->getParam('template');

      $delete = sprintf("DELETE FROM ContentTemplate WHERE Id=%d",
                        $template);
      sqlExecute($delete);

       // make sure the cache will be rebuilt
      actmonCleanupCacheSites();

      return true;
    }

    if ($action == 'delpath')
    {
      $path = $environment->getParam('path');

      $delete = sprintf("DELETE FROM ContentCategoryPath WHERE Id=%d",
                        $path);
      sqlExecute($delete);

       // make sure the cache will be rebuilt
      actmonCleanupCacheSites();

      return true;
    }

    if ($action == 'delete')
    {
      // start transaction
      sqlBeginTransaction();

      $delete = sprintf("DELETE FROM ContentTemplate WHERE ContentId=%d",
                        $this->id);
      sqlExecute($delete);

      $delete = sprintf("DELETE FROM ContentCategoryPath WHERE ContentId=%d",
                        $this->id);
      sqlExecute($delete);

      $delete = sprintf("DELETE FROM Content WHERE Id=%d",
                        $this->id);
      sqlExecute($delete);

      // commit transaction
      sqlCommitTransaction();

      // make sure the cache will be rebuilt
      actmonCleanupCacheSites();

      // generate redirect to the content page
      $url = "https://" . $environment->getHttpHost() . path('AdminContent');
      throw new RedirectException($url);
    }

    return parent::handleAdminAction($action);
  }
  
  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $select = sprintf("SELECT c.Name, c.Type, c.Script, c.Parameters " .
                      "FROM Content c " .
                      "WHERE c.Id=%d",
                      $this->id);
    $result = sqlSelect($select);
    if ($row = sqlFetchRow($result))
    {
      $name =       $row['Name'];
      $type =       $row['Type'];
      $script =     $row['Script'];
      $parameters = $row['Parameters'];

      $content = [
        'id' =>         $this->id,
        'name' =>       $name,
        'type' =>       $type,
        'script' =>     $script,
        'parameters' => $parameters,
      ];
    }
    sqlFreeResult($result);

    $templates = [
      0 => [],
      1 => [],
      2 => []
    ];
    $select = sprintf("SELECT ct.Id, l.Name AS Language, ct.LanguageId, Title, Created, Changed " .
                      "FROM ContentTemplate ct LEFT OUTER JOIN Language l ON ct.LanguageId=l.Id " .
                      "WHERE ContentId=%d " .
                      "ORDER BY LanguageId ASC",
                      $this->id);
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $id =         $row['Id'];
      $language =   $row['Language'];
      $languageid = $row['LanguageId'];
      $title =      $row['Title'];
      $created =    $row['Created'];
      $changed =    $row['Changed'];

      if (empty($languageid))
      {
        $languageid = 0;
      }

      $template = [
        'id' =>         $id,
        'language' =>   $language,
        'languageid' => $languageid,
        'title' =>      $title,
        'created' =>    $created,
        'changed' =>    $changed,
      ];
      $templates[$languageid] = $template;
    }
    sqlFreeResult($result);

    $paths = [];
    $select = sprintf("SELECT ccp.Id, ccp.Path, l.Name AS Language, ccp.LanguageId, ccp.Published, cc.Name AS Category, " .
                      "ccp.CategoryId, ccp.PathType " .
                      "FROM ContentCategoryPath ccp LEFT OUTER JOIN Language l ON ccp.LanguageId=l.Id " .
                      "LEFT OUTER JOIN ContentCategory cc ON ccp.CategoryId=cc.Id " .
                      "WHERE ContentId=%d " .
                      "ORDER BY Language ASC, ccp.Path ASC",
                      $this->id);
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $id =         $row['Id'];
      $uri =        $row['Path'];
      $uritype =    $row['PathType'];
      $language =   $row['Language'];
      $published =  $row['Published'];
      $category =   $row['Category'];
      $categoryid = $row['CategoryId'];

      $path = [
        'id' =>         $id,
        'uri' =>        $uri,
        'uritype' =>    $uritype,
        'language' =>   $language,
        'published' =>  $published,
        'category' =>   $category,
        'categoryid' => $categoryid,
      ];
      array_push($paths, $path);
    }
    sqlFreeResult($result);

    $args = [
      'content' =>    $content,
      'templates' =>  $templates,
      'paths' =>      $paths,
      'categories' => $this->getCategories(),
    ];
    $output .= $this->renderTemplate('admin/content-node.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminContentPage($parameters);
?>