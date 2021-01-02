<?php
/*
 *  Raw independent functions
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/environment/current.php');

function rawDumpDb($user, $password, $database, $dumpFile): void
{
  $cmdline = "mysqldump --user=$user --password=\"$password\" --hex-blob $database " .
             ">$dumpFile";
  //echo("$cmdline<br />\n");
  exec($cmdline);
}

function rawBackupDatabases(): string
{
  global $environment;
  global $request;

  $currentDateTime = $environment->getCurrentDateTime();
  $dateString = $currentDateTime->format('Y-m-d');

  $zipPath = sprintf("%s%s.zip",
                     $environment->getPathBackup(),
                     $dateString);
  $retry = 1;
  while (file_exists($zipPath))
  {
    $zipPath = sprintf("%s%s-%d.zip",
                       $environment->getPathBackup(),
                       $dateString,
                       $retry++);
  }

  $zip = new ZipArchive();
  if (!$zip->open($zipPath, ZipArchive::CREATE))
  {
    return false;
  }

  // dump all requested databases into the ZIP archive
  $filesToDelete = [];
  $databases = $environment->getDatabasesToBackup();
  foreach($databases as $name => $credentials)
  {
    $dumpName = "$name.sql";
    $scriptPath = $environment->getPathTemp() . $dumpName;
    rawDumpDb($credentials['user'], $credentials['password'], $credentials['database'], $scriptPath);

    $zip->addFile($scriptPath, $dumpName);
    array_push($filesToDelete, $scriptPath);
  }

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

  // add responses to the ZIP archive
  if (!empty($request))
  {
    $items = scandir($environment->getPathOutput());
    foreach ($items as $item)
    {
      if (($item == '.') || ($item == '..') || ($item == '.gitignore'))
      {
        continue;
      }

      $requestid = intval(pathinfo($item, PATHINFO_FILENAME));
      if ($requestid >= $request['id'])
      {
        continue;
      }

      $itemPath = $environment->getPathOutput() . $item;
      $zip->addFile($itemPath, 'responses/' . $item);
  
      array_push($filesToDelete, $itemPath);
    }
  }

  $zip->close();

  // cleanup
  foreach($filesToDelete as $filePath)
  {
    unlink($filePath);
  }

  return $zipPath;
}
?>