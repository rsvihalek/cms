<?php
/*
 *  Mailing helper
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/File.php');
include_once(__DIR__ . '/constants.php');

function mailSendTemplate($to, $template, $langid, $params=[], $attachments=null)
{
  global $environment;

  // obtain HTML template
  $select = "SELECT Title, Content FROM ContentTemplate ct LEFT OUTER JOIN Content c ON ct.ContentId=c.Id " .
            "WHERE c.Name='" . $template . "' AND ct.LanguageId=" . $langid;
  $result = sqlSelect($select);

  $row = sqlFetchRow($result);
  if (!empty($row))
  {
    $subject = $row['Title'];
    $html = $row['Content'];
  }
  sqlFreeResult($result);

  // check for non-existing template
  if (empty($html))
  {
    // TODO: send warning e-mail
  }

  // add generic parameters
  $params['%SITE%'] = $environment->getHttpHost();
  $params['%ACCOUNTCZ%'] = ACCOUNT_CZ;
//  $params['%ACCOUNTSK%'] = ACCOUNT_SK;
  $params['%IBAN%'] =      IBAN;
  $params['%BIC%'] =       BIC;

  // replace parameters in the obtained HTML template
  actmonReplace($html, $params);
  actmonReplace($subject, $params);

  $mail = $environment->createMailer();
  $mail->SetFrom('info@ActivityMon.com', 'ActivityMon Software');
  $mail->Subject = $subject;
  $mail->Body = $html;

  // create record for the e-mail to be sent
  $datetime = $environment->getCurrentDateTime();
  $insert = sprintf("INSERT INTO MailSent (Timestamp, Subject, Html) " .
                    "VALUES ('%s', '%s', '%s')",
                    $datetime->format('Y-m-d H:i:s'),
                    $subject,
                    $html);
  sqlExecute($insert);
  $sentmailid = sqlInsertId();

  // add destination addresses
  foreach ($to as $email => $name)
  {
    $insert = "INSERT INTO MailSentTo (MailSentId, Name, Email) VALUES (" .
              $sentmailid . ", " .
              "'" . $name . "', " .
              "'" . $email . "')";
    sqlExecute($insert);

    $mail->AddAddress($email, $name);
  }
  $mail->AddBCC('svihalek@activitymon.com');

  // add attachments
  if (!empty($attachments))
  {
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
  }

  // send e-mail
  $mail->Send();

  return $sentmailid;
}
?>
