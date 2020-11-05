<?php
include_once(__DIR__ . '/page.php');

class PageAdminMails extends PageAdmin
{
  public function __construct ()
  {
    parent::__construct();

    $this->links['AdminContentNode'] = '';
    $this->links['AdminMailAttachment'] = '';

    $this->texts['Content'] = '';
  }

  function title(): string
  {
    return $this->texts['Content'];
  }

  public function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'create')
    {
      $name =       $environment->getParam('name');
      $script =     $environment->getParam('script');
      $parameters = $environment->getParam('parameters');

      $escapedScript = sqlEscapeString($script);
      $insert = sprintf("INSERT INTO Content(Name, Script, Parameters) " .
                        "VALUES ('%s', %s, %d)",
                        sqlEscapeString($name),
                        empty($script) ? 'NULL' : "'$escapedScript'",
                        $parameters);
      sqlExecute($insert);

      return true;
    }

    return parent::handleAdminAction($action);
  }
  
  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $mails = [];
    $select = sprintf("SELECT ms.Id, ms.Subject, ms.Timestamp, mst.Email AS 'To' " .
                      "FROM MailSent ms LEFT OUTER JOIN MailSentTo mst ON mst.MailSentId=ms.Id " .
                      "ORDER BY ms.Timestamp DESC, ms.Id DESC");
    $result = sqlSelect($select);

    while ($row = sqlFetchRow($result))
    {
      $mailid =    $row['Id'];
      $subject =   $row['Subject'];
      $timestamp = $row['Timestamp'];
      $to =        $row['To'];

      // TODO: handle multiple recipients

      $attachments = [];
      $select = sprintf("SELECT msa.Id, fn.Name, f.Size " .
                        "FROM MailSentAttachment msa LEFT OUTER JOIN FileNamed fn ON msa.FileNamedId=fn.Id " .
                        "LEFT OUTER JOIN File f ON fn.FileId=f.Id " .
                        "WHERE msa.MailSentId=%d",
                        $mailid);
      $attachmentresult = sqlSelect($select);
      while ($attachmentrow = sqlFetchRow($attachmentresult))
      {
        $attachmentid = $attachmentrow['Id'];
        $name         = $attachmentrow['Name'];
        $size         = $attachmentrow['Size'];

        $attachment = [
          'id' =>   $attachmentid,
          'name' => $name,
          'size' => frontendSize($size)
        ];
        array_push($attachments, $attachment);
      }
      sqlFreeResult($attachmentresult);

      $mail = [
        'id' =>          $mailid,
        'subject' =>     $subject,
        'timestamp' =>   $timestamp, // TODO: make it frontend compliant
        'to' =>          $to,
        'attachments' => $attachments
      ];
      array_push($mails, $mail);
    }
    sqlFreeResult($result);

    $args = [
        'mails' => $mails
    ];
    $output .= $this->renderTemplate('admin/mails.html.twig', $args);
    return $output;
  }
}
$page = new PageAdminMails();
?>