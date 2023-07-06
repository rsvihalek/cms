<?php
/*
 *  Generic binary file encapsulation
 *
 *  (c) Copyright 2020 - 2023, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

define('FILE_TYPE_FROMEXTENSION',  0);

define('FILE_TYPE_PDF',  1);
define('FILE_TYPE_JPEG', 2);
define('FILE_TYPE_XML',  3);
define('FILE_TYPE_TXT',  4);
define('FILE_TYPE_MSG',  5);

class File
{
  protected $fileId = 0;
  protected $sha1 =   '';
  protected $size =   0;
  protected $type =   0;

  public function __construct(string $sha1, int $size, int $type)
  {
    $this->sha1 = strtolower($sha1);
    $this->size = strtolower($size);
    $this->type = strtolower($type);

    // try to find file with the same hash
    $select = sprintf("SELECT Id FROM File " .
                      "WHERE HashSha1=0x%s",
                      $this->sha1);
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      $insert = sprintf("INSERT INTO File(HashSha1, Size, Type) " .
                        "VALUES (0x%s, %d, %d)",
                        $this->sha1,
                        $this->size,
                        $this->type);
      sqlExecute($insert);

      $this->fileId = sqlInsertId();
    }
    else
    {
      $this->fileId = $row['Id'];
    }
  }

  public function getFileId(): int
  {
    return $this->fileId;
  }

  public function getFileName(): string
  {
    global $environment;
    return $environment->getBlobFileName($this->sha1);
  }
}

class FileNamed extends File
{
  protected $fileNamedId = 0;
  protected $name =        '';

  public function __construct(string $name, string $sha1, int $size, int $type)
  {
    global $environment;

    // find file type from the file name extension when requested
    if ($type == FILE_TYPE_FROMEXTENSION)
    {
      $extension = strtolower(pathinfo($name, PATHINFO_EXTENSION));
      $select = sprintf("SELECT Id FROM FileType " .
                        "WHERE Extension='%s'",
                        sqlEscapeString($extension));
      $type = sqlSelectId($select);
    }

    parent::__construct($sha1, $size, $type);
    $this->name = $name;

    // try to find named file
    $select = sprintf("SELECT Id FROM FileNamed " .
                      "WHERE FileId=%d AND Name='%s'",
                      $this->fileId,
                      sqlEscapeString($this->name));
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      //$this->fileNamedUuid = $environment->generateUuid();
      $insert = sprintf("INSERT INTO FileNamed(Name, FileId) VALUES (" .
                        "%s, %d)",
                        //$this->fileNamedUuid,
                        sqlNullString($name),
                        $this->fileId);
      sqlExecute($insert);
      $this->fileNamedId = sqlInsertId();
    }
    else
    {
      $this->fileNamedId = $row['Id'];
    }
  }

  public function getFileNamedId(): int
  {
    return $this->fileNamedId;
  }
}

class FileUploaded extends FileNamed
{
  public function __construct(string $fileName, string $tmpFilePath, int $type)
  {
    global $environment;

    $sha1 = sha1_file($tmpFilePath);
    $size = filesize($tmpFilePath);

    $info = pathinfo($fileName);
    $name = $info['basename'];

    // obtain file id and uuid
    parent::__construct($name, $sha1, $size, $type);

    // store uploaded file
    $fileName = $this->getFileName();
    if (!file_exists($fileName))
    {
      $environment->moveUploadedFile($tmpFilePath, $fileName);
    }
  }
}

class FileContent extends FileNamed
{
  public function __construct(string $name, string $content, int $type)
  {
    $sha1 = sha1($content);
    $size = strlen($content);

    // obtain file id and uuid
    parent::__construct($name, $sha1, $size, $type);

    // store uploaded file
    $fileName = $this->getFileName();
    if (!file_exists($fileName))
    {
      $file = fopen($fileName, "wb");
      fwrite($file, $content);
      fclose($file);
    }
  }
}
?>