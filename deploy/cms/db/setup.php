<?php
include_once(__DIR__ . '/../environment/current.php');

class DatabaseSetup
{
  protected $dbConnection = null;
  protected $user =         '';
  protected $password =     '';
  protected $database =     '';

  public function __construct()
  {
  }

  public function recreate(): void
  {
    echo("<!doctype html>\n");
    echo("<html><body>\n");
    $this->connectToDatabase();

    $this->createDatabase('actmon');
    //$this->createDatabase('actmoncloud');

    $this->dbConnection->close();
    echo("</body></html>");
  }

  public function update(): void
  {
    echo("<!doctype html>\n");
    echo("<html><body>\n");
    $this->connectToDatabase();

    $this->updateDatabase('actmon');
    //$this->updateDatabase('actmoncloud');

    $this->dbConnection->close();
    echo("</body></html>");
  }

  private function connectToDatabase(): void
  {
    global $environment;
    global $dbcredentials;

    $dbcredentials = $environment->createDatabaseCredentials($dbcredentials['database'], $dbcredentials['password']);
    $host =           $dbcredentials['host'];
    $this->user =     $dbcredentials['user'];
    $this->password = $dbcredentials['password'];
    $this->database = $dbcredentials['database'];

    // create database connection
    $this->dbConnection = new mysqli($host, $this->user, $this->password, $this->database);
    if ($this->dbConnection->connect_error)
    {
      // TODO: print error
      //logError('Unable to create database connection (host=' . $host . ', user=' . $user . ', password=' . $password . ', database=' . $database . ')');
      return;
    }
  }

  private function createDatabase($database): void
  {
    echo("Creating $database database...<br />\n");

    $query = "SELECT table_name FROM information_schema.tables WHERE table_schema='$this->database'";
    $result = $this->dbConnection->query($query);

    while($row = $result->fetch_assoc())
    {
      $table = $row['table_name'];

      $command = "DROP TABLE $table";
      $this->dbConnection->query($command);
    }
    $result->free();

    $scriptPath = __DIR__ . '/' . $database . '/production.sql';
    $this->executeSqlScript($scriptPath);
  }

  private function updateDatabase($database): void
  {
    $scriptPath = __DIR__ . '/' . $database . '/to-development.sql';
    $this->executeSqlScript($scriptPath);
  }

  private function executeSqlScript($scriptPath): void
  {
    $cmdline = "mysql --user=$this->user --password=$this->password --database=$this->database -t " .
               "<$scriptPath";
    //echo($cmdline);
    exec($cmdline);
  }
}
?>