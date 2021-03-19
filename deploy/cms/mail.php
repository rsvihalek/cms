<?php
/*
 *  Mailing helper
 *
 *  (c) Copyright 2018 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/File.php');
include_once(__DIR__ . '/constants.php');

function mailSendTemplate(array $to, string $template, int $langid, array $args=[], array $attachments=[]): int
{
  global $environment;
  global $twig;

  // obtain HTML template
  $select = sprintf("SELECT ct.Title, ct.Content " .
                    "FROM ContentTemplate ct LEFT OUTER JOIN Content c ON ct.ContentId=c.Id " .
                    "WHERE c.Name='%s' AND ct.LanguageId=%d",
                    $template,
                    $langid);
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  // check for non-existing template
  if (empty($row))
  {
    // TODO: send warning e-mail
    logWarning("No content available for $template mail template");
    return 0;
  }

  $subject = $row['Title'];
  $body =    $row['Content'];

  // add generic parameters
  $args['site'] =       $environment->getHttpHost();
  $args['iban'] =       IBAN;
  $args['bic'] =        BIC;
  $args['account_cs'] = ACCOUNT_CZ;
//  $args['%ACCOUNTSK%'] = ACCOUNT_SK;

  $destination = [];
  foreach ($to as $email => $name)
  {
    $recipient = [
      'name' =>  $name,
      'email' => $email
    ];
    array_push($destination, $recipient);
  }
  $args['to'] = $destination;

  // replace parameters in the obtained HTML template
  $twigTemplate = $twig->createTemplate($body);
  $body = $twigTemplate->render($args);

  $twigTemplate = $twig->createTemplate($subject);
  $subject = $twigTemplate->render($args);

  $mail = $environment->createMailer();
  $mail->SetFrom('info@ActivityMon.com', 'ActivityMon Software');
  $mail->Subject = $subject;
  $mail->Body = $body;

  // create record for the e-mail to be sent
  $datetime = $environment->getCurrentDateTime();
  $insert = sprintf("INSERT INTO MailSent (Timestamp, Subject, Html) " .
                    "VALUES ('%s', '%s', '%s')",
                    $datetime->format('Y-m-d H:i:s'),
                    sqlEscapeString($subject),
                    sqlEscapeString($body));
  sqlExecute($insert);
  $sentmailid = sqlInsertId();

  // add destination addresses
  foreach ($to as $email => $name)
  {
    $insert = sprintf("INSERT INTO MailSentTo (MailSentId, Name, Email) " .
                      "VALUES (%d, '%s', '%s')",
                      $sentmailid,
                      sqlEscapeString($name),
                      sqlEscapeString($email));
    sqlExecute($insert);

    $mail->AddAddress($email, $name);
  }
  $mail->AddBCC('svihalek@activitymon.com');

  // add attachments
  foreach ($attachments as $name => $attachment)
  {
    $file = new FileContent($name, $attachment, FILE_TYPE_FROMEXTENSION);

    $insert = sprintf("INSERT INTO MailSentAttachment (MailSentId, FileNamedId) " .
                      "VALUES (%d, %d)",
                      $sentmailid,
                      $file->getFileNamedId());
    sqlExecute($insert);

    $mail->AddStringAttachment($attachment, $name);
  } 

  // send e-mail
  $mail->Send();

  return $sentmailid;
}
?>
