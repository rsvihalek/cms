<?php
/*
 *  Sites import page
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminImportSites extends PageAdmin
{
  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'import')
    {
      $categoryid = $environment->getParam('category');
      $sites =      $environment->getParam('sites');

      $site = strtok($sites, "\n");
      while (!empty($site))
      {
        $site = str_replace("\r", "", strtolower($site));
        $hash = sha1($site);

        $insert = "INSERT INTO Site (Hash, Dns, CategoryId) VALUES (" .
                  "UNHEX('" . $hash . "'), " .
                  "'" . $site . "', " .
                  sqlNull($categoryid) . ") " .
                  "ON DUPLICATE KEY UPDATE CategoryId=VALUES(CategoryId)";
        sqlExecute($insert);

        $site = strtok("\n");
      }
      return true;
    }

    return parent::handleAdminAction($action);
  }
  
  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $categories = [];

    // generate list of web sites categories
    $result = $this->categoriesList();
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $id =     $row['Id'];
      $first =  $row['FirstLabel'];
      $second = $row['SecondLabel'];

      if (empty($second))
      {
        $label = $first;
      }
      else
      {
        $label = "&nbsp;&nbsp;" . $second;
      }

      $category = [
        'id' => $id,
        'label' => $label,
      ];
      array_push($categories, $category);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $args = [
      'categories' => $categories
    ];
    $output .= $this->renderTemplate('admin/sites-import.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminImportSites();
?>