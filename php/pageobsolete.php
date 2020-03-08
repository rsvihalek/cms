<?php
include_once(__DIR__ . '/page.php');

class PageObsolete extends Page
{
  public function __construct(int $scriptid)
  {
    // call parent implementation
    parent::__construct();

    $this->scriptid = $scriptid;
  }
}

class PageObsoleteContact extends PageObsolete
{
  public function __construct(int $scriptid)
  {
    parent::__construct($scriptid);

    $this->texts['InvoiceEmail'] = '';
    $this->texts['InvoicePhone'] = '';
    $this->texts['InvoiceFirstName'] = '';
    $this->texts['InvoiceLastName'] = '';
    $this->texts['InvoiceCompany'] = '';
    $this->texts['InvoiceStreet'] = '';
    $this->texts['InvoiceCity'] = '';
    $this->texts['InvoiceZip'] = '';
    $this->texts['InvoiceState'] = '';
    $this->texts['InvoiceCountry'] = '';
    $this->texts['InvoiceRegistrationId'] = '';
    $this->texts['InvoiceVatId'] = '';
  }

  protected function invoiceContact($row, $required='')
  {
    $args = [
      'contact' => $row,
      'required' => $required
    ];
    return $this->renderTemplate('contact.html.twig', $args);
  }
}
?>
