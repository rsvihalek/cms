<?php
include_once '../../pageobsolete.php';

class frontendDownload extends PageObsolete
{
  public function __construct()
  {
    parent::__construct(19);
  }

  public function title()
  {
    return $this->texts['Download'];
  }

  private function generateProductBoxes($setupproductid)
  {
    $boxes = array();

    $select = "SELECT Name, BoxUrl FROM Product WHERE SetupProductId=" . $setupproductid;
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      //$name =   $row['Name'];
      $box = array(
        'url' => $row['BoxUrl']
      );
      array_push($boxes, $box);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    return $boxes;
  }

  private function generateProduct($row)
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

  public function generateBody()
  {
    global $environment;

    $args = [];
//    frontendEchoText('Trial');
    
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
                  "LEFT OUTER JOIN SetupReleaseFile srf ON (sr.Id=srf.SetupReleaseId AND srf.LanguageId=" . $GLOBALS['sessionlangid'] . ") " .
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
/*        foreach($html as $antivirus => $guide)
      {
        echo("<a class=\"faq-question\" onclick=\"radioGuide('" . $antivirus . "')\">" . frontendText($antivirus) . "</a>&nbsp;&nbsp;&nbsp;\n");
      }
      echo("</center>\n");

      foreach($html as $antivirus => $guide)
      {
        echo("<div id=\"" . $antivirus . "\" class=\"faq-answer\">" . $guide . "</div>\n");
      }*/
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

        $product = array(
          'label' => $this->texts['ProductCategory' . $setupproductid],
          //'name' => $row['SetupProductName'],
          'url' => '/download.php?product=' . $row['SetupProductName'],
          'boxes' => $this->generateProductBoxes($setupproductid)
        );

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
function pageCreate()
{
  return new frontendDownload();
}

pageProcess();
?>
