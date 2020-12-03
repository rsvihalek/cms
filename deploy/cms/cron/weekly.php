<?php
include_once(__DIR__ . '/cron.php');

class ScriptCronWeekly extends ScriptCron
{
  public function invoke(): void
  {
    parent::invoke();
  
    logInformation('Starting weekly cron actions...');
  
    actmonCleanupCacheTwig();
    actmonCleanupCacheSites();
    
    logInformation('Weekly cron actions successfully finished...');
  }
}
?>