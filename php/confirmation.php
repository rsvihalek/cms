<?php
include_once 'mail.php';

function confirmAccount($user, $password, $type, $mailtemplate)
{
  global $environment;
  global $session;

  $confirmation = $environment->generateUuid();

  // TODO: delete previous pending confirmations for this e-mail address

  $to[$user] = $user;

  // prepare e-mail parameters
  $params['%1'] =                 $confirmation; // TODO: remove when e-mail templates do not use it
  $params['%CONFIRMATIONGUID%'] = $confirmation;
  $params['%2'] =                 $session['id']; // TODO: remove when e-mail templates do not use it
  $params['%SESSIONGUID%'] =      $session['id'];
  $params['%EMAIL%'] =            $user;

  // send e-mail to the user
  $mailid = mailSendTemplate($to, $mailtemplate, $GLOBALS['sessionlangid'], $params);

  // create generic confirmation record
  $insert = "INSERT INTO Confirmation (Guid, Type, RemoteAddrId, MailSentId) VALUES (" .
            "UNHEX('" . $confirmation . "'), " .
            $type . ", " .
            actmonRemoteAddrId() . ", " .
            $mailid . ")";
  sqlExecute($insert);

  // create account confirmation record
  $insert = "INSERT INTO ConfirmationAccount (ConfirmationGuid, Email, PasswordMd5) VALUES (" .
            "UNHEX('" . $confirmation . "'), " .
            "'" . strtolower($user) . "', " .
            "UNHEX('" . md5($password) . "'))";
  sqlExecute($insert);

  return $confirmation;
}

function confirmTimestamp($confirmation)
{
  // store confirmation timestamp
  $update = "UPDATE Confirmation SET Confirmed=CURRENT_TIMESTAMP " .
            "WHERE Guid=UNHEX('" . $confirmation . "') AND (Confirmed IS NULL)";
  sqlExecute($update);
}
?>
