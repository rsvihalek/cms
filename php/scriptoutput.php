<?php
include_once(__DIR__ . '/environment/current.php');
include_once(__DIR__ . '/vendor/autoload.php');
include_once(__DIR__ . '/actmon.php');

class ScriptOutput
{
  private $status = 200;
  private $output = '';
  
  public function handleAction($action)
  {
    logWarning("Unhandled action: " . $action);
  }

  public function invoke()
  {
  }

  public function getOutput()
  {
    return $this->output;
  }

  protected function appendToOutput($output)
  {
    $this->output .= $output;
  }

  public function getStatus()
  {
    return $this->status;
  }

  public function setStatus($status)
  {
    $this->status = $status;
  }
}
?>
