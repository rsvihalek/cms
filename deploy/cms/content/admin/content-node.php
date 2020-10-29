<?php
include_once(__DIR__ . '/page.php');

class PageAdminContentPage extends PageAdmin
{
  private $id = 0;

  public function __construct($parameters)
  {
    parent::__construct();

    $this->id = $parameters[0];

    $this->links['AdminContent'] = '';
    $this->links['AdminContentTemplate'] = '';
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
      $name =       $environment->getParam('name');
      $script =     $environment->getParam('script');
      $parameters = $environment->getParam('parameters');

      $escapedScript = sqlEscapeString($script);
      $update = sprintf("UPDATE Content SET Name='%s', Script=%s, Parameters=%d " .
                        "WHERE Id=%d",
                        sqlEscapeString($name),
                        empty($script) ? 'NULL' : "'$escapedScript'",
                        $parameters,
                        $this->id);
      sqlExecute($update);

      return true;
    }

    if ($action == 'delete')
    {
      //$content = $environment->getParam('content');

      // start transaction
      // TODO: implement this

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
      // TODO: implement this

      // generate redirect to the content page
      $url = "https://" . $environment->getHttpHost() . $this->links['AdminContent'];
      throw new RedirectException($url);
    }

    return parent::handleAdminAction($action);
  }
  
  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $select = sprintf("SELECT c.Name, c.Script, c.Parameters " .
                      "FROM Content c " .
                      "WHERE c.Id=%d",
                      $this->id);
    $result = sqlSelect($select);
    if ($row = sqlFetchRow($result))
    {
      $name =       $row['Name'];
      $script =     $row['Script'];
      $parameters = $row['Parameters'];

      $content = [
        'id' =>         $this->id,
        'name' =>       $name,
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
    $select = sprintf("SELECT ct.Id, l.Name AS Language, ct.LanguageId, Title FROM ContentTemplate ct " .
                      "LEFT OUTER JOIN Language l ON ct.LanguageId=l.Id " .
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

      if (empty($languageid))
      {
        $languageid = 0;
      }

      $template = [
        'id' =>         $id,
        'language' =>   $language,
        'languageid' => $languageid,
        'title' =>      $title
      ];
      $templates[$languageid] = $template;
    }
    sqlFreeResult($result);

    $paths = [];
    $select = sprintf("SELECT ccp.Id, ccp.Path, l.Name AS Language, ccp.LanguageId, ccp.Published, cc.Name AS Category " .
                      "FROM ContentCategoryPath ccp LEFT OUTER JOIN Language l ON ccp.LanguageId=l.Id " .
                      "LEFT OUTER JOIN ContentCategory cc ON ccp.CategoryId=cc.Id " .
                      "WHERE ContentId=%d " .
                      "ORDER BY ccp.Path ASC",
                      $this->id);
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $id =        $row['Id'];
      $uri =       $row['Path'];
      $language =  $row['Language'];
      $published = $row['Published'];
      $category =  $row['Category'];

      $path = [
        'id' =>        $id,
        'uri' =>       $uri,
        'language' =>  $language,
        'published' => $published,
        'category' =>  $category,
      ];
      array_push($paths, $path);
    }
    sqlFreeResult($result);

    $args = [
      'content' =>   $content,
      'templates' => $templates,
      'paths' =>     $paths,
    ];
    $output .= $this->renderTemplate('admin/content-node.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminContentPage($parameters);
?>