<?php
include_once(__DIR__ . '/environment/current.php');

function rawDumpDb($user, $password, $database, $dumpFile): void
{
  $cmdline = "mysqldump --user=$user --password=$password --hex-blob $database " .
             ">$dumpFile";
  exec($cmdline);
}

function rawBackupDb($user, $password, $database)
{
  global $environment;

  $scriptPath = $environment->getPathTemp() . '/dump.sql';
  rawDumpDb($user, $password, $database, $scriptPath);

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
  unlink($scriptPath);

  return $zipPath;
}
?>