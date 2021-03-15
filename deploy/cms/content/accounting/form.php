<?php
/*
 *  Form page base class
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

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

    $this->links['Accounting'] = '';
    $this->links['AccountingForm'] = '';
    $this->links['AccountingFormPdf'] = '';
    $this->links['AccountingFormFile'] = '';
  }

  protected function title(): string
  {
    return $this->title;
  }

  protected function handleAdminAction(string $action): bool
  {
    global $environment;

    $form = $this->ensureForm();

    if ($action == 'newvalues')
    {
      $this->actionNewValues();
      return true;
    }
    
    if ($action == 'recalc')
    {
      $this->actionRecalculate();
      return true;
    }
    
    if ($action == 'addfile')
    {
      // process uploaded files
      $fileCount = 0;
      $files = $environment->getFiles();
      foreach($files as $item => $file)
      {
        if ($file['error'] == UPLOAD_ERR_OK)
        {
          $name =        $file['name'];
          $tmpFilePath = $file['tmp_name'];

          $form->addFileUploaded($name, $tmpFilePath);
        }
      }

      return true;
    }

    if ($action == 'remfile')
    {
      $fileUuid = $environment->getParam('uuid');
      $form->removeFile($fileUuid);

      return true;
    }

    if ($action == 'save')
    {
      $name = $environment->getParam('name');
      $form->save($name);

      return true;
    }

    if ($action == 'delete')
    {
      $form->delete();

      throw new RedirectException($this->links['Accounting']);
    }

    return parent::handleAdminAction($action);
  }
  
  protected function actionNewValues(): void
  {
    global $environment;

    $form = $this->ensureForm();

    foreach($form->getRowsDefinition() as $rowDefinition)
    {
      if (array_key_exists('user', $rowDefinition))
      {
        $name =   $rowDefinition['name'];
        $amount = $environment->getParam($name);

        if (isset($amount))
        {
          $amount = floatval($amount);
          $form->storeResultUserFloat($name, $amount);
        }
      }
    }

    $form->invalidate();
  }

  protected function actionRecalculate(): void
  {
    $form = $this->ensureForm();
    $form->invalidate();
  }

  private function ensureForm()
  {
    if (empty($this->form))
    {
      $this->form = $this->createForm();
      $this->title = $this->form->getTitle();
    }
    return $this->form;
  }

  protected function generateAdminBody(): string
  {
    $this->ensureForm();

    $output = parent::generateAdminBody();

    // obtain form files
    $form = $this->form;
    $formFiles = $form->getFiles();
    $files = [];
    foreach($formFiles as $uuid => $file)
    {
      if (!$file['generated'])
      {
        $size = $file['size'];

        $file['uuid'] = $uuid;
        $file['size'] = frontendSize($size);
        array_push($files, $file);
      }
    }

    $formContent = $form->generateHtml();

    // obtain user specified rows
    $user = [];
    foreach($form->getRowsDefinition() as $rowDefinition)
    {
      if (array_key_exists('user', $rowDefinition))
      {
        $name =  $rowDefinition['name'];
        $label = $rowDefinition['label'];

        $row = [
          'name' =>   $name,
          'label' =>   $label,
          'amount' => $form->getResultFloat($name)
        ];
        array_push($user, $row);
      }
    }

    $saved = $form->isSaved();
    $args = [
      'content' =>   $formContent,
      'uuid' =>      $form->getUuid(),
      'is_saved' =>  $saved,
      'saved' =>     $saved ? $form->getSavedTimestamp() : null,
      'name' =>      $saved ? $form->getSavedName() : null,
      'files' =>     $files,
      'user_rows' => $user
    ];
    $output .= $this->renderTemplate('accounting/form.html.twig', $args);

    return $output;
  }
}
?>