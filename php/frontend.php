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
  <td><input type="text" name="zip" value="<?php echo($row[$zip]); ?>" /></td></tr>

  <!-- state -->
  <tr><td><?php echo($texts[$state]); ?>:</td>
  <td><input type="text" name="state" value="<?php echo($row[$state]); ?>" /></td></tr>

  <!-- country -->
  <tr><td><?php echo($texts[$country] . $required); ?>:</td>
  <td><input type="text" name="country" value="<?php echo($row[$country]); ?>" /></td></tr>

  <!-- registration id -->
  <tr><td><?php echo($texts[$regid]); ?>:</td>
  <td><input type="text" name="registrationid" value="<?php echo($row[$regid]); ?>" /></td></tr>

  <!-- VAT id -->
  <tr><td><?php echo($texts[$vatid]); ?>:</td>
  <td><input type="text" name="vatid" value="<?php echo($row[$vatid]); ?>" /></td></tr>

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

function frontendText($variable, $params = null)
{
  $text = $GLOBALS['fe_' . $variable];

  actmonReplace($text, $params);

  return $text;
}

function frontendEchoText($variable, $params = null)
{
  echo(frontendText($variable, $params));
}

function frontendLoadTexts($langid)
{
  global $environment;

  // TODO: why the $scriptid global is not used in the query?
  $select = "SELECT Variable, Text FROM " .
            "ScriptText st LEFT OUTER JOIN Script s ON st.ScriptId=s.Id " .
            "WHERE (Path IS NULL OR Path='" . $environment->getPhpSelf() . "') AND (LanguageId IS NULL OR LanguageId=" . $langid . ")";
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  while (!empty($row))
  {
    $variable = $row['Variable'];
    $text = $row['Text'];

    $GLOBALS['fe_' . $variable] = $text;

    $row = sqlFetchRow($result);
  }
}

function frontendNews($visibility, $langid)
{
  $select = "SELECT Created, Text FROM Announcement WHERE LanguageId=" . $langid . " AND Visible=" . $visibility . " " .
            "ORDER BY Created DESC";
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

function frontendMoney($money, $langid = null)
{
  if (!isset($langid))
  {
    $langid = $GLOBALS['sessionlangid'];
  }

  switch ($langid) {

  case 0: return number_format($money, 2, '.', ',');

  default:
  case 0: return number_format($money, 2, ',', ' ') . " Kč";

  }
}

function frontendQuantity($quantity, $langid = null)
{
  if (!isset($langid))
  {
    $langid = $GLOBALS['sessionlangid'];
  }

  switch ($langid) {

  case 0: return number_format($quantity, 0, '.', ',');

  default:
  case 0: return number_format($quantity, 0, ',', ' ');

  }
}

function frontendDate($date, $langid = NULL)
{
  if (!isset($langid))
  {
    $langid = $GLOBALS['sessionlangid'];
  }

  $year =  strtok($date, '-');
  $month = strtok('-');
  $day =   strtok('-');

  switch ($langid) {

  case 0: // english
    return $month . '/' . $day . '/' . $year;

  case 1: // czech
    return $day . '.' . $month . '. ' . $year;

  }
}

function frontendUnits($quantity, $unit)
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
  return frontendText($unitname);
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

function frontendLoadHtml(&$html, $langid = NULL)
{
  if (sizeof($html) == 0)
  {
    return;
  }

  if (!isset($langid))
  {
    $langid = $GLOBALS['sessionlangid'];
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
?>
