<?php

// account.activitymon.com/support.php
$scriptid = 18;

include_once '../../frontend.php';

class frontendSupport extends frontendPage
{
  public function generateHead()
  {
    parent::generateHead();
?>
<script type="text/javascript" src="https://static.activitymon.com/account/v1/collapse.js"></script>
<?php
  }

  public function handleAction($action)
  {
    global $environment;

    if ($action == "send")
    {
      $subject = $environment->getParam('subject');
      $message = $environment->getParam('message');

      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }

  public function title()
  {
    return frontendText('Support');
  }

  public function generateBody()
  {
    frontendEchoText('BeforeContact');

    if (true)
//    if (sessionIsAnonymous())
    {
      frontendEchoText('FAQ');
    }
    else
    {
?>
<table><tr>
<td width="50%" valign="top"><form action="/support.php" method="post">
  <input id="action" name="action" type="hidden" value="send" />

  <label for="subject"><?php echo frontendEchoText('Subject'); ?></label>
  <input id="subject" name="subject" type="text" /><br />

  <label for="message"><?php echo frontendEchoText('Message'); ?></label>
  <textarea id="message" name="message" cols="50" rows="15"></textarea>

  <input type="submit" value="<?php echo frontendEchoText('Send'); ?>" />
</form></td>
<td width="50%" valign="top"><?php echo frontendEchoText('FAQ'); ?></td>
</tr></table>
<?php
    }
  }
}

$page = new frontendSupport();

include_once '../../frontend-session.php';
?>
