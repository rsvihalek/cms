<?php
/*
 *  Download page base class
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');

class PageDownloadBase extends Page
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['DownloadTrial'] = '';
    $this->texts['BuildReleased'] = '';
  }

  protected function title(): string
  {
    return $this->texts['Download'];
  }

  protected function generateIndex(): string
  {
    $args = [];
    return $this->renderTemplate('download/index.html.twig', $args);
  }

  protected function generateProductBoxes($setupproductid)
  {
    $boxes = [];

    $select = "SELECT Name, BoxUrl FROM Product WHERE SetupProductId=" . $setupproductid;
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      //$name =   $row['Name'];
      $box = [
        'url' => $row['BoxUrl']
      ];
      array_push($boxes, $box);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    return $boxes;
  }

  protected function generateProduct($row)
  {
    // obtain setup product information
    $setupproductid = $row['SetupProductId'];
    $released =       $row['Released'];
    $version =        $row['Version'];
    $setupurl =       $row['SetupUrl'];

    $label = substr(strrchr($setupurl, "/"), 1);

    // generate product boxes
    $boxes = $this->generateProductBoxes($setupproductid);

    $params['%1'] = $version;
    $params['%2'] = frontendDate($released);
    actmonReplace($this->texts['BuildReleased'], $params);

    $product = [
      'label' =>    $label,
      'setupurl' => $setupurl,
      'boxes' =>    $boxes
    ];
    return $product;
  }
}
?>