<?php
/*
 *  Content template page
 *
 *  (c) Copyright 2020, ActivityMon Software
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

    $this->contentid = $parameters[0];
    $this->languageid = $parameters[1];

    //$this->texts['Content'] = '';
  }

  function title(): string
  {
    // TODO: create some localizable page title
    return '';//$this->texts['Content'];
  }

  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'save')
    {
      $title =    $environment->getParam('title');
      $template = $environment->getParam('template');

      $currentdatetime = $environment->getCurrentDateTime();
      $timestamp = $currentdatetime->format('Y-m-d H:i:s');

      $escapedTitle = sqlEscapeString($title);
      $escapedContent = sqlEscapeString($template);
      $insert = sprintf("INSERT INTO ContentTemplate(ContentId, LanguageId, Title, Content, Created, Changed) " .
                        "VALUES (%d, %d, '%s', '%s', '%s', '%s') " .
                        "ON DUPLICATE KEY UPDATE Title='%s', Content='%s', Changed='%s'",
                        $this->contentid,
                        $this->languageid,
                        $escapedTitle,
                        $escapedContent,
                        $timestamp,
                        $timestamp,
                        $escapedTitle,
                        $escapedContent,
                        $timestamp);
      sqlExecute($insert);

      // make sure the cache will be rebuilt
      actmonCleanupCacheSites();
      
      return true;
    }

    return parent::handleAdminAction($action);
  }
  
  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $select = sprintf("SELECT ct.Title, ct.Content AS Template " .
                      "FROM ContentTemplate ct " .
                      "WHERE ct.ContentId=%d AND ct.LanguageId%s",
                      $this->contentid,
                      empty($this->languageid) ? ' IS NULL' : "=$this->languageid");
    $result = sqlSelect($select);
    if ($row = sqlFetchRow($result))
    {
      $title =    $row['Title'];
      $template = $row['Template'];

      $template = [
        'content' =>  $this->contentid,
        'language' => $this->languageid,
        'title' =>    $title,
        'template' => $template,
      ];
    }
    else
    {
      $template = [];
    }
    sqlFreeResult($result);

/*    $contents = [];
    $select = "SELECT Id, Name FROM Content ORDER BY Name ASC";
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $id =   $row['Id'];
      $name = $row ['Name'];

      $content = [
        'id' =>   $id,
        'name' => $name
      ];
      array_push($contents, $content);
    }
    sqlFreeResult($result);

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

    $languages = [];
    $select = "SELECT Id, Name FROM Language ORDER BY Name ASC";
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $id =   $row['Id'];
      $name = $row ['Name'];

      $language = [
        'id' =>   $id,
        'name' => $name
      ];
      array_push($languages, $language);
    }
    sqlFreeResult($result);*/

    $args = [
      'template' => $template
    ];
    $output .= $this->renderTemplate('admin/content-template.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminContentPage($parameters);
?>