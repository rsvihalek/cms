<?php
/*
 *  Web resource details page
 *
 *  (c) Copyright 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminWebResource extends PageAdmin
{
  private $resourceid = 0;

  public function __construct($parameters)
  {
    parent::__construct();

    $this->resourceid = $parameters[0];
  }
  
  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'publish')
    {
      $version =  $environment->getParam('version');
      $released = $environment->getParam('released');
      $size =     $environment->getParam('size');
      $url =      $environment->getParam('url');

      $versionid = actmonAppVersionId($version);

      $insert = sprintf("INSERT INTO ResourceFile (ResourceId, VersionId, Released, Size, Url, Published) " .
                        "VALUES (%d, %d, '%s', %d, '%s', %d)",
                        $this->resourceid,
                        $versionid,
                        sqlEscapeString($released),
                        $size,
                        sqlEscapeString($url),
                        1);
      sqlExecute($insert);

      return true;
    }

    // call parent implementation
    return parent::handleAdminAction($action);
  }

  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $select = sprintf("SELECT Name FROM Resource WHERE Id=%d",
                      $this->resourceid);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);
    $name = $row['Name'];

    $select = sprintf("SELECT rf.Id, sv.Label AS Version, rf.Released, rf.Size, rf.Url, rf.Published " .
                      "FROM ResourceFile rf LEFT OUTER JOIN SetupVersion sv ON rf.VersionId=sv.Id " .
                      "WHERE rf.ResourceId=%d " .
                      "ORDER BY sv.Serialized DESC",
                      $this->resourceid);
    $result = sqlSelect($select);

    $files = [];
    while ($row = sqlFetchRow($result))
    {
      $id =          $row['Id'];
      $version =     $row['Version'];
      $published =   $row['Published'];
      $url =         $row['Url'];
      $size =        $row['Size'];
      $released =    $row['Released'];

      $file = [
        'id' =>          $id,
        'version' =>        $version,
        'published' =>   $published,
        'url' =>         $url,
        'size' =>        frontendSize($size),
        'released' =>    frontendDateTime($released),
      ];
      array_push($files, $file);
    }
    sqlFreeResult($result);

    $args = [
      'name' =>  $name,
      'files' => $files
    ];
    $output .= $this->renderTemplate('admin/web-resource.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminWebResource($parameters);
?>