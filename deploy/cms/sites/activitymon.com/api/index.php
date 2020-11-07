<?php
include_once(__DIR__ . '/../../../script.php');
include_once(__DIR__ . '/../../../xml.php');
include_once(__DIR__ . '/../../../notification.php');
include_once(__DIR__ . '/../../../mail.php');

class ApiScript extends Script
{
  private $unhandledAction = true;

  public function handleAction($action)
  {
    global $environment;
    global $request;

    $currentdatetime = $environment->getCurrentDateTime();
    
    // handle application check for the time
    if ($action == 'time')
    {
      // obtain time check parameters
      $guid =        $environment->getParam('guid');
      $fingerprint = $environment->getParam('fp');
      $cn =          $environment->getParam('cn');
      $akh =         $environment->getParam('akh');
      // TODO: obtain subscription

      $this->unhandledAction = false;
      return true;
    }

    // handle activation request
    else if ($action == 'activate')
    {
      $activationkeyguid = null;
      $trialvaliduntil = null;

      // obtain activation parameters
      $type =        $environment->getParam('type');
      $fingerprint = $environment->getParam('fp');
      $comp =        $environment->getParam('comp');
      $guid =        $environment->getParam('guid');
      $user =        $environment->getParam('user');
      $product =     $environment->getParam('product');
      $appver =      $environment->getParam('appver');
      $lang =        $environment->getParam('lang');

      // obtain remote address id
      $remoteaddrid = $request['remoteaddrid'];

      // prepare stuff for the activation XML
      $domtree = new DOMDocument('1.0', 'UTF-8');
      $activationtag = $domtree->createElement('Activation');
      $activationtag = $domtree->appendChild($activationtag);

      $fingerprinttag = $domtree->createElement('Fingerprint', $fingerprint);
      $activationtag->appendChild($fingerprinttag);

      // handle trial activation request
      if ($type == "trial")
      {
        // generate trial valid until timestamp
        $trialvaliduntil = clone $currentdatetime;
        $trialvaliduntil->add(DateInterval::createFromDateString('8 day'));
        $lastinvalid = clone $currentdatetime;
        $lastinvalid->sub(DateInterval::createFromDateString('6 month'));

        // check for previous activations from the computer with same fingerprint
        $select = "SELECT Guid, TrialValidUntil, ActivationXml, ('" . $currentdatetime->format('Y-m-d') . "' < TrialValidUntil) AS Valid FROM Activation WHERE " .
                  "ComputerFingerprint=UNHEX('" . $fingerprint . "') AND (TrialValidUntil > '" . $lastinvalid->format('Y-m-d') . "') " .
                  "ORDER BY Activated DESC LIMIT 1";
        $result = sqlSelect($select);
        $row = sqlFetchRow($result);
        if (!empty($row))
        {
          // obtain last activation info
          $activationguid =  $row['Guid'];
          $trialvaliduntil = $row['TrialValidUntil'];
          $valid =           $row['Valid'];

          if (!$valid)
          {
            logInformation("Trial activation rejected for computer " . $fingerprint);
            $environment->exitScript(400);
          }

          // reuse previously generated activation XML
          $xml = $row['ActivationXml'];
        }
        sqlFreeResult($result);

        if (empty($xml))
        {
          // generate activation guid
          $activationguid = $environment->generateUuid();

          // generate activation XML
          $guidtag = $domtree->createElement('Guid', actmonBin2Guid($activationguid));
          $activationtag->appendChild($guidtag);

          $validuntiltag = $domtree->createElement('ValidUntil', $trialvaliduntil->format('Y-m-d'));
          $activationtag->appendChild($validuntiltag);

          $typetag = $domtree->createElement('Type', 'trial');
          $activationtag->appendChild($typetag);

          // TODO: value must depend on the product sent from the client
          $typetag = $domtree->createElement('ProductType', 'parental');
          $activationtag->appendChild($typetag);

          $tag = $domtree->createElement('Licenses', '1');
          $activationtag->appendChild($tag);
        }
      }

      // handle activation key request
      else if ($type == "key")
      {
        // obtain activation key parameters
        $customerno = $environment->getParam('cn');
        $hash = $environment->getParam('akh');

        // find the activation key in the database
        $blacklisted = 0;
        $select = "SELECT HEX(Guid) AS Guid, Blacklisted, Licenses, ValidUntil, UpdateUntil FROM ActivationKey WHERE " .
                  "(CustomerNo=" . $customerno . ") AND (Hash=" . $hash . ")";
        $result = sqlSelect($select);
        $row = sqlFetchRow($result);
        if (!empty($row))
        {
          $activationkeyguid = $row['Guid'];
          $blacklisted =       $row['Blacklisted'];
          $licenses =          $row['Licenses'];
          $validuntil =        $row['ValidUntil'];
          $updateuntil =       $row['UpdateUntil'];
        }
        sqlFreeResult($result);

        // TODO: validate activation key product with the client product sent

        if ($blacklisted)
        {
          // TODO: send warning e-mail
          logInformation("Activation key blacklisted: " . $customerno . ", " . $hash);
          $environment->exitScript(400);
        }

        if (empty($activationkeyguid))
        {
          logWarning("Activation key not found: " . $customerno . ", " . $hash);
          $environment->exitScript(400);
        }

        // TODO: check for existing activation for the same computer and reuse it when exists

        // generate activation guid
        $activationguid = $environment->generateUuid();

        // deactivate activations over the license count
        $select = "SELECT HEX(Guid) AS Guid FROM Activation WHERE (ActivationKeyGuid=UNHEX('" . $activationkeyguid . "')) AND (Deactivated IS NULL) " .
                  "ORDER BY Activated DESC LIMIT 1000 OFFSET " . ($licenses - 1); // - 1 because new record is not inserted yet
        $result = sqlSelect($select);
        $row = sqlFetchRow($result);
        while (!empty($row))
        {
          $deactivateguid = $row['Guid'];

          logInformation("Licenses count exceeded for " . $activationkeyguid . " activation key, deactivating " . $deactivateguid);
          $update = "UPDATE Activation SET Deactivated='" . $currentdatetime->format('Y-m-d') . "' WHERE Guid=UNHEX('" . $deactivateguid . "')";
          sqlExecute($update);

          $row = sqlFetchRow($result);
        }
        sqlFreeResult($result);

        // generate activation XML
        $guidtag = $domtree->createElement('Guid', actmonBin2Guid($activationguid));
        $activationtag->appendChild($guidtag);

        $typetag = $domtree->createElement('Type', 'key');
        $activationtag->appendChild($typetag);

        // TODO: value must depend on the product sent from the client
        $typetag = $domtree->createElement('ProductType', 'parental');
        $activationtag->appendChild($typetag);

        $licensestag = $domtree->createElement('Licenses', $licenses);
        $activationtag->appendChild($licensestag);

        if (isset($validuntil))
        {
          $validuntiltag = $domtree->createElement('ValidUntil', $validuntil);
          $activationtag->appendChild($validuntiltag);
        }

        $updateuntiltag = $domtree->createElement('UpdateUntil', $updateuntil);
        $activationtag->appendChild($updateuntiltag);
      }

      // handle subscription activation request
      else if ($type == "subscription")
      {
        //logDebug("Activate subscription");

        // obtain activation key parameters
        $login =   $environment->getParam('login');
        $pswdmd5 = $environment->getParam('pswdmd5');

        // obtain account and user information
        $select = sprintf("SELECT HEX(au.PasswordMd5) AS PasswordMd5, au.AccountId, au.LanguageId " .
                          "FROM AccountUser au WHERE Login='%s'",
                          sqlEscapeString($login));
        $result = sqlSelect($select);
        $row = sqlFetchRow($result);
        sqlFreeResult($result);
        if (empty($row))
        {
          logWarning("Unknown account: $login account");
          $environment->exitScript(400);
        }
        if (strtolower($pswdmd5) != strtolower($row['PasswordMd5']))
        {
          logWarning("Invalid password for '$login ' account");
          $environment->exitScript(400);
        }
        $accountid = $row['AccountId'];
        $langid = $row['LanguageId'];

        // find subscription
        // TODO: check the product
        $select = sprintf("SELECT HEX(Guid) AS Uuid, Licenses, ValidUntil FROM Subscription " .
                          "WHERE AccountId=%d AND ValidUntil>='%s'",
                          $accountid,
                          $currentdatetime->format('Y-m-d'));
        $result = sqlSelect($select);
        $row = sqlFetchRow($result);
        sqlFreeResult($result);
        if (empty($row))
        {
          logWarning("No subscription for '$login', account $accountid");

          // send e-mail to the account owner
          $to = [
            $login => $login
          ];
          $params = [];
          $attachments = [];
          mailSendTemplate($to, 'MailNoSubscription', $langid, $params, $attachments);

          $environment->exitScript(404);
        }
        $subscriptionguid = $row['Uuid'];
        $licenses =         $row['Licenses'];
        $validuntil =       $row['ValidUntil'];

        // check for the already existing activation
        $select = sprintf("SELECT HEX(Guid) AS Uuid, ActivationXml FROM Activation " .
                          "WHERE SubscriptionGuid=0x%s AND ComputerFingerPrint=0x%s",
                          $subscriptionguid,
                          $fingerprint);
        $result = sqlSelect($select);
        $row = sqlFetchRow($result);
        sqlFreeResult($result);
        if (empty($row))
        {
          //logDebug("No existing activation");

          // generate activation uuid
          $activationguid = $environment->generateUuid();

          // TODO: deactivate activations over the license count

          // generate activation XML
          $tag = $domtree->createElement('Guid', actmonBin2Guid($activationguid));
          $activationtag->appendChild($tag);

          $tag = $domtree->createElement('Type', 'subscription');
          $activationtag->appendChild($tag);

          // TODO: value must depend on the subscription and the product sent from the client
          $tag = $domtree->createElement('ProductType', 'parental');
          $activationtag->appendChild($tag);

          $tag = $domtree->createElement('Licenses', $licenses);
          $activationtag->appendChild($tag);

          $tag = $domtree->createElement('ValidUntil', $validuntil);
          $activationtag->appendChild($tag);
        }
        else
        {
          //logDebug("Activation found");
          $xml = $row['ActivationXml'];
        }
      }

      else
      {
        // TODO: send warning e-mail
        $environment->exitScript(400);
      }

      if (empty($xml))
      {
        // sign the XML
        xmlSign($domtree, $activationtag);

        // generate XML from the DOM definition
        $xml = $domtree->saveXML();

        // create activation record
        $insert = "INSERT INTO Activation (Guid, RemoteAddrId, ComputerFingerprint, ComputerName, UserName, Product, " .
                  "InstallationGuid, TrialValidUntil, ActivationKeyGuid, SubscriptionGuid, ActivationXML) VALUES (" .
                  "UNHEX(REPLACE('" . $activationguid . "', '-', '')), " .
                  $remoteaddrid . ", " .
                  "UNHEX('" . $fingerprint . "'), " .
                  "'" . sqlEscapeString($comp) . "', " .
                  "'" . sqlEscapeString($user) . "', " .
                  "'" . sqlEscapeString($product) . "', " .
                  "UNHEX(REPLACE('" . $guid . "', '-', '')), " .
                  (($trialvaliduntil == null) ? "NULL" : ("'" . $trialvaliduntil->format('Y-m-d')) . "'") . ", " .
                  (empty($activationkeyguid) ? "NULL" : ("UNHEX('" . $activationkeyguid . "')")) . ", " .
                  (empty($subscriptionguid) ? "NULL" : ("UNHEX('" . $subscriptionguid . "')")) . ", " .
                  "'" . sqlEscapeString($xml) . "')";
        sqlExecute($insert);
      }

      // generate output for the client
      $this->setHttpHeader('Content-type: application/xml');
      $this->appendToOutput($xml);

      $this->unhandledAction = false;
      return true;
    }

    // handle deactivation request
    else if ($action == 'deactivate')
    {
      // obtain activation parameters
      $activationguid = $environment->getParam('act');

      $update = "UPDATE Activation SET Deactivated='" . $currentdatetime->format('Y-m-d') . "' WHERE " .
                "(Guid=UNHEX(REPLACE('" . $activationguid . "', '-', ''))) AND (TrialValidUntil IS NULL)";
      sqlExecute($update);

      logInformation("Activation " . $activationguid . " successfully deactivated");

      $this->unhandledAction = false;
      return true;
    }

    // handle setup result
    else if ($action == 'setup')
    {
      // obtain setup result parameters
      $product =     $environment->getParam('product'); // parental|commercial|network
      $operation =   $environment->getParam('oper');    // install|update|repair|uninstall
      $result =      $environment->getParam('res');     // success|cancel:|noupdate|oldos|notadmin|interr
      $type =        $environment->getParam('type');    // all|current|hidden
      $os =          $environment->getParam('os');
      $appver =      $environment->getParam('appver');
      $lang =        $environment->getParam('lang');
      $fingerprint = $environment->getParam('fp');
      $guid =        $environment->getParam('guid');
      $nav =         $environment->getParam('nav');
      $nis =         $environment->getParam('nis');
      $n360 =        $environment->getParam('n360');
      $nss =         $environment->getParam('nss');
      $ngc =         $environment->getParam('ngc');
      $avast =       $environment->getParam('avast');
      $avg =         $environment->getParam('avg');
      $eset =        $environment->getParam('eset');
      $sedpc =       $environment->getParam('sedpc');
      $avira =       $environment->getParam('avira');
      $bitd =        $environment->getParam('bitd');
      $wdf =         $environment->getParam('wdf');
      $ureason =     $environment->getParam('ureason');
      $uemail =      $environment->getParam('uemail');
      $ucomment =    $environment->getParam('ucomment');

      // detect internal installation
      $internal = actmonIsBackEndAddr();

      if (!empty($lang))
      {
        $langid = actmonLanguageId($lang);
      }

      // store setup information
      $insert = "INSERT INTO SetupResult (RemoteAddrId, Product, Operation, Result, Type, MachineFingerprint, InstallationGuid, " .
                "AppVersionId, LanguageId, OSVersionId, Internal, " .
                "nav, nis, n360, nss, ngc, avast, avg, eset, sedpc, avira, bitd, wdf, " .
                "UninstallReason, UninstallEmail, UninstallComment) VALUES (" .
                $request['remoteaddrid'] . ", " .
                "'" . $product . "', " .
                "'" . $operation . "', " .
                sqlNullString($result) . ", " .
                "'" . $type . "', " .
                (empty($fingerprint) ? "NULL" : "UNHEX('" . $fingerprint . "')") . ", " .
                "UNHEX(REPLACE('" . $guid . "', '-', '')), " .
                actmonAppVersionId($appver) . ", " . 
                sqlNull($langid) . ", " .
                actmonOSVersionId($os) . ", " .
                $internal . ", " .
                sqlNull($nav) . ", " .
                sqlNull($nis) . ", " .
                sqlNull($n360) . ", " .
                sqlNull($nss) . ", " .
                sqlNull($ngc) . ", " .
                sqlNull($avast) . ", " .
                sqlNull($avg) . ", " .
                sqlNull($eset) . ", " .
                sqlNull($sedpc) . ", " .
                sqlNull($avira) . ", " .
                sqlNull($bitd) . ", " .
                sqlNull($wdf) . ", " .
                sqlNullString($ureason) . ", " .
                sqlNullString($uemail) . ", " .
                sqlNullString($ucomment) . ")";
      sqlExecute($insert);

      // send e-mail notification when e-mail provided during the uninstall
      if (!empty($uemail))
      {
        $mail = "<!DOCTYPE html>\n" .
                "<html>\n" .
                "<head><meta http-equiv=\"Content-Type\" content=\"text/html; charset=utf-8\" /></head>\n" .
                "<body>\n" .
                "<p>" . $uemail . "</p>\n" .
                "<p>" . $ureason . "</p>\n" .
                "<p>" . $ucomment . "</p>\n" .
                "</body>\n" .
                "</html>\n";

        // TODO: use some template mechanism for mailing
        notificationMail('Uninstall comment', $mail);
      }

      $this->unhandledAction = false;
      return true;
    }

    return parent::handleAction($action);
  }

  public function invoke()
  {
    global $environment;
    global $request;

    parent::invoke();

    if ($this->unhandledAction)
    {
      $action = $environment->getParam('action');
      $useragent = $environment->getHttpUserAgent();

      // TODO: send warning e-mail
      $log = "Unknown API action '" . $action . "', user agent '" . $useragent . "'";
      if ($request['bot'])
      {
        logInformation($log);
      }
      else
      {
        logError($log);
      }
      $this->setHttpStatus(400);
      // TODO: throw exception
    }
  }
}
function scriptCreate()
{
  return new ApiScript();
}

scriptProcess();
?>
