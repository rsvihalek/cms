<?php
/*
 *  Resource download page base class
 *
 *  (c) Copyright 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');

class PageDownloadResource extends Page
{
  public function __construct()
  {
    parent::__construct();
  }

  protected function generateArgs(array &$args): void
  {
    // call parent implementation
    parent::generateArgs($args);

    $resources = [];
    $select = "SELECT r.Id, r.Name, DATE(rf.Released) AS Released, sv.Label AS Version, rf.Url FROM Resource r " .
              "LEFT OUTER JOIN (SELECT ResourceId, MAX(Released) AS Newest FROM ResourceFile WHERE Published GROUP By ResourceId) fmax ON r.Id=fmax.ResourceId " .
              "LEFT OUTER JOIN ResourceFile rf ON rf.ResourceId=r.Id AND rf.Released=fmax.Newest " .
              "LEFT OUTER JOIN SetupVersion sv ON rf.VersionId=sv.Id";
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $id =       $row['Id'];
      $name =     $row['Name'];
      $released = $row['Released'];
      $version =  $row['Version'];
      $url =      $row['Url'];

      $label = substr(strrchr($url, "/"), 1);

      $resource = [
        'id' =>       $id,
        'name' =>     $name,
        'label' =>    $label,
        'released' => frontendDate($released),
        'version' =>  $version,
        'url' =>      $url,
      ];
      array_push($resources, $resource);
    }
    sqlFreeResult($result);

    $args['resources'] = $resources;
  }
}
$page = new PageDownloadResource();
?>