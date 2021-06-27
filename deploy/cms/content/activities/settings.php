<?php
/*
 *  Activities settings page
 *
 *  (c) Copyright 2019 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageActivitiesSettings extends PageActivities
{
  protected function generateActivitiesBody(): string
  {
/*    $dbconn = $this->dbconn;
    $select = "SELECT Id, Dns FROM Site";
    $result = $dbconn->select($select);
    $row = $dbconn->fetchRow($result);
    while (!empty($row))
    {
      $id =   $row['Id'];
      $site = $row['Dns'];

      $update = "UPDATE Site SET Hash=UNHEX('" . sha1($site) . "') WHERE Id=" . $id;
      $dbconn->execute($update);

      $row = $dbconn->fetchRow($result);
    }
    $dbconn->freeResult($result);*/

    $args = [];
    return $this->renderTemplate('activities/settings.html.twig', $args);
  }
}
$page = new PageActivitiesSettings();
?>