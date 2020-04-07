<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../File.php');

class PageAdminReceivedInsert extends PageAdmin
{
  private $invoice = [
    'id' =>        '',
    'varsym' =>    '',
    'issuer' =>    '',
    'receiver' =>  '',
    'issuedate' => '',
    'vatdate' =>   '',
    'duedate' =>   ''
  ];

  public function __construct ()
  {
    parent::__construct();

    $this->texts['AdminReceived'] = '';

    $this->links['AdminReceived'] = '';
    $this->links['AdminReceivedNew'] = '';
  }

  protected function handleAdminAction(string $action): bool
  {
    global $environment;

    if ($action == 'insert')
    {
      $id =        $environment->getParam('id');
      $varsym =    $environment->getParam('varsym');
      $issuer =    $environment->getParam('issuer');
      $receiver =  $environment->getParam('receiver');
      $issuedate = $environment->getParam('issuedate');
      $vatdate =   $environment->getParam('vatdate');
      $duedate =   $environment->getParam('duedate');

      $this->invoice = [
        'id' =>        $id,
        'varsym' =>    $varsym,
        'issuer' =>    $issuer,
        'receiver' =>  $receiver,
        'issuedate' => $issuedate,
        'vatdate' =>   $vatdate,
        'duedate' =>   $duedate
      ];

      if (empty($id))
      {
        logError('Empty id');
        // TODO: handle invalid id
        return true;
      }

      if (empty($vatdate))
      {
        logError('Empty VAT date');
        // TODO: handle invalid id
        return true;
      }

      // obtain invoice items
      $items = [];
      for ($i = 1; $i <= 6; ++$i)
      {
        $item = [
          'label' =>    $environment->getParam('label' . $i),
          'quantity' => $environment->getParam('quantity' . $i),
          'price' =>    $environment->getParam('price' . $i),
          'vat' =>      $environment->getParam('vat' . $i),
          'pricevat' => $environment->getParam('pricevat' . $i)
        ];

        if (!empty($item['label']))
        {
          if (empty($item['vat']))
          {
            $item['vat'] = 0.21;
          }
  
          if (empty($item['price']))
          {
            $item['price'] = $item['pricevat'] / (1 + $item['vat']);
          }
  
/*        if (empty($pricevat))
          {
            $pricevat = $price * (1 + $vat);
          }*/
  
          array_push($items, $item);
        }
      }

      sqlBeginTransaction();

      // create invoice record
      $invoiceUuid = $environment->generateUuid();
      $insert = sprintf("INSERT INTO Invoice2 (Uuid, Type, Id, VariableSymbol, IssuerUuid, ReceiverUuid, IssueDate, " .
                        "VatDate, DueDate) " .
                        "VALUES (0x%s, 2, %s, %s, %s, %s, %s, %s, %s)",
                        $invoiceUuid,
                        $id,
                        sqlNullString($varsym),
                        sqlNullUuid($issuer),
                        sqlNullUuid($receiver),
                        sqlNullString($issuedate),
                        sqlNullString($vatdate),
                        sqlNullString($duedate));
      sqlExecute($insert);

      foreach ($items as $item)
      {
        //$itemUuid = $environment->generateUuid();
        $insert = sprintf("INSERT INTO Invoice2Item (InvoiceUuid, Label, Quantity, Price, Vat) " .
                          "VALUES (%s, %s, %f, %f, %f)",
                          //sqlNullUuid($itemUuid),
                          sqlNullUuid($invoiceUuid),
                          sqlNullString($item['label']),
                          $item['quantity'],
                          $item['price'],
                          $item['vat']);
        sqlExecute($insert);
      }

      // process uploaded files
      $fileCount = 0;
      $files = $environment->getFiles();
      foreach($files as $item => $file)
      {
        if ($file['error'] == UPLOAD_ERR_OK)
        {
          $name =        $file['name'];
          $tmpFilePath = $file['tmp_name'];

          // obtain type of uploaded file
          // TODO: implement this
          $type = FILE_TYPE_PDF;

          $file = new FileUploaded($name, $tmpFilePath, $type);

          $insert = sprintf("INSERT INTO Invoice2File(FileNamedUuid, InvoiceUuid, `Order`) " .
                            "VALUES(0x%s, 0x%s, %d)",
                            $file->getFileNamedUuid(),
                            $invoiceUuid,
                            ++$fileCount);
          sqlExecute($insert);
        }
      }

      sqlCommitTransaction();

      // generate redirect
      throw new RedirectException($this->links['AdminReceived']);
    }

    return parent::handleAdminAction($action);
  }
  
  protected function title(): string
  {
    return $this->texts['AdminReceived'];
  }

  protected function generateAdminBody(): string
  {
    // call parent implementation
    $output = parent::generateAdminBody();

    $filetypes = [];
    $select = "SELECT Id, Name FROM FileType ORDER BY Name ASC";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    while (!empty($row))
    {
      $id =   $row['Id'];
      $name = $row['Name'];

      $filetype = [
        'id' =>   $id,
        'name' => $name
      ];
      array_push($filetypes, $filetype);

      $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);

    $args = [
      'issuers' =>   $this->subjectsList(2),
      'receivers' => $this->subjectsList(0),
      'invoice' =>   $this->invoice,
      'filetypes' => $filetypes
    ];
    $output .= "\n" . $this->renderTemplate('admin/received-new.html.twig', $args);
    return $output;
  }
}
$page =  new PageAdminReceivedInsert();
?>