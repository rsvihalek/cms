<?php
include(__DIR__ . '/../../../script.php');

class RedirectScript extends Script
{
  public function invoke()
  {
    global $environment;
    
    // load redirect data from the query string
    $to =     $environment->getParam('to');
    $lang =   $environment->getParam('lang');
    $src =    $environment->getParam('src');
    $os =     $environment->getParam('os');
    $appver = $environment->getParam('appver');
    $guid =   $environment->getParam('guid');
    $cn =     $environment->getParam('cn');
    $akh =    $environment->getParam('akh');

    if (empty($to) && empty($lang))
    {
      $environment->exitScript(400);
    }

    // TODO: create database based support for destination aliases
    if ($to == "help")
    {
      $to = "support";
    }

    // obtain language identifier, default is English
    $langid = 0;
    if (!empty($lang))
    {
      $select = "SELECT Id FROM Language where (Name='" . sqlEscapeString($lang) . "')";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        $langid = $row['Id'];
      }
      sqlFreeResult($result);
    }

    // obtain destination URL, www.ActivityMon.com is the default
    $url = "https://www.activitymon.com";
    if (!empty($to))
    {
      // obtain destination id
      $select = "SELECT Id, AliasId FROM RedirectDestination WHERE Name='" . sqlEscapeString($to) . "'";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        $destinationid = $row['AliasId'];
        if (empty($destinationid))
        {
          $destinationid = $row['Id'];
        }
      }
      sqlFreeResult($result);

      if (!empty($destinationid))
      {
        // obtain destination URL
        $select = "SELECT Url FROM Redirect WHERE (DestinationId=" . $destinationid . ") AND (LanguageId=" . $langid . ")";
        $result = sqlSelect($select);

        $row = sqlFetchRow($result);
        if (!empty($row))
        {
          $url = $row['Url'];
        }
        sqlFreeResult($result);
      }
    }

    logInformation('Redirect ' . $to . '/' . $lang . ' request successfully handled: ' . $url);

    $args = [
      'url' => $url
    ];
    $this->renderTemplateToOutput('go.html.twig', $args);

    // send notification e-mail for human client
    /*if (!$requestbot)
    {
      // create notification e-mail content
      notificationHtmlStart();

      notificationHtmlTableStart();
      notificationHtmlTableRow('Redirect', $to);
      notificationHtmlTableRow('Language', $lang);
      notificationHtmlTableRow('Source', $src);
      notificationHtmlTableRow('User Agent', $_SERVER['HTTP_USER_AGENT']);
      notificationHtmlTableRow('Remote IP address', $_SERVER["REMOTE_ADDR"]);
      notificationHtmlTableRow('Application version', $appver);
      notificationHtmlTableRow('Operating System', $os);
      notificationHtmlTableRow('Customer Number', $cn);
      notificationHtmlTableRow('Activation Key Hash', $akh);
      notificationHtmlTableRow('Installation GUID', $guid);
      notificationHtmlTableRow('Internal Request Id', $requestid);

      $query = $_SERVER["QUERY_STRING"];
      $link = '<a href="https://go.ActivityMon.com/?' . $query . '">' . $query . '</a>';
      notificationHtmlTableRow('Query String', $link);

      notificationHtmlTableEnd();

      $html .= "Redirected to URL: <a href=\"" . $url . "\">" . $url . "</a><br />\n";

      notificationHtmlEnd();

      notificationMail('go.ActivityMon.com notification', $html);
    }*/
  }
}
function scriptCreate()
{
  return new RedirectScript();
}

scriptProcess();
?>
