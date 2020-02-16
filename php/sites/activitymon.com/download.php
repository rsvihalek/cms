<?php

// account.activitymon.com/download.php
$scriptid = 19;

include_once '../../frontend.php';

class frontendDownload extends frontendPage
{
/*  public function generateHead()
  {
    parent::generateHead();
?>
<script type="text/javascript" src="https://static.activitymon.com/account/v1/collapse.js"></script>
<?php
  }*/

  function title()
  {
    return frontendText('Download');
  }

  private function generateProductBoxes($setupproductid)
  {
    $select = "SELECT Name, BoxUrl FROM Product WHERE SetupProductId=" . $setupproductid;
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $name =   $row['Name'];
      $boxurl = $row['BoxUrl'];

      echo("<img src='" . $boxurl . "' width='150' />\n");

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
    echo("<br />\n");
  }

  private function generateProduct($row)
  {
    // obtain setup product information
    $setupproductid = $row['SetupProductId'];
    $released =       $row['Released'];
    $version =        $row['Version'];
    $setupurl =       $row['SetupUrl'];

    $label = substr(strrchr($setupurl, "/"), 1);
    echo("<center><a href='" . $setupurl . "'>\n");

    // generate product boxes
    $this->generateProductBoxes($setupproductid);

    echo("<h3>" . $label . "</h3></a>\n");
    $params['%1'] = $version;
    $params['%2'] = frontendDate($released);
    echo(frontendText('BuildReleased', $params) . "<br />\n");
  }

  public function generateBody()
  {
    global $environment;

    frontendEchoText('Trial');
    
    // obtain download parameters
    $fileid = $environment->getParam('file');
    $product = $environment->getParam('product');

    // generate page for specific file to be downloaded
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
      $this->generateProduct($row);
      $this->downloadurl = $row['SetupUrl'];
?>
<script type="text/javascript">
function selectGuide($element, $selection) {
    var x = document.getElementById($element);
    if ($element === $selection) {
        x.style.display = "block";
    } else {
        x.style.display = "none";
    }
}

function radioGuide($element) {
  selectGuide('avast', $element);
  selectGuide('avg', $element);
  selectGuide('nav', $element);
  selectGuide('cis', $element);
  return false;
}
</script>
<?php
      echo("<br /><br /><br />\n<p>" . frontendText('ProblemAv') . "</p>\n");

      // generate antivir guides
      foreach($html as $antivirus => $guide)
      {
        echo("<a class=\"faq-question\" onclick=\"radioGuide('" . $antivirus . "')\">" . frontendText($antivirus) . "</a>&nbsp;&nbsp;&nbsp;\n");
//          echo("<div id=\"" . $antivirus . "\" class=\"faq-answer\">" . $guide . "</div>\n");
      }
      echo("</center>\n");

      foreach($html as $antivirus => $guide)
      {
//          echo("<a class=\"faq-question\" onclick=\"radioGuide('" . $antivirus . "')\">" . $antivirus . "</a>\n");
        echo("<div id=\"" . $antivirus . "\" class=\"faq-answer\">" . $guide . "</div>\n");
      }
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

        echo("<h2>" . frontendText('ProductCategory' . $setupproductid) . "</h2>\n");

//        generateProduct($row, $url);

        $url = "/download.php?product=" . $row['SetupProductName'];

        echo("<center><a href='" . $url . "'>\n");
        $this->generateProductBoxes($setupproductid);
        $params['%1'] = $version;
        $params['%2'] = frontendDate($released);
        echo(frontendText('BuildReleased', $params));
        echo("</a></center><br /><br />\n");

        $row = sqlFetchRow($result);
      }
      sqlFreeResult($result);
    }
  }

/*  public function generateFooter()
  {
    // call parent implementation
    parent::generateFooter();
  }*/
}

$page = new frontendDownload();

include_once '../../frontend-session.php';
?>
