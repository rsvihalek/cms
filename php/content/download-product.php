<?php
include_once(__DIR__ . '/download-base.php');

class PageDownloadProduct extends PageDownloadBase
{
  private $product = '';

  public function __construct($product)
  {
    parent::__construct();

    $this->product = $product;

    $this->texts['ProblemAv'] = '';
    $this->texts['avast-label'] = '';
    $this->texts['avg-label'] = '';
    $this->texts['cis-label'] = '';
    $this->texts['nav-label'] = '';
  }

  protected function generateBody(): string
  {
    global $session;

    // load HTML for antiviruses guides
    $html = frontendAntivirGuides();

    // obtain query to obtain file to be downloaded
/*    if (!empty($fileid))
    {
      $select = "SELECT sr.SetupProductId, DATE(sr.Released) AS Released, sv.Label AS Version, srf.SetupUrl FROM " .
                "SetupReleaseFile srf LEFT OUTER JOIN SetupRelease sr ON srf.SetupReleaseId=sr.Id " .
                "LEFT OUTER JOIN SetupVersion sv ON sr.SetupVersionId=sv.Id " .
                "WHERE srf.Id=" . $fileid;
    }

    else if (!empty($product))
    {*/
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
                "WHERE sp.Name='" . $this->product . "' " .
                "ORDER BY SetupProductId ASC";
//    }
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    if (empty($row))
    {
      // TODO: fail, throw exception
    }
    sqlFreeResult($result);

    $this->downloadurl = $row['SetupUrl'];

    // generate antivir guides
    $antiviruses = [];
    foreach($html as $name => $guide)
    {
      $antivirus = [
        'name' => $name,
        'label' => $this->texts[$name . '-label'],
        'guide' => $guide
      ];
      array_push($antiviruses, $antivirus);
    }

    $args = [
      'product' => $this->generateProduct($row),
      'antiviruses' => $antiviruses
    ];
    return $this->renderTemplate('download-product.html.twig', $args);
  }
}
?>