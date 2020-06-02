<?php
include_once(__DIR__ . '/../script.php');

class ScriptPostUpdate extends Script
{
  public function invoke(): void
  {
    logInformation("Post update processing started...");

    logInformation("Post update processing finished...");
  }
}
function scriptCreate()
{
  return new ScriptPostUpdate();
}

scriptProcess();
?>