<?php
/*
 *  Resource query handling script
 *
 *  (c) Copyright 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../script.php');

class ResourceScript extends ScriptOutput
{
  public function __construct()
  {
    parent::__construct();
  }

  public function invoke(): void
  {
    global $environment;

    $resources = [];

    // TODO: multiple resources can be requested
    $resname = $environment->getParam('res');
    if (!empty($resname))
    {
      $resource = $this->resource($resname);
      if (!empty($resource))
      {
        array_push($resources, $resource);
      }
    }

    $this->setHttpHeader('Content-type: application/xml');
    $args = [
      'resources' => $resources
    ];
    $this->renderTemplateToOutput('api/resource.html.twig', $args);
  }

  private function resource(string $name)
  {
    $select = sprintf("SELECT r.Name, sv.Label AS Version, rf.Size, rf.Url " .
                      "FROM ResourceFile rf LEFT OUTER JOIN Resource r ON rf.ResourceId=r.Id " .
                      "LEFT OUTER JOIN SetupVersion sv ON rf.VersionId=sv.Id " .
                      "WHERE rf.Published AND r.Name='%s' " .
                      "ORDER BY sv.Serialized DESC LIMIT 1",
                      sqlEscapeString($name));
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      return null;
    }

    $resource = [
      'name' =>    $row['Name'],
      'version' => $row['Version'],
      'size' =>    $row['Size'],
      'url' =>     $row['Url']
    ];
    return $resource;
  }
}
$page = new ResourceScript();
?>