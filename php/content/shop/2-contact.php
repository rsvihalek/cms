<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../confirmation.php');

class PageShopContact extends PageShopBase
{
  private $show = '';
  private $invoiceguid = '';
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

    $this->texts['ConfirmationSent'] = '';
    $this->texts['EnterContacts'] = '';
    $this->texts['AgreeTerms'] = '';

    $this->links['ShopCart'] = '';
    $this->links['ShopOrder'] = '';
    $this->links['TermsConditions'] = '';
  }

  protected function title(): string
  {
    return $this->texts['Shop'];
  }

  public function handleAction($action)
  {
    global $account;
    global $session;
    global $environment;

    // handle login action
    if ($action == 'login')
    {
      $user =     $environment->getParam('user');
      $password = $environment->getParam('password');

      if (sessionLogin($user, $password))
      {
        $this->show = 'contact';
      }
      else
      {
        $this->show = 'account';
      }
      return;
    }

    // handle register action
    if ($action == 'register')
    {
      $user =      $environment->getParam('user');
      $password =  $environment->getParam('password');
      $password2 = $environment->getParam('password2');

      $this->show = 'account';

      // check for already existing user
      $select = "SELECT Id FROM AccountUser WHERE Login='" . strtolower($user) . "'";
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if (empty($row))
      {
        if ($password == $password2)
        {
          confirmAccount($user, $password, 2, 'account-shop');

          $this->show = 'accountsent';
        }
        else
        {
          // TODO: show error to the user
        }
      }
      else
      {
//        echo('User already registered<br />');
      }

      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }

  protected function generateBody(): string
  {
    if (empty($this->show))
    {
      $this->show = sessionIsAnonymous() ? 'account' : 'contact';
    }

    switch ($this->show) {

    case 'account':
      $output = $this->account();
      break;

    case 'contact':
      $output = $this->contact();
      break;

    case 'accountsent':
      $output = $this->texts['ConfirmationSent'];
      break;
    }

    return $output;
  }

  private function account(): string
  {
    $args = [];
    return $this->renderTemplate('shop/2-account.html.twig', $args);
  }

  private function contact(): string
  {
    global $account;

    $select = "SELECT InvoiceEmail, InvoicePhone, InvoiceFirstName, InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, " .
              "InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId, InvoiceVatId " .
              "FROM Account WHERE Id=" . $account['id'];
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $args = [
      'errormsg' => $this->errormsg, // TODO: mark the text as the error
      'contact' => $this->invoiceContact($row, ' *')
    ];
    return $this->renderTemplate('shop/2-contact.html.twig', $args);
  }
}
$page = new PageShopContact();
?>