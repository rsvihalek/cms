<?php
include_once(__DIR__ . '/../File.php');
include_once(__DIR__ . '/../script.php');

class ScriptPostUpdate extends Script
{
  public function invoke(): void
  {
    global $dbcredentials;

    logInformation("Post update processing started...");

    actmonCleanupCacheTwig();
    actmonCleanupCacheSites();
    
    $this->mailAttachmentsToFiles();
    $this->mailTemplatesToContent();
    $this->setContentTimestamps();
    //$this->updateOSLabels();

    // finalize database changes
    $user =     $dbcredentials['user'];
    $password = $dbcredentials['password'];
    $database = $dbcredentials['database'];

    $scriptPath = __DIR__ . '/actmon/post-update.sql';
    $cmdline = "mysql --user=$user --password=$password --database=$database -t " .
               "<$scriptPath";
    exec($cmdline);

    logInformation("Post update processing finished...");
  }

  private function mailAttachmentsToFiles(): void
  {
    logInformation("Moving mail attachments to files...");

    sqlBeginTransaction();
    $query = sprintf("SELECT Id, Name, Attachment FROM MailSentAttachment");
    $result = sqlSelect($query);

    while ($row = sqlFetchRow($result))
    {
      $id =         $row['Id'];
      $name =       $row['Name'];
      $attachment = $row['Attachment'];

      $file = new FileContent($name, $attachment, FILE_TYPE_FROMEXTENSION);

      $insert = sprintf("UPDATE MailSentAttachment SET FileNamedId=%d " .
                        "WHERE Id=%d",
                        $file->getFileNamedId(),
                        $id);
      sqlExecute($insert);
    }
    sqlFreeResult($result);
    sqlCommitTransaction();
  }

  private function mailTemplatesToContent(): void
  {
    $mails = [
      'account' =>          'MailAccount',
      'account-shop' =>     'MailAccountShop',
      'account-reset' =>    'MailAccountReset',
      'accounting-forms' => 'MailAccountingForms',
      'order' =>            'MailOrder',
      'order-cancel' =>     'MailOrderCancel',
      'payment' =>          'MailPayment',
      'custom-invoice' =>   'MailCustomInvoice',
      'no-subscription' =>  'MailNoSubscription',
    ];

    foreach($mails as $mail => $content)
    {
      $select = sprintf("SELECT Id FROM Mail WHERE Name='%s'",
                        $mail);
      $mailid = sqlSelectId($select);

      $insert = sprintf("INSERT INTO Content(Name) ".
                        "VALUES ('%s')",
                        $content);
      sqlExecute($insert);
      $contentid = sqlInsertId();

      $insert = sprintf("INSERT INTO ContentTemplate(ContentId, LanguageId, Title, Content) " .
                        "SELECT %d, LanguageId, Subject, Html FROM MailTemplate WHERE MailId=%d",
                        $contentid,
                        $mailid);
      sqlExecute($insert);
    }
  }

  private function setContentTimestamps(): void
  {
    global $environment;

    $currentdatetime = $environment->getCurrentDateTime();
    $timestamp = $currentdatetime->format('Y-m-d H:i:s');
    $update = sprintf("UPDATE ContentTemplate SET Created='%s', Changed='%s'",
                      $timestamp, $timestamp);
    sqlExecute($update);
  }

  /*  private function updateOSLabels(): void
  {
    logInformation("Updating operating system labels...");
    $query = sprintf("SELECT osv.Id, os.Name AS OS, osa.Name As Architecture, osr.Name AS Role, Major, Minor, Build " .
                     "FROM OSVersion osv LEFT OUTER JOIN OS os ON osv.OSId=os.Id " .
                     "LEFT OUTER JOIN OSArchitecture osa ON osv.ArchitectureId=osa.Id " .
                     "LEFT OUTER JOIN OSRole osr ON osv.RoleId=osr.Id");
    $result = sqlSelect($query);

    while ($row = sqlFetchRow($result))
    {
      $id =           $row['Id'];
      $os =           $row['OS'];
      $architecture = $row['Architecture'];
      $role =         $row['Role'];
      $major =        $row['Major'];
      $minor =        $row['Minor'];
      $build =        $row['Build'];

      $label = actmonOSLabel($os, $architecture, $role, $major, $minor, $build);

      $update = "UPDATE OSVersion SET Label='$label' WHERE Id=$id";
      sqlExecute($update);
    }
    sqlFreeResult($result);
  }*/
}
function scriptCreate()
{
  return new ScriptPostUpdate();
}

scriptProcess();
?>