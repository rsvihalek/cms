<?php
include_once(__DIR__ . '/cron.php');

class ScriptCronWeekly extends ScriptCron
{
  public function invoke(): void
  {
    parent::invoke();
  
    logInformation('Starting weekly cron actions...');
  
    $this->cleanupTwigCache();
    
    logInformation('Weekly cron actions successfully finished...');
  }

  private function cleanupTwigCache(): void
  {
    global $environment;

    $path = $environment->getPathTwigCache();
    $items = scandir($path);
    foreach ($items as $item)
    {
      if (($item == '.') || ($item == '..'))
      {
        continue;
      }

      $itemPath = $path . $item;
      if (is_dir($itemPath))
      {
        logDebug("Removing $itemPath directory");
        actmonRemoveDirectory($itemPath);
      }
    }
  }
}
?>