<?php
/*
 *  Administration page base class
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');
include_once(__DIR__ . '/../../dbact.php');
include_once(__DIR__ . '/../../File.php');

class PageAdmin extends Page
{
  public function __construct ()
  {
    parent::__construct();
  }

  public function handleAction($action)
  {
    if (sessionIsAdministrator())
    {
      if ($this->handleAdminAction($action))
      {
        return true;
      }
    }

    return parent::handleAction($action);
  }

  protected function handleAdminAction(string $action): bool
  {
    return false;
  }

  protected function generateBody(): string
  {
    $output = '';
    if (sessionIsAdministrator())
    {
      $output = $this->generateAdminBody();
    }
    else
    {
      $this->setHttpStatus(403);
      $output = $this->loginForm();
    }

    return $output;
  }

  protected function generateAdvertisement(): string
  {
    return '';
  }

  protected function generateIndex(): string
  {
    $args = [];
    return $this->renderTemplate('admin/index.html.twig', $args);
  }

  protected function generateAdminBody(): string
  {
    return '';
  }

  protected function categoriesList()
  {
    $select = "SELECT second.Id, IF(second.ParentId IS NULL, second.Label, first.Label) AS FirstLabel, IF(second.ParentId IS NULL, NULL, second.Label) AS SecondLabel FROM SiteCategory second " .
              "LEFT OUTER JOIN SiteCategory first ON second.ParentId=first.Id " .
              "ORDER BY FirstLabel, SecondLabel ASC";
    return sqlSelect($select);
  }

  protected function subjectsList(int $minType, $maxType = null)
  {
    global $account;

    if (empty($maxType))
    {
      $maxType = $minType;
    }

    // obtain list of customers
    $subjects = [];
    $select = sprintf("SELECT HEX(sb.Uuid) AS Uuid, Name " .
                      "FROM Subject s LEFT OUTER JOIN SubjectBilling sb ON (s.Uuid=sb.SubjectUuid AND sb.Invalidated IS NULL) " .
                      "WHERE AccountId=%d AND Type>=%d AND Type<=%d AND NOT Deleted " .
                      "ORDER BY Name ASC",
                      $account['id'],
                      $minType,
                      $maxType);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $uuid = strtolower($row['Uuid']);
      $name = $row['Name'];

      $subject = [
        'uuid' =>  $uuid,
        'label' => $name
      ];
      array_push($subjects, $subject);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    return $subjects;
  }

  protected function getSiteHash($site)
  {
    $hash = sha1($site);
    $escsite = sqlEscapeString($site);

    $insert = "INSERT INTO Site (Hash, Dns) VALUES (" .
              "UNHEX('" . $hash . "'), " .
              "'" . $escsite . "') " .
              "ON DUPLICATE KEY UPDATE Dns=VALUES(Dns)";
    sqlExecute($insert);

    return $hash;
  }

  protected function getCategories(): array
  {
    $categories = [];
    $select = "SELECT Id, Name FROM ContentCategory ORDER BY Name ASC";
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
      $id =   $row['Id'];
      $name = $row['Name'];

      $category = [
        'id' =>   $id,
        'name' => $name
      ];
      array_push($categories, $category);
    }
    sqlFreeResult($result);

    return $categories;
  }
}
?>