<?php
/*
 *  Database post-update script
 *
 *  (c) Copyright 2020 - 2023, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../File.php');
include_once(__DIR__ . '/../script.php');

class ScriptPostUpdate extends Script
{
  public function invoke(): void
  {
    global $dbcredentials;

    logInformation("Post update processing started...");

    //actmonCleanupCacheTwig();
    //actmonCleanupCacheSites();
    
    //$this->updateOSLabels();

    $this->addExtensionToBlobs();

    // finalize database changes
    $user =     $dbcredentials['user'];
    $password = $dbcredentials['password'];
    $database = $dbcredentials['database'];

    $scriptPath = __DIR__ . '/actmon/post-update.sql';
    $cmdline = "mysql --user=$user --password=$password --database=$database -t " .
               "<$scriptPath";
    exec($cmdline);

    logInformation("Post update processing finished...");
  }

  private function addExtensionToBlobs(): void
  {
    global $environment;

    $path = $environment->getPathBlobs();
    $blobs = scandir($path);
    foreach ($blobs as $blob)
    {
      if (strpos($blob, '.') === false)
      {
        $curpath = "$path$blob";
        $newpath = "$curpath.bin";
        rename($curpath, $newpath);
      }
    }
  }

/*  private function updateOSLabels(): void
  {
    logInformation("Updating operating system labels...");
    $query = sprintf("SELECT osv.Id, os.Name AS OS, osa.Name As Architecture, osr.Name AS Role, Major, Minor, Build " .
                     "FROM OSVersion osv LEFT OUTER JOIN OS os ON osv.OSId=os.Id " .
                     "LEFT OUTER JOIN OSArchitecture osa ON osv.ArchitectureId=osa.Id " .
                     "LEFT OUTER JOIN OSRole osr ON osv.RoleId=osr.Id");
    $result = sqlSelect($query);

    while ($row = sqlFetchRow($result))
    {
      $id =           $row['Id'];
      $os =           $row['OS'];
      $architecture = $row['Architecture'];
      $role =         $row['Role'];
      $major =        $row['Major'];
      $minor =        $row['Minor'];
      $build =        $row['Build'];

      $label = actmonOSLabel($os, $architecture, $role, $major, $minor, $build);

      $update = "UPDATE OSVersion SET Label='$label' WHERE Id=$id";
      sqlExecute($update);
    }
    sqlFreeResult($result);
  }*/
}
function scriptCreate()
{
  return new ScriptPostUpdate();
}

scriptProcess();
?>