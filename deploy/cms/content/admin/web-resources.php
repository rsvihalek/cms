<?php
/*
 *  Web resources page
 *
 *  (c) Copyright 2021 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminWebResources extends PageAdmin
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
      $name = $environment->getParam('name');

      // TODO: check for already used name

      // create new web resource record
      $insert = sprintf("INSERT INTO Resource (Name) " .
                        "VALUES ('%s')",
                        sqlEscapeString($name));
      sqlExecute($insert);
      $resourceid = sqlInsertId();

      $uri = path('AdminWebResource') . "/" . $resourceid;
      throw new RedirectException($uri);
    }

    if ($action == 'delete')
    {
      $resource = $environment->getParam('resource');

      sqlBeginTransaction();

      // delete web resource files
      $delete = sprintf("DELETE FROM ResourceFile WHERE ResourceId=%d",
                        $resource);
      sqlExecute($delete);

      // delete web resource
      $delete = sprintf("DELETE FROM Resource WHERE Id=%d",
                        $resource);
      sqlExecute($delete);

      sqlCommitTransaction();

      return true;
    }

    // call parent implementation
    return parent::handleAdminAction($action);
  }

  protected function generateAdminBody(): string
  {
    $select = "SELECT Id AS id, Name AS name FROM Resource ORDER BY Name ASC";
    $args = [
      'resources' => $this->sqlQueryToArray($select)
    ];

    return $this->renderTemplate('admin/web-resources.html.twig', $args);
  }
}
$page = new PageAdminWebResources();
?>