<?php
/*
 *  ActivityMon API implementation script
 *
 *  (c) Copyright 2018 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../scriptoutput.php');
include_once(__DIR__ . '/../../xml.php');
include_once(__DIR__ . '/../../notification.php');
include_once(__DIR__ . '/../../mail.php');
include_once(__DIR__ . '/../../Activation.php');

class ApiScript extends ScriptOutput
{
  private $unhandledAction = true;

  public function __construct()
  {
    parent::__construct();
  }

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
      // obtain activation parameters
      $type =        $environment->getParam('type');
      $fingerprint = $environment->getParam('fp');
      $comp =        $environment->getParam('comp');
      $installuuid = $environment->getParam('guid');
      $user =        $environment->getParam('user');
      $product =     $environment->getParam('product');
      $appver =      $environment->getParam('appver');
      $lang =        $environment->getParam('lang');

      // handle trial activation request
      $activation = null;
      if ($type == "trial")
      {
        $activation = new ActivationTrial($comp, $user, $product, $fingerprint, $installuuid);
      }

      // handle activation key request
      else if ($type == "key")
      {
        // obtain activation key parameters
        $customerno = $environment->getParam('cn');
        $hash = $environment->getParam('akh');

        $activation = new ActivationKey($comp, $user, $product, $fingerprint, $installuuid,
                                        $customerno, $hash);
      }

      // handle subscription activation request
      else if ($type == "subscription")
      {
        // obtain subscription activation parameters
        $login =   $environment->getParam('login');
        $pswdmd5 = $environment->getParam('pswdmd5');

        $activation = new ActivationSubscription($comp, $user, $product, $fingerprint, $installuuid,
                                                 $login, $pswdmd5);
      }

      else
      {
        // TODO: send warning e-mail
        $environment->exitScript(400);
      }

      // process activation details
      $activation->activate();

      // generate output for the client
      $this->setHttpHeader('Content-type: application/xml');
      $this->appendToOutput($activation->xml());
      //$this->appendToOutput($xml);

      $this->unhandledAction = false;
      return true;
    }

    // handle deactivation request
    else if ($action == 'deactivate')
    {
      // obtain activation parameters
      $activationuuid = $environment->getParam('act');

      $update = "UPDATE Activation SET Deactivated='" . $currentdatetime->format('Y-m-d') . "' WHERE " .
                "(Guid=UNHEX(REPLACE('" . $activationuuid . "', '-', ''))) AND (TrialValidUntil IS NULL)";
      sqlExecute($update);

      logInformation("Activation " . $activationuuid . " successfully deactivated");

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
                "nav, nis, n360, nss, ngc, avast, avg, eset, sedpc, avira, bitd, wdf) VALUES (" .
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
                sqlNull($wdf) . ")";
      sqlExecute($insert);
      $resultid = sqlInsertId();

      if (($operation == 'uninstall') && !empty($ureason))
      {
        actmonUninstallSurvey($product, $ureason, $uemail, $ucomment, $resultid);
      }

      $this->unhandledAction = false;
      return true;
    }

    return parent::handleAction($action);
  }

  public function invoke(): void
  {
    global $environment;
    global $request;

    parent::invoke();

    if ($this->unhandledAction)
    {
      $action = $environment->getParam('action');
      $useragent = $environment->getHttpUserAgent();

      if (!empty($action))
      {
        // TODO: send warning e-mail
        $log = "Unknown API action '$action', user agent '$useragent'";
        if ($request['bot'])
        {
          logInformation($log);
        }
        else
        {
          logError($log);
        }
      }

      $this->setHttpStatus(400);
      // TODO: throw exception
    }
  }
}
$page = new ApiScript();
?>