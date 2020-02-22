<?php
include_once '../../pageobsolete.php';
include_once '../../actkey.php';

class PageGenerator extends PageObsolete
{
  private $filename = '';

  public function __construct()
  {
    parent::__construct(21);
  }

  public function handleAction($action)
  {
    global $environment;

    $guid = $environment->getParam('guid');

    if ($action == 'actkey')
    {
      $actkey = new actkey($guid);
    
      $this->appendToOutput($actkey->generatePdf());
      $this->filename = 'activation-key.pdf';

      return;
    }
    
    if ($action == 'invoice')
    {
      $select = "SELECT Id, Type, Pdf FROM Invoice WHERE Guid=UNHEX('" . $guid . "')";
      $result = sqlSelect($select);
    
      $row = sqlFetchRow($result);
      if (!empty($row))
      {
        $id =      $row['Id'];
        $type =    $row['Type'];
        $content = $row['Pdf'];

        $this->appendToOutput($content);
      }
      sqlFreeResult($result);
    
      // prepare name of the downloaded file
      if ($type == 2)
      {
        $this->filename = "faktura"; // TODO: make this string localizable
      }
      else
      {
        $this->filename = "proforma"; // TODO: make this string localizable
      }
      $this->filename .= "-";
      $this->filename .= $id;
      $this->filename .= ".pdf";

      return;
    }

    parent::handleAction($action);
  }

  public function invoke()
  {
    // set HTTP headers
    $this->setHttpHeader('Content-type: application/pdf');
    $this->setHttpHeader("content-disposition: attachment; filename=\"" . $this->filename . "\"");
  }
}
function pageCreate()
{
  return new PageGenerator();
}

pageProcess();
?>