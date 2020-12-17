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

    $this->links['AdminContentNode'] = '';

    $this->texts['Content'] = '';
  }

  function title(): string
  {
    return $this->texts['Content'];
  }

  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'create')
    {
      $name =       $environment->getParam('name');
      $script =     $environment->getParam('script');
      $parameters = $environment->getParam('parameters');

      $escapedScript = sqlEscapeString($script);
      $insert = sprintf("INSERT INTO Content(Name, Script, Parameters) " .
                        "VALUES ('%s', %s, %d)",
                        sqlEscapeString($name),
                        empty($script) ? 'NULL' : "'$escapedScript'",
                        $parameters);
      sqlExecute($insert);

      return true;
    }

    return parent::handleAdminAction($action);
  }
  
  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $contents = [];
    $select = sprintf("SELECT c.Id, c.Name, c.Script, c.Parameters " .
                      "FROM Content c " .
                      "ORDER BY c.Name ASC");
    $result = sqlSelect($select);

    while ($row = sqlFetchRow($result))
    {
      $id =         $row['Id'];
      $name =       $row['Name'];
      $script =     $row['Script'];
      $parameters = $row['Parameters'];

      $content = [
        'id' =>         $id,
        'name' =>       $name,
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