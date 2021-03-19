<?php
/*
 *  Mail confirmations
 *
 *  (c) Copyright 2018 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/mail.php');

function confirmAccount($user, $password, $type, $mailtemplate, $cartUuid=null)
{
  global $environment;
  global $request;
  global $session;

  $confirmation = $environment->generateUuid();

  // TODO: delete previous pending confirmations for this e-mail address

  $to[$user] = $user;

  // prepare e-mail arguments
  $args = [
    'confirmationuuid' => $confirmation,
    'sessionuuid' =>      $session['id'],
    'email' =>            $user
  ];

  // send e-mail to the user
  $mailid = mailSendTemplate($to, $mailtemplate, $session['langid'], $args);

  // create generic confirmation record
  $insert = "INSERT INTO Confirmation (Guid, Type, RemoteAddrId, MailSentId) VALUES (" .
            "UNHEX('" . $confirmation . "'), " .
            $type . ", " .
            $request['remoteaddrid'] . ", " .
            $mailid . ")";
  sqlExecute($insert);

  // create account confirmation record
  $insert = "INSERT INTO ConfirmationAccount (ConfirmationGuid, Email, PasswordMd5, CartUuid) VALUES (" .
            "UNHEX('" . $confirmation . "'), " .
            "'" . strtolower($user) . "', " .
            "UNHEX('" . md5($password) . "'), " .
            sqlNullUuid($cartUuid) . ")";
  sqlExecute($insert);

  return $confirmation;
}

function confirmTimestamp($confirmation)
{
  global $environment;
  
  // store confirmation timestamp
  $currentdatetime = $environment->getCurrentDateTime();
  $update = "UPDATE Confirmation SET Confirmed='" . $currentdatetime->format('Y-m-d H:i:s') . "' " .
            "WHERE Guid=UNHEX('" . $confirmation . "') AND (Confirmed IS NULL)";
  sqlExecute($update);
}
?>
