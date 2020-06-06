<?php
include_once(__DIR__ . '/../raw.php');
include_once(__DIR__ . '/cron.php');

class ScriptCronHourly extends ScriptCron
{
  protected $twoHoursAgo = null;
  protected $twoHoursAgoString = '';

  public function __construct()
  {
    global $environment;

    // call parent implementation
    parent::__construct();

    // obtain two hours ago
    $this->twoHoursAgo = clone $this->now;
    $this->twoHoursAgo->sub(new DateInterval("PT2H"));
    $this->twoHoursAgoString = $this->dateTimeString($this->twoHoursAgo);
  }

  public function invoke(): void
  {
    global $dbcredentials;

    parent::invoke();
  
    logInformation('Starting hourly cron actions...');
  
    $this->cleanupSessions();

    $hour = intval($this->now->format('H'));
    if ($hour == 23)
    {
      rawBackupDb($dbcredentials['user'], $dbcredentials['password'], $dbcredentials['database']);
    }
    
    logInformation('Hourly cron actions successfully finished...');
  }

  private function cleanupSessions(): void
  {
    // delete session records
    $delete = sprintf("DELETE FROM AccountUserSession WHERE LastAccess < '%s'",
                      $this->twoHoursAgoString);
    sqlExecute($delete);
  }
}
?>