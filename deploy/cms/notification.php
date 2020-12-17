<?php
/*
 *  Mail notifications
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/actmon.php');

function notificationMail($subject, $mail)
{
  global $environment;

  $mailer = $environment->createMailer();
  $mailer->SetFrom('info@ActivityMon.com', 'ActivityMon Software');
  $mailer->Subject = $subject;
  $mailer->Body = $mail;
  $mailer->addAddress('svihalek@ActivityMon.com');
  $mailer->Send();
}

function notificationHtmlStart()
{
  $GLOBALS['html'] = "<!DOCTYPE html>\n" .
                     "<html>\n" .
                     "<head><meta http-equiv=\"Content-Type\" content=\"text/html; charset=utf-8\" /></head>\n" .
                     "<body>\n";                     
}

function notificationHtmlEnd()
{
  $html = $GLOBALS['html'];
  $html .= "</body>\n" .
           "</html>\n";
  $GLOBALS['html'] = $html;
}

function notificationHtmlTableStart()
{
  $html = $GLOBALS['html'];
  $html .= "<table>\n";
  $GLOBALS['html'] = $html;
}

function notificationHtmlTableEnd()
{
  $html = $GLOBALS['html'];
  $html .= "</table>\n";
  $GLOBALS['html'] = $html;
}

function notificationHtmlTableRow($label, $value)
{
  if (!empty($value))
  {
    $html = $GLOBALS['html'];
    $html .= "<tr><td>" . $label . ":</td>" .
             "<td>" . $value . "</td></tr>\n";
    $GLOBALS['html'] = $html;
  }
}
?>
