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

    $args = [];
    
    // obtain download parameters
    $fileid = $environment->getParam('file');
    $product = $environment->getParam('product');

    // generate page for specific file to be downloaded
    $products = [];
    if (!empty($fileid) || !empty($product))
    {
      $productescaped = sqlEscapeString($product);

      // load HTML for antiviruses guides
      $html = frontendAntivirGuides();

      // obtain query to obtain file to be downloaded
      if (!empty($fileid))
      {
        $select = "SELECT sr.SetupProductId, DATE(sr.Released) AS Released, sv.Label AS Version, srf.SetupUrl FROM " .
                  "SetupReleaseFile srf LEFT OUTER JOIN SetupRelease sr ON srf.SetupReleaseId=sr.Id " .
                  "LEFT OUTER JOIN SetupVersion sv ON sr.SetupVersionId=sv.Id " .
                  "WHERE srf.Id=" . $fileid;
      }

      else if (!empty($product))
      {
        $select = "SELECT sr.SetupProductId, sr.Released, sv.Label AS Version, srf.SetupUrl " .
                  "FROM (" .
                  "  SELECT SetupProductId, DATE(MAX(Released)) AS Released, MAX(Serialized) AS VersionSerialized, MAX(sr.Id) AS Id FROM" .
                  "  SetupRelease sr LEFT OUTER JOIN SetupVersion sv ON sr.SetupVersionId=sv.Id" .
                  "  WHERE Published=1" .
                  "  GROUP BY SetupProductId ORDER BY SetupProductId ASC" .
                  ") sr " .
                  "LEFT OUTER JOIN SetupVersion sv ON sr.VersionSerialized=sv.Serialized " .
                  "LEFT OUTER JOIN SetupReleaseFile srf ON (sr.Id=srf.SetupReleaseId AND srf.LanguageId=" . $session['langid'] . ") " .
          //        "LEFT OUTER JOIN SetupReleaseFile en ON (sr.Id=en.SetupReleaseId AND en.LanguageId=0) " .
          //        "LEFT OUTER JOIN SetupReleaseFile cz ON (sr.Id=cz.SetupReleaseId AND cz.LanguageId=1) " .
                  "LEFT OUTER JOIN SetupProduct sp ON sr.SetupProductId=sp.Id " .
                  "WHERE sp.Name='" . $productescaped . "' " .
                  "ORDER BY SetupProductId ASC";
      }
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);
    }

    if (!empty($row))
    {
      $this->downloadurl = $row['SetupUrl'];

      // generate antivir guides
      $antiviruses = [];
      foreach($html as $name => $guide)
      {
        $antivirus = [
          'name' => $name,
          'label' => $this->texts[$name],
          'guide' => $guide
        ];
        array_push($antiviruses, $antivirus);
      }
      $args['product'] = $this->generateProduct($row);
      $args['antiviruses'] = $antiviruses;
    }

    // generate generic download page with links to all available downloads
    else
    {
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

      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        // obtain product downloads information
        $setupproductid = $row['SetupProductId'];
        $released =       $row['Released'];
        $version =        $row['Version'];

        $product = [
          'label' => $this->texts['ProductCategory' . $setupproductid],
          //'name' => $row['SetupProductName'],
          'url' => $this->links['DownloadCategory' . $setupproductid],
          'boxes' => $this->generateProductBoxes($setupproductid)
        ];

        $params['%1'] = $version;
        $params['%2'] = frontendDate($released);
        actmonReplace($this->texts['BuildReleased'], $params);

        array_push($products, $product);

        $row = sqlFetchRow($result);
      }
      sqlFreeResult($result);
    }

    $args['products'] = $products;
    return $this->renderTemplate('download.html.twig', $args);
  }
}
$page = new PageDownload();
?>