<?php
include_once '../../pageobsolete.php';

class frontendSupport extends PageObsolete
{
  public function __construct()
  {
    parent::__construct(18);
  }

  protected function generateHead()
  {
    $output = parent::generateHead();
    $output .= "\n<script type='text/javascript' src='https://static.activitymon.com/account/v1/collapse.js'></script>";

    return $output;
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
    return $this->texts['Support'];
  }

  public function generateBody()
  {
    $output = $this->texts['BeforeContact'];

    if (true)
//    if (sessionIsAnonymous())
    {
      $output .= $this->texts['FAQ'];
    }
/*    else
    {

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
    }
*/
    return $output;
  }
}
function pageCreate()
{
  return new frontendSupport();
}

pageProcess();
?>
