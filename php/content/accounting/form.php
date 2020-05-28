<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../purchase.php');

class PageAccountingForm extends PageAccounting
{
  protected $title = '';
  protected $form = null;

  public function __construct ()
  {
    parent::__construct();

    $this->texts['DownloadPdf'] = '';

    $this->links['AccountingFormPdf'] = '';
  }

  protected function title(): string
  {
    return $this->title;
  }

  protected function generateHead(): string
  {
    $form = $this->createForm();
    $this->form = $form;
    $this->title = $form->getTitle();

    return parent::generateHead();
  }

  protected function generateAdminBody(): string
  {
    $output = parent::generateAdminBody();

    $form = $this->form;
    $output .= $form->generateHtml();

    $url = $this->links['AccountingFormPdf'] . '/' . strtolower($form->getUuid());
    $label = $this->texts['DownloadPdf'];
    $output .= "\n<a href='$url'>$label</a>";

    return $output;
  }
}
?>