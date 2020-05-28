<?php
include_once(__DIR__ . '/download-base.php');

class PageDownload extends PageDownloadBase
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['ProductCategory1'] = '';
    $this->texts['ProductCategory2'] = '';
    $this->texts['ProductCategory3'] = '';

    $this->links['DownloadCategory1'] = '';
    $this->links['DownloadCategory2'] = '';
    $this->links['DownloadCategory3'] = '';
  }

  protected function generateBody(): string
  {
    global $environment;
    global $session;

    // generate page for specific file to be downloaded
    $select = "SELECT sr.SetupProductId, sp.Name AS SetupProductName, sr.Released, sv.Label AS Version " .
    "FROM (" .
    "  SELECT SetupProductId, DATE(MAX(Released)) AS Released, MAX(Serialized) AS VersionSerialized, MAX(sr.Id) AS Id FROM" .
    "  SetupRelease sr LEFT OUTER JOIN SetupVersion sv ON sr.SetupVersionId=sv.Id" .
    "  WHERE Published=1" .
    "  GROUP BY SetupProductId ORDER BY SetupProductId ASC" .
    ") sr " .
    "LEFT OUTER JOIN SetupVersion sv ON sr.VersionSerialized=sv.Serialized " .
    "LEFT OUTER JOIN SetupProduct sp ON (sr.SetupProductId=sp.Id) " .
    "ORDER BY SetupProductId ASC";
    $result = sqlSelect($select);

    $products = [];
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      // obtain product downloads information
      $setupproductid = $row['SetupProductId'];
      $released =       $row['Released'];
      $version =        $row['Version'];

      $params['%1'] = $version;
      $params['%2'] = frontendDate($released);
      $build = $this->texts['BuildReleased'];
      actmonReplace($build, $params);

      $product = [
        'label' => $this->texts['ProductCategory' . $setupproductid],
        'url' =>   $this->links['DownloadCategory' . $setupproductid],
        'boxes' => $this->generateProductBoxes($setupproductid),
        'build' => $build
      ];
      array_push($products, $product);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $args = [
      'products' => $products
    ];
    return $this->renderTemplate('download.html.twig', $args);
  }
}
$page = new PageDownload();
?>