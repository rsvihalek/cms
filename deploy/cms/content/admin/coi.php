<?php
/*
 *  COI sites page
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/page.php');

class PageAdminCoi extends PageAdmin
{
  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'add')
    {
      $site =    $environment->getParam('site');
      $date =    $environment->getParam('date');
      $warning = $environment->getParam('warning');

      $hash = $this->getSiteHash($site);

      $insert = "INSERT INTO SiteCoi (SiteHash, Date, Warning) VALUES (" .
                "UNHEX('" . $hash . "'), " .
                "'" . $date . "', " .
                "'" . sqlEscapeString($warning) . "') " .
                "ON DUPLICATE KEY UPDATE Date=VALUES(Date), Warning=VALUES(Warning)";
      sqlExecute($insert);

      return true;
    }

    return parent::handleAdminAction($action);
  }
  
  function title(): string
  {
    return 'ČOI';
  }

  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $args = [];
    $output .= $this->renderTemplate('admin/coi.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminCoi();
?>