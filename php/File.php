<?php
define('FILE_TYPE_PDF',  1);
define('FILE_TYPE_JPEG', 2);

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
    return $environment->getBinPath() . $this->sha1;
  }
}

class FileNamed extends File
{
  protected $fileNamedUuid = '';
  protected $name =          '';

  public function __construct(string $name, string $sha1, int $size, int $type)
  {
    global $environment;

    parent::__construct($sha1, $size, $type);
    $this->name = $name;

    // try to find named file
    $select = sprintf("SELECT HEX(Uuid) AS Uuid FROM FileNamed " .
                      "WHERE FileId=%d AND Name='%s'",
                      $this->fileId,
                      sqlEscapeString($this->name));
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    if (empty($row))
    {
      $this->fileNamedUuid = $environment->generateUuid();
      $insert = sprintf("INSERT INTO FileNamed(Uuid, Name, FileId) VALUES (" .
                        "0x%s, %s, %d)",
                        $this->fileNamedUuid,
                        sqlNullString($name),
                        $this->fileId);
      sqlExecute($insert);
    }
    else
    {
      $this->fileNamedUuid = $row['Uuid'];
    }
  }

  public function getFileNamedUuid(): string
  {
    return $this->fileNamedUuid;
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
?>