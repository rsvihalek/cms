<?php

include_once 'db.php';

class frontendPage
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

  public function __construct ()
  {
  }

  public function initialize()
  {
  }

  public function title()
  {
    return frontendText('PageTitle');
  }

  public function handleAction($action)
  {
    logWarning("Unknown action: " . $action);
  }

  public function generateHead()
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

  public function generateLeftPane()
  {
    global $sessionlangid;
    $news = "<h2>" . frontendText('News') . "</h2>\n" .
            "<div class='content'>\n" .
            frontendNews(1, $sessionlangid) . "\n" .
            $this->generateALink('OlderEvents', $this->texts['OlderEventsLink']) . "\n" .
            "</div>\n";
    return $news;
  }

  public function generateBody()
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

// Start file download.
download("Setup.exe","<?php echo($this->downloadurl); ?>");
</script>
<?php
    }
  }

  public function linkUrl ($name, $params=null)
  {
    $link = '/page.php?path=' . $this->links[$name];

    if (isset($params) && (sizeof($params) > 0))
    {
      $link .= "&" . http_build_query($params);
    }

    return $link;
  }

  public function generateALink($name, $label, $params=null)
  {
    $atag = '<a href="' . $this->linkUrl($name, $params) . '">' . $label . '</a>';
    return $atag;
  }

  protected function invoiceContact($row, $required='')
  {
    $email =     'InvoiceEmail';
    $phone =     'InvoicePhone';
    $firstname = 'InvoiceFirstName';
    $lastname =  'InvoiceLastName';
    $company =   'InvoiceCompany';
    $street =    'InvoiceStreet';
    $city =      'InvoiceCity';
    $zip =       'InvoiceZip';
    $state =     'InvoiceState';
    $country =   'InvoiceCountry';
    $regid =     'InvoiceRegistrationId';
    $vatid =     'InvoiceVatId';

    $texts = array (
      $email     => '',
      $phone     => '',
      $firstname => '',
      $lastname  => '',
      $company   => '',
      $street    => '',
      $city      => '',
      $zip       => '',
      $state     => '',
      $country   => '',
      $regid     => '',
      $vatid     => ''
    );
    frontendLoadHtml($texts);
?>
<table>

  <!-- e-mail -->
  <tr><td><?php echo($texts[$email] . $required); ?>:</td>
  <td><input type="text" name="email" value="<?php echo($row[$email]); ?>" /></td></tr>

  <!-- phone -->
  <tr><td><?php echo($texts[$phone]); ?>:</td>
  <td><input type="text" name="phone" value="<?php echo($row[$phone]); ?>" /></td></tr>

  <!-- first name -->
  <tr><td><?php echo($texts[$firstname] . $required); ?>:</td>
  <td><input type="text" name="firstname" value="<?php echo($row[$firstname]); ?>" /></td></tr>

  <!-- last name -->
  <tr><td><?php echo($texts[$lastname] . $required); ?>:</td>
  <td><input type="text" name="lastname" value="<?php echo($row[$lastname]); ?>" /></td></tr>

  <!-- company -->
  <tr><td><?php echo($texts[$company]); ?>:</td>
  <td><input type="text" name="company" value="<?php echo($row[$company]); ?>" /></td></tr>

  <!-- street -->
  <tr><td><?php echo($texts[$street] . $required); ?>:</td>
  <td><input type="text" name="street" value="<?php echo($row[$street]); ?>" /></td></tr>

  <!-- city -->
  <tr><td><?php echo($texts[$city] . $required); ?>:</td>
  <td><input type="text" name="city" value="<?php echo($row[$city]); ?>" /></td></tr>

  <!-- ZIP code -->
  <tr><td><?php echo($texts[$zip] . $required); ?>:</td>
  <td><input type="text" name="zip" value="<?php echo($row[$zip]); ?>" maxlength="6" /></td></tr>

  <!-- state -->
  <tr><td><?php echo($texts[$state]); ?>:</td>
  <td><input type="text" name="state" value="<?php echo($row[$state]); ?>" /></td></tr>

  <!-- country -->
  <tr><td><?php echo($texts[$country] . $required); ?>:</td>
  <td><input type="text" name="country" value="<?php echo($row[$country]); ?>" /></td></tr>

  <!-- registration id -->
  <tr><td><?php echo($texts[$regid]); ?>:</td>
  <td><input type="text" name="registrationid" value="<?php echo($row[$regid]); ?>" maxlength="15" /></td></tr>

  <!-- VAT id -->
  <tr><td><?php echo($texts[$vatid]); ?>:</td>
  <td><input type="text" name="vatid" value="<?php echo($row[$vatid]); ?>" maxlength="15" /></td></tr>

</table>
<?php
  }
}

function frontendRedirect($title, $redirecturl)
{
  global $environment;
  
  $head = '<meta http-equiv="Refresh" content="0; url=' . $redirecturl . '" />\n';
  frontendHeader($title);

  echo('<p>Please follow <a href="' . $redirecturl . '">this link</a>.</p>');

  frontendFooter();
  $environment->exitScript(307);
}

function frontendNews($visibility, $langid)
{
  global $site;

  $select = sprintf("SELECT Created, Text FROM Announcement " .
                    "WHERE CategoryId IN (SELECT CategoryId FROM SiteFrontendCategory WHERE SiteId=%d) " .
                    "AND LanguageId=%s AND Visible=%d " .
                    "ORDER BY Created DESC",
                    $site['id'],
                    $langid,
                    $visibility);
  $result = sqlSelect($select);
 
  $block = '';
  $row = sqlFetchRow($result);
  while (!empty($row))
  {
    // retrieve announcement data
    $date = $row['Created'];
    $text = $row['Text'];

    $created = frontendDate($date, $langid);

    $block .= "<p>" . $created .  " " . $text . "</p>\n";

    $row = sqlFetchRow($result);
  }
  sqlFreeResult($result);

  return $block;
}

function frontendMoney($money, $langid = null, $currencyId = 1)
{
  global $session;

  if (!isset($langid))
  {
    $langid = $session['langid'];
  }

  switch ($currencyId) {

  default:
    logError("Unknown currency id: $currencyId");
    // continue

  case 1: $currency = 'Kč'; break;
  case 2: $currency = '€';  break;

  }

  switch ($langid) {

  default:
  case 1: return number_format($money, 2, ',', ' ') . " $currency";

  case 2: return number_format($money, 2, '.', ',') . " $currency";
    
  }
}

function frontendQuantity($quantity, $langid = null)
{
  global $session;

  if (!isset($langid))
  {
    $langid = $session['langid'];
  }

  switch ($langid) {

  case 0: return number_format($quantity, 0, '.', ',');

  default:
  case 1: return number_format($quantity, 0, ',', ' ');

  }
}

function frontendSize($size, $langid = null): string
{
  global $session;

  if (!isset($langid))
  {
    $langid = $session['langid'];
  }
  // TODO: handle multiple languages
  $decimal = ',';
  $thousands = ' ';

  $unit = ' B';
  if ($size < 1000)
  {
    return sprintf("%u%s", $size, $unit);
  }
  $size /= 1024;

  $unit = ' kB';
  if ($size < 10)
  {
    return number_format($size, 2, $decimal, $thousands) . $unit;
  }

  if ($size < 1000)
  {
    return sprintf("%u%s", $size, $unit);
  }
  $size /= 1024;

  $unit = ' MB';
  if ($size < 10)
  {
    return number_format($size, 2, $decimal, $thousands) . $unit;
  }

  if ($size < 1000)
  {
    return sprintf("%u%s", $size, $unit);
  }
  $size /= 1024;

  $unit = ' GB';
  if ($size < 10)
  {
    return number_format($size, 2, $decimal, $thousands) . $unit;
  }

    return sprintf("%u%s", $size, $unit);
}

function frontendDate($date, $langid = null): string
{
  global $session;

  if (empty($date))
  {
    return '';
  }

  if (!isset($langid))
  {
    $langid = $session['langid'];
  }

  $year =  strtok($date, '-');
  $month = strtok('-');
  $day =   strtok('-');

  switch ($langid) {

  case 1: // czech
    return $day . '.' . $month . '. ' . $year;

  case 2: // english
    return $month . '/' . $day . '/' . $year;

  }
}

function frontendUnits($quantity, $unit): string
{
  switch ($unit) {
    case 1: $unitname = 'Computer'; break;
    case 2: $unitname = 'User';     break;
  }
  if ($quantity == 1)
  {
    $unitname .= '1';
  }
  else if ($quantity < 5)
  {
    $unitname .= '2';
  }
  else
  {
    $unitname .= '5';
  }
  return $unitname;
}

function frontendDuration($duration)
{
  $seconds = $duration % 60;
  $duration /= 60;
  $minutes = $duration % 60;
  $duration /= 60;
  $hours = $duration % 60;
  $days = intval($duration / 24);

  $str = '';
  if ($days > 0)
  {
    $str .= $days . " ";
  }
  $str .= $hours . ":" . $minutes . ":" . $seconds;
  return $str;
}

function frontendLoadHtml(&$html, $langid = null): void
{
  global $session;

  if (sizeof($html) == 0)
  {
    return;
  }

  if (is_null($langid))
  {
    $langid = $session['langid'];
  }

  // create loading query
  $names = "";
  foreach ($html as $name => $content)
  {
    if (!empty($names))
    {
      $names .= ",";
    }
    $names .= "'" . $name . "'";
  }

  $select = "SELECT Name, Content FROM Html WHERE Name IN (" . $names . ") AND " .
            "((LanguageId=" . $langid . ") OR (LanguageId IS NULL))";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  while (!empty($row))
  {
    $name =    $row['Name'];
    $content = $row['Content'];

    $html[$name] = $content;

    $row = sqlFetchRow($result);
  }
  sqlFreeResult($result);
}

function frontendAntivirGuides()
{
  // load HTML for antiviruses guides
  $html = array(
    'avast' => '',
    'avg'   => '',
    'nav'   => '',
    'cis'   => ''
  );
  frontendLoadHtml($html);
  return $html;
}

function frontendResolveLinks(array &$links, int $langid): void
{
  // create loading query
  $names = "";
  foreach ($links as $name => $link)
  {
    if (!empty($names))
    {
      $names .= ",";
    }
    $names .= "'" . $name . "'";
  }

  $languages = [
    1 => 'cs',
    2 => 'en'
  ];

  $select = sprintf("SELECT c.Name, ccp.Path, ccp.LanguageId FROM " .
                    "Content c LEFT OUTER JOIN ContentCategoryPath ccp ON ((c.Id = ccp.ContentId) AND (LanguageId=%d OR (LanguageId IS NULL))) " .
                    "WHERE ccp.PathType=%d AND c.Name IN (%s)",
                    $langid,
                    1, // primary content path
                    $names);
  $result = sqlSelect($select);

  while ($row = sqlFetchRow($result))
  {
    $name =   $row['Name'];
    $path =   $row['Path'];
    $langid = $row['LanguageId'];

    if (array_key_exists($langid, $languages))
    {
      $path = '/' . $languages[$langid] . '/' . $path;
    }
    else
    {
      $path = '/' . $path;
    }

    $links[$name] = $path;
  }
  sqlFreeResult($result);
}
?>