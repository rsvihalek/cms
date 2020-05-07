<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../purchase.php');

class PageAccountingForm extends PageAccounting
{
  protected $form =  null;
  protected $title = '';

  public function __construct ()
  {
    parent::__construct();

    $this->links['ControlReport'] = '';
  }

  protected function title(): string
  {
    return $this->form->getTitle();
  }

  protected function generateAdminBody(): string
  {
    $output = parent::generateAdminBody();

    $form = $this->form;
    $output .= $form->generateHtml();
    return $output;
  }
}
?>