<?php
/*
 *  Content categorie details page
 *
 *  (c) Copyright 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminContentCategory extends PageAdmin
{
  private $categoryid = 0;

  public function __construct($parameters)
  {
    parent::__construct();

    $this->categoryid = $parameters[0];
  }
  
  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $select = sprintf("SELECT Name FROM ContentCategory WHERE Id=%d",
                      $this->categoryid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);
    $name = $row['Name'];

    $select = sprintf("SELECT ccp.Id, ccp.Path, ccp.Published, c.Id AS ContentId, c.Name AS ContentName, " .
                      "ccp.PathType, ccp.LanguageId " .
                      "FROM ContentCategoryPath ccp LEFT OUTER JOIN Content c ON ccp.ContentId=c.Id " .
                      "WHERE CategoryId=%d " .
                      "ORDER BY Path ASC, ContentName ASC",
                      $this->categoryid);
    $result = sqlSelect($select);

    $paths = [];
    while ($row = sqlFetchRow($result))
    {
      $id =          $row['Id'];
      $type =        $row['PathType'];
      $published =   $row['Published'];
      $uri =         $row['Path'];
      $contentid =   $row['ContentId'];
      $contentname = $row['ContentName'];
      $languageid =  $row['LanguageId'];

      $path = [
        'id' =>          $id,
        'type' =>        $type,
        'published' =>   $published,
        'uri' =>         "/$uri",
        'contentid' =>   $contentid,
        'contentname' => $contentname,
        'languageid' =>  $languageid,
      ];
      array_push($paths, $path);
    }
    sqlFreeResult($result);

    $args = [
      'name' =>  $name,
      'paths' => $paths
    ];
    $output .= $this->renderTemplate('admin/content-category.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminContentCategory($parameters);
?>