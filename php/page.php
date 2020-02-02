<?php
include_once(__DIR__ . '/script.php');
include_once(__DIR__ . '/frontend.php'); // TODO: remove when all content ported
include_once(__DIR__ . '/session.php');

define('STATIC_ROOT', 'https://static.activitymon.com/account/v1/');

class Page extends Script
{
  var $downloadurl = '';

  protected $texts = array(
    'OlderEventsLink' => '',
    'CopyrightHeader' => '',
    'Keywords' => ''
  );
  protected $links = array(
    'OlderEvents' => ''
  );

  public function __construct()
  {
    // call parent implementation
    parent::__construct();

    sessionHandle();
  }
  
  public function invoke()
  {
    $this->generateHead();

    $this->generateBody();

    $this->generateFooter();
  }

  protected function title()
  {
    return frontendText('PageTitle');
  }

  protected function generateHead()
  {
    frontendLoadHtml($this->texts);

    if (sizeof($this->links) > 0)
    {
      $langid = $GLOBALS['sessionlangid'];
    
      // create loading query
      $names = "";
      foreach ($this->links as $name => $link)
      {
        if (!empty($names))
        {
          $names .= ",";
        }
        $names .= "'" . $name . "'";
      }
    
      $select = "SELECT sp.Name, spth.Path FROM " .
                "SitePage sp LEFT OUTER JOIN SitePath spth ON ((sp.Id = spth.PageId) AND (LanguageId=" . $langid . " OR (LanguageId IS NULL))) " .
                "WHERE sp.Name IN (" . $names . ")";
      $result = sqlSelect($select);
    
      $row = sqlFetchRow($result);
      while (!empty($row))
      {
        $name = $row['Name'];
        $path = $row['Path'];
    
        $this->links[$name] = $path;
    
        $row = sqlFetchRow($result);
      }
      sqlFreeResult($result);
    }
?>
<meta charset="UTF-8" />
<title><?php echo($this->title()); ?> - ActivityMon Account</title>
<link rel="stylesheet" type="text/css" href="<?php echo(STATIC_ROOT); ?>styles.css" />
<link rel="icon" type="image/png" href="https://static.activitymon.com/account/favicon.ico" />
<meta name="author" content="<?php echo($this->texts['CopyrightHeader']); ?>" />
<meta name="author" content="Roman Svihalek, ActivityMon Software" />
<meta name="keywords" content="<?php echo($this->texts['Keywords']); ?>" />
<?php
  }

  protected function generateLeftPane()
  {
    global $sessionlangid;
    $news = "<h2>" . frontendText('News') . "</h2>\n" .
            "<div class='content'>\n" .
            frontendNews(1, $sessionlangid) . "\n" .
            $this->generateALink('OlderEvents', $this->texts['OlderEventsLink']) . "\n" .
            "</div>\n";
    return $news;
  }

  protected function generateBody()
  {
  }

  public function generateFooter()
  {
    global $environment;
    global $site;

    $version = $environment->getVersion();
    $label = $version['label'];
    $label .= ', ';
    $label .= frontendDate($version['released']);
?>
<!-- page footer -->
<div id="footer">
  <div id="footer_wrapper">
  </div>
  <div class="footer_credit">
    <div class="footer_inner_credit">
      <div id="foot">
        <div class="region region-footer">
          <div id="block-block-3" class="block block-block">
            <div class="content">
              <p></p><center><a href="http://www.activitymon.com">www.ActivityMon.com</a>&nbsp;&nbsp;<a href="http://www.activitymon.eu">www.ActivityMon.eu</a>&nbsp;&nbsp;<a href="http://www.activitymon.sk">www.ActivityMon.sk</a><br />
              <?php frontendEchoText('Footer'); ?></center>
              <p align='right'><?php echo($label); ?></p>
            </div>
          </div> <!-- /.block -->
        </div>
 <!-- /.region -->
      </div>
    </div>
  </div>
</div>

<script async src="https://www.googletagmanager.com/gtag/js?id=<?php echo $site['gaid']; ?>"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());

  gtag('config', '<?php echo $site['gaid']; ?>');
</script>

<?php

    // invoke download if requested
    if (!empty($this->downloadurl))
    {
?>
<script type="text/javascript">
function download(filename, text) {
  var element = document.createElement('a');
  element.setAttribute('href', text);
  element.setAttribute('download', filename);

  element.style.display = 'none';
  document.body.appendChild(element);

  element.click();

  document.body.removeChild(element);
}

// Start file download
download("Setup.exe","<?php echo($this->downloadurl); ?>");
</script>
<?php
    }
  }
}
?>
