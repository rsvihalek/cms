<?php
/*
 *  Activation implementation script
 *
 *  (c) Copyright 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

class Activation
{
  protected $uuid = '';
  protected $computer = '';
  protected $user = '';
  protected $type = '';
  protected $product = '';
  protected $fingerprint = '';
  protected $installuuid = '';
  protected $licenses = 0;
  protected $validuntil = '';
  protected $trialvaliduntil = '';
  protected $activationkeyuuid = '';
  protected $subscriptionuuid = '';
  protected $aes256userkey = '';
  protected $xml = '';

  public function __construct($computer, $user, $product, $fingerprint, $installuuid)
  {
    $this->computer =    $computer;
    $this->user =        $user;
    $this->product =     $product;
    $this->fingerprint = $fingerprint;
    $this->installuuid = $installuuid;
  }

  protected function generateXml(): void
  {
    // prepare stuff for the activation XML
    $domtree = new DOMDocument('1.0', 'UTF-8');
    $activationtag = $domtree->createElement('Activation');
    $activationtag = $domtree->appendChild($activationtag);

    $tag = $domtree->createElement('Fingerprint', $this->fingerprint);
    $activationtag->appendChild($tag);

    $tag = $domtree->createElement('Guid', actmonBin2Guid($this->uuid));
    $activationtag->appendChild($tag);

    $tag = $domtree->createElement('Type', $this->type);
    $activationtag->appendChild($tag);

    $tag = $domtree->createElement('ProductType', $this->product);
    $activationtag->appendChild($tag);

    $tag = $domtree->createElement('Licenses', $this->licenses);
    $activationtag->appendChild($tag);

    $validuntil = empty($this->trialvaliduntil) ? $this->validuntil : $this->trialvaliduntil;
    if (!empty($validuntil))
    {
      $tag = $domtree->createElement('ValidUntil', $validuntil);
      $activationtag->appendChild($tag);
    }

    if (!empty($this->updateuntil))
    {
      $tag = $domtree->createElement('UpdateUntil', $this->updateuntil);
      $activationtag->appendChild($tag);
    }

    if (!empty($this->aes256userkey))
    {
      $tag = $domtree->createElement('Aes256UserKey', $this->aes256userkey);
      $activationtag->appendChild($tag);
    }

    // sign the XML
    xmlSign($domtree, $activationtag);

    // generate XML from the DOM definition
    $this->xml = $domtree->saveXML();
  }

  private function normalizeUuid(string $uuid): string
  {
    if (empty($uuid))
    {
      return "NULL";
    }

    return "0x" . str_replace("-", "", $uuid);
  }

  protected function insertActivation(): void
  {
    global $request;

    $this->generateXml();

    // obtain remote address id
    $remoteaddrid = $request['remoteaddrid'];

    $escapedcomputer = sqlEscapeString($this->computer);
    $escapeduser = sqlEscapeString($this->user);
    $escapedproduct = sqlEscapeString($this->product);
    $escapedxml = sqlEscapeString($this->xml);

    $installuuid = $this->normalizeUuid($this->installuuid);
    $activationkeyuuid = $this->normalizeUuid($this->activationkeyuuid);
    $subscriptionuuid = $this->normalizeUuid($this->subscriptionuuid);
    $aes256userkey = $this->normalizeUuid($this->aes256userkey);

    $insert = "INSERT INTO Activation (Guid, RemoteAddrId, ComputerFingerprint, ComputerName, UserName, Product, " .
              "InstallationGuid, TrialValidUntil, ActivationKeyGuid, SubscriptionGuid, ActivationXML, Aes256UserKey) " .
              "VALUES (0x$this->uuid, $remoteaddrid, " .
              "UNHEX('$this->fingerprint'), " .
              "'$escapedcomputer', '$escapeduser', '$escapedproduct', $installuuid, " .
              (empty($this->trialvaliduntil) ? "NULL" : "'$this->trialvaliduntil'") . ", " .
              "$activationkeyuuid, $subscriptionuuid, '$escapedxml', $aes256userkey)";
    sqlExecute($insert);
  }

  public function xml(): string
  {
    return $this->xml;
  }
}

class ActivationKey extends Activation
{
  protected $customerno = 0;
  protected $hash = '';

  public function __construct($computer, $user, $product, $fingerprint, $installuuid, $customerno, $hash)
  {
    // call parent implementation
    parent::__construct($computer, $user, $product, $fingerprint, $installuuid);
  
    $this->type =       'key';
    $this->customerno = $customerno;
    $this->hash =       $hash;
  }

  public function activate(): void
  {
    global $environment;

    // find the activation key in the database
    $blacklisted = 0;
    $escapedhash = sqlEscapeString($this->hash);
    $select = "SELECT HEX(Guid) AS Guid, Blacklisted, Licenses, ValidUntil, UpdateUntil FROM ActivationKey WHERE " .
              "(CustomerNo=" . $this->customerno . ") AND (Hash=$escapedhash)";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (!empty($row))
    {
        $this->activationkeyuuid = $row['Guid'];
        $blacklisted =             $row['Blacklisted'];
        $this->licenses =          $row['Licenses'];
        $this->validuntil =        $row['ValidUntil'];
        $this->updateuntil =       $row['UpdateUntil'];
    }

    // TODO: validate activation key product with the client product sent

    if ($blacklisted)
    {
        // TODO: send warning e-mail
        logInformation("Activation key blacklisted: $this->customerno, $this->hash");
        $environment->exitScript(400);
    }

    if (empty($this->activationkeyuuid))
    {
        logWarning("Activation key not found: $this->customerno, $this->hash");
        $environment->exitScript(400);
    }

    // TODO: check for existing activation for the same computer and reuse it when exists

    // generate activation guid
    $this->uuid = $environment->generateUuid();

    // deactivate activations over the license count
    $select = "SELECT HEX(Guid) AS Guid FROM Activation WHERE (ActivationKeyGuid=UNHEX('$this->activationkeyuuid')) AND (Deactivated IS NULL) " .
              "ORDER BY Activated DESC LIMIT 1000 OFFSET " . ($this->licenses - 1); // - 1 because new record is not inserted yet
    $result = sqlSelect($select);
    while ($row = sqlFetchRow($result))
    {
        $deactivateguid = $row['Guid'];

        logInformation("Licenses count exceeded for $this->activationkeyuuid activation key, deactivating $deactivateguid");
        $update = "UPDATE Activation SET Deactivated='" . $currentdatetime->format('Y-m-d') . "' WHERE Guid=UNHEX('" . $deactivateguid . "')";
        sqlExecute($update);
    }
    sqlFreeResult($result);

    // insert new activation record
    $this->insertActivation();
  }
}

class ActivationSubscription extends Activation
{
  private $login = '';
  private $pswdmd5 = '';

  public function __construct($computer, $user, $product, $fingerprint, $installuuid, $login, $pswdmd5)
  {
    // call parent implementation
    parent::__construct($computer, $user, $product, $fingerprint, $installuuid);

    $this->type =    'subscription';
    $this->login =   $login;
    $this->pswdmd5 = $pswdmd5;
  }

  public function activate(): void
  {
    global $environment;

    // obtain account and user information
    $escapedlogin = sqlEscapeString($this->login);
    $select = "SELECT HEX(au.PasswordMd5) AS PasswordMd5, au.AccountId, au.LanguageId " .
              "FROM AccountUser au WHERE Login='$escapedlogin'";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);
    if (empty($row))
    {
      logWarning("Unknown account: $this->login account");
      $environment->exitScript(400);
    }
    if (strtolower($this->pswdmd5) != strtolower($row['PasswordMd5']))
    {
      logWarning("Invalid password for '$this->login' account");
      $environment->exitScript(400);
    }
    $accountid = $row['AccountId'];
    $langid = $row['LanguageId'];

    // find subscription
    $escapedproduct = sqlEscapeString($this->product);
    $currentdatetime = $environment->getCurrentDateTime();
    $select = sprintf("SELECT HEX(Guid) AS Uuid, Licenses, ValidUntil " .
                      "FROM Subscription s LEFT OUTER JOIN Product p ON s.ProductId=p.Id " .
                      "LEFT OUTER JOIN SetupProduct sp ON p.SetupProductId=sp.Id " .
                      "WHERE AccountId=%d AND ValidUntil>='%s' AND sp.Name='%s'",
                      $accountid,
                      $currentdatetime->format('Y-m-d'),
                      $escapedproduct);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);
    if (empty($row))
    {
      logWarning("No subscription for '$this->login', account $accountid");

      // send e-mail to the account owner
      $to = [
        $this->login => $this->login
      ];
      $params = [];
      $attachments = [];
      mailSendTemplate($to, 'MailNoSubscription', $langid, $params, $attachments);

      $environment->exitScript(404);
    }
    $this->subscriptionuuid = $row['Uuid'];
    $this->licenses =         $row['Licenses'];
    $this->validuntil =       $row['ValidUntil'];

    // check for the already existing activation
    $select = "SELECT HEX(Guid) AS Uuid, ActivationXml FROM Activation " .
              "WHERE SubscriptionGuid=0x$this->subscriptionuuid AND ComputerFingerPrint=0x$this->fingerprint";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      // TODO: deactivate activations over the license count

      // generate activation uuid
      $this->uuid = $environment->generateUuid();

      // generate AES256 user key when needed
      if ($this->product == 'cloud-parental') // TODO: hardcoded product name :-(
      {
        $this->aes256userkey = $environment->generateUuid() . $environment->generateUuid();
      }

      // insert new activation record
      $this->insertActivation();
    }
    else
    {
      //logDebug("Activation found");
      $this->xml = $row['ActivationXml'];

      // TODO: check for the empty activation XML
    }
  }
}

class ActivationTrial extends Activation
{
  public function __construct($computer, $user, $product, $fingerprint, $installuuid)
  {
    // call parent implementation
    parent::__construct($computer, $user, $product, $fingerprint, $installuuid);

    $this->type =     'trial';
    $this->licenses = 1;
  }

  public function activate(): void
  {
    global $environment;

    // generate trial valid until timestamp
    $currentdatetime = $environment->getCurrentDateTime();
    $trialvaliduntil = clone $currentdatetime;
    $trialvaliduntil->add(DateInterval::createFromDateString('8 day'));
    $lastinvalid = clone $currentdatetime;
    $lastinvalid->sub(DateInterval::createFromDateString('6 month'));

    // check for previous activations from the computer with same fingerprint
    $select = "SELECT Guid, TrialValidUntil, ActivationXml, ('" . $currentdatetime->format('Y-m-d') . "' < TrialValidUntil) AS Valid " .
              "FROM Activation WHERE " .
              "ComputerFingerprint=0x$this->fingerprint AND (TrialValidUntil > '" . $lastinvalid->format('Y-m-d') . "') " .
              "ORDER BY Activated DESC LIMIT 1";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      // generate activation guid
      $this->uuid = $environment->generateUuid();
      $this->trialvaliduntil = $trialvaliduntil->format('Y-m-d');

      // insert new activation record
      $this->insertActivation();
    }
    else
    {
      // obtain last activation info
      $this->activationuuid =  $row['Guid'];
      $this->trialvaliduntil = $row['TrialValidUntil'];
      $valid =                 $row['Valid'];

      if (!$valid)
      {
        logInformation("Trial activation rejected for computer $this->fingerprint");
        $environment->exitScript(400);
      }

      // reuse previously generated activation XML
      $this->xml = $row['ActivationXml'];
    }
  }
}
?>