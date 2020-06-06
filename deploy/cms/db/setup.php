<?php
include_once(__DIR__ . '/../raw.php');

class DatabaseSetup
{
  protected $dbConnection = null;
  protected $user =         '';
  protected $password =     '';
  protected $database =     '';

  public function __construct()
  {
  }

  public function backup(): void
  {
    echo("<!doctype html>\n");
    echo("<html><body>\n");
    $this->connectToDatabase();

    echo("Generating SQL backup file...<br />\n");
    if (!rawBackupDb($this->user, $this->password, $this->database))
    {
      echo("Failed<br />\n");
    }
/*    $scriptPath = $environment->getPathTemp() . '/dump.sql';
    $this->backupDatabase($scriptPath);

    $zipPath = $this->getZipPath();
    $zip = new ZipArchive();
    if ($zip->open($zipPath, ZipArchive::CREATE))
    {
      $zip->addFile($scriptPath, '/dump.sql');

      // add blobs into the ZIP archive
      $items = scandir($environment->getPathBlobs());
      foreach ($items as $item)
      {
        if (strlen($item) != 40)
        {
          continue;
        }
    
        $itemPath = $environment->getPathBlobs() . $item;
        $zip->addFile($itemPath, 'blobs/' . $item);
      }
    
      $zip->close();
    }
    else
    {
      echo("Unable to create ZIP: $zipPath<br />\n");
    }

    unlink($scriptPath);*/

    $this->dbConnection->close();
    echo("</body></html>");
  }

  public function recreate(): void
  {
    echo("<!doctype html>\n");
    echo("<html><body>\n");
    $this->connectToDatabase();

    //$scriptPath = __DIR__ . '/../../temp/' . $this->database . '-recreate.sql';
    //$this->backupDatabase($scriptPath);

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

    //$scriptPath = __DIR__ . '/../../temp/' . $this->database . '-update.sql';
    //$this->backupDatabase($scriptPath);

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

/*  private function backupDatabase($dumpFile): void
  {
    $cmdline = "mysqldump --user=$this->user --password=$this->password --hex-blob $this->database " .
               ">$dumpFile";
    exec($cmdline);
  }

  private function getZipPath(): string
  {
    global $environment;

    $currentDateTime = $environment->getCurrentDateTime();
    $dateString = $currentDateTime->format('Y-m-d');

    $path = sprintf("%s%s.zip",
                    $environment->getPathBackup(),
                    $dateString);
    $retry = 1;
    while (file_exists($path))
    {
      $path = sprintf("%s%s-%d.zip",
                      $environment->getPathBackup(),
                      $dateString,
                      $retry++);
    }

    return $path;
  }*/
}
?>