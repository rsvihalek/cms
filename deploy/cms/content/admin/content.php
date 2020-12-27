<?php
/*
 *  Content list page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminContent extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();
  }

  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'create')
    {
      $name =       $environment->getParam('name');
      $type =       $environment->getParam('type');
      $script =     $environment->getParam('script');
      $parameters = $environment->getParam('parameters');

      $escapedName = sqlEscapeString($name);
      $escapedScript = sqlEscapeString($script);

      $select = sprintf("SELECT Id FROM Content " .
                        "WHERE Name='%s'",
                        $escapedName);
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      // check for already existing content
      if ($row)
      {
        $args = [
          'content' => $name
        ];
        $this->notify(Verbosity::Error, 'ErrorContentAlreadyExists', $args);
        return true;
      }

      $insert = sprintf("INSERT INTO Content(Name, Type, Script, Parameters) " .
                        "VALUES ('%s', %d, %s, %d)",
                        $escapedName,
                        $type,
                        sqlNullString($script),
                        $parameters);
      sqlExecute($insert);

      $contentid = sqlInsertId();
      throw new RedirectException(path('AdminContentNode') . '/' . $contentid);
    }

    return parent::handleAdminAction($action);
  }
  
  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $contents = [];
    $select = sprintf("SELECT c.Id, c.Name, c.Type, c.Script, c.Parameters " .
                      "FROM Content c " .
                      "ORDER BY c.Name ASC");
    $result = sqlSelect($select);

    while ($row = sqlFetchRow($result))
    {
      $id =         $row['Id'];
      $name =       $row['Name'];
      $type =       $row['Type'];
      $script =     $row['Script'];
      $parameters = $row['Parameters'];

      $content = [
        'id' =>         $id,
        'name' =>       $name,
        'type' =>       $type,
        'script' =>     $script,
        'parameters' => $parameters,
      ];
      array_push($contents, $content);
    }
    sqlFreeResult($result);

    $args = [
        'contents' => $contents
    ];
    $output .= $this->renderTemplate('admin/content.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminContent();
?>