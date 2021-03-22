<?php
/*
 *  Content template page
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminContentPage extends PageAdmin
{
  public function __construct($parameters)
  {
    parent::__construct();

    $this->contentid = intval($parameters[0]);
    $this->languageid = intval($parameters[1]);
  }

  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'save')
    {
      $title =      $environment->getParam('title');
      $template =   $environment->getParam('template');
      $mimetypeid = $environment->getParam('mime');

      $currentdatetime = $environment->getCurrentDateTime();
      $timestamp = $currentdatetime->format('Y-m-d H:i:s');

      $escapedTitle = sqlNullString(sqlEscapeString($title));
      $escapedContent = sqlEscapeString($template);
      $mimetypeid = sqlNull($mimetypeid);
      $insert = sprintf("INSERT INTO ContentTemplate(ContentId, LanguageId, Title, Content, Created, Changed, MimeTypeId) " .
                        "VALUES (%d, %d, %s, '%s', '%s', '%s', %s) " .
                        "ON DUPLICATE KEY UPDATE Title=%s, Content='%s', Changed='%s', MimeTypeId=%s",
                        $this->contentid,
                        $this->languageid,
                        $escapedTitle,
                        $escapedContent,
                        $timestamp,
                        $timestamp,
                        $mimetypeid,
                        $escapedTitle,
                        $escapedContent,
                        $timestamp,
                        $mimetypeid);
      sqlExecute($insert);

      // make sure the cache will be rebuilt
      actmonCleanupCacheSites();
      
      return true;
    }

    return parent::handleAdminAction($action);
  }
  
  protected function generateAdminBody(): string
  {
    $select = sprintf("SELECT ct.Title, ct.Content AS Template, c.Name AS Content, l.Name AS Language, ct.MimeTypeId " .
                      "FROM ContentTemplate ct LEFT OUTER JOIN Content c ON ct.ContentId=c.Id " .
                      "LEFT OUTER JOIN Language l ON ct.LanguageId=l.Id " .
                      "WHERE ct.ContentId=%d AND ct.LanguageId=%d",
                      $this->contentid,
                      $this->languageid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if ($row)
    {
      $title =       $row['Title'];
      $template =    $row['Template'];
      $contentname = $row['Content'];
      $language =    $row['Language'];
      $mimetypeid =  $row['MimeTypeId'];

      $template = [
        'id' =>         $this->contentid,
        'langid' =>     $this->languageid,
        'lang' =>       $language,
        'content' =>    $contentname,
        'title' =>      $title,
        'template' =>   $template,
        'mimetypeid' => (empty($mimetypeid) ? 0 : $mimetypeid),
      ];
    }
    else
    {
      $template = [
        'mimetypeid' => 0
      ];

      $select = sprintf("SELECT Name FROM Content c WHERE c.Id=%d",
                        $this->contentid);
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if ($row)
      {
        $template['content'] = $row['Name'];
      }

      $select = sprintf("SELECT Name FROM Language l WHERE l.Id=%d",
                        $this->languageid);
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if ($row)
      {
        $template['lang'] =   $row['Name'];
        $template['langid'] = $this->languageid;
      }
    }

    $mimetypes = [];
    $mimetype = [
      'id' =>   0,
      'name' => null,
      'mime' => null,
    ];
    array_push($mimetypes, $mimetype);

    $select = sprintf("SELECT Id, Name, Mime FROM FileType ORDER BY Mime ASC");
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $id =   $row['Id'];
      $name = $row['Name'];
      $mime = $row['Mime'];

      $mimetype = [
        'id' =>   $id,
        'name' => $name,
        'mime' => $mime,
      ];
      array_push($mimetypes, $mimetype);
    }
    sqlFreeResult($result);

    $args = [
      'template' =>  $template,
      'mimetypes' => $mimetypes
    ];
    return $this->renderTemplate('admin/content-template.html.twig', $args);
  }
}
$page = new PageAdminContentPage($parameters);
?>