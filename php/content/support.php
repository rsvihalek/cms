<?php
include_once(__DIR__ . '/../page.php');

class PageSupport extends Page
{
  public function __construct()
  {
    parent::__construct();

    $this->texts['BeforeContact'] = 0;
    $this->texts['FAQ'] = 0;
  }

  protected function generateHead(): string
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

  protected function title(): string
  {
    return $this->texts['Support'];
  }

  protected function generateBody(): string
  {
    $output = $this->texts['BeforeContact'];

    if (true)
//    if (sessionIsAnonymous())
    {
      $output .= $this->texts['FAQ'];
    }
    return $output;
  }
}
$page = new PageSupport();
?>