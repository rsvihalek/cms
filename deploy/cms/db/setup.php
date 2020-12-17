<?php
/*
 *  Database setup script
 *
 *  (c) Copyright 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../raw.php');

class DatabaseSetup
{
  public function __construct()
  {
  }

  public function backup(): void
  {
    echo("<!doctype html>\n");
    echo("<html><body>\n");

    echo("Generating SQL backup file...<br />\n");
    if (!rawBackupDatabases())
    {
      echo("&nbsp;&nbsp;Failed<br />\n");
    }

    echo("</body></html>");
  }

  public function recreate(): void
  {
    $this->processDatabases(function ($setup, $name, $credentials, $conn)
    {
      $database = $credentials['database'];

      echo("Creating $name database...<br />\n");

      // drop database tables
      $query = "SELECT table_name FROM information_schema.tables WHERE table_schema='$database'";
      $result = $conn->query($query);
  
      while($row = $result->fetch_assoc())
      {
        $table = $row['table_name'];
  
        $command = "DROP TABLE $table";
        $conn->query($command);
      }
      $result->free();
  
      // drop database functions
      $query = "SELECT routine_name AS name, routine_type AS type FROM information_schema.routines " .
               "WHERE routine_schema='$database' AND (routine_type='FUNCTION' OR routine_type='PROCEDURE');";
      //echo("$query<br />\n");
      $result = $conn->query($query);
  
      while($row = $result->fetch_assoc())
      {
        $function = $row['name'];
        $type =     $row['type'];
  
        $command = "DROP $type $function";
        //echo("$command<br />\n");
        $conn->query($command);
      }
      $result->free();
  
      $scriptPath = __DIR__ . '/' . $name . '/production.sql';
      $setup->executeSqlScript($credentials, $scriptPath);
    });
  }

  public function update(): void
  {
    $this->processDatabases(function ($setup, $name, $credentials, $conn)
    {
      echo("Updating $name database...<br />\n");

      $scriptPath = __DIR__ . '/' . $name . '/to-development.sql';
      $setup->executeSqlScript($credentials, $scriptPath);
    });
  }

  private function processDatabases($dbProcessing): void
  {
    global $environment;

    echo("<!doctype html>\n");
    echo("<html><body>\n");

    $databases = $environment->getDatabasesToSetup();
    foreach($databases as $name => $credentials)
    {
      // create database connection
      $conn = new mysqli(
        $credentials['host'],
        $credentials['user'],
        $credentials['password'],
        $credentials['database']
      );
      if ($conn->connect_error)
      {
        // TODO: print error
        //logError('Unable to create database connection (host=' . $host . ', user=' . $user . ', password=' . $password . ', database=' . $database . ')');
        return;
      }

      $dbProcessing($this, $name, $credentials, $conn);

      $conn->close();
    }

    echo("</body></html>");
  }

  private function executeSqlScript($credentials, $scriptPath): void
  {
    $user =     $credentials['user'];
    $password = $credentials['password'];
    $database = $credentials['database'];

    $cmdline = "mysql --user=$user --password=$password --database=$database -t " .
               "<$scriptPath";
    //echo($cmdline);
    exec($cmdline);
  }
}
?>