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

    $this->texts['ErrorEmptyCart'] = '';
    $this->texts['EmptyField'] = '';
    $this->texts['MustAgree'] = '';
    $this->texts['InvalidVatId'] = '';
    $this->texts['ConfirmationSent'] = '';
    $this->texts['EnterContacts'] = '';
    $this->texts['AgreeTerms'] = '';

    $this->links['ShopCart'] = '';
    $this->links['ShopContact'] = '';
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
    global $cart;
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

      sqlBeginTransaction();

      // check for already existing user
      $select = "SELECT Id FROM AccountUser WHERE Login='" . strtolower($user) . "'";
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if (empty($row))
      {
        if ($password == $password2)
        {
          $cartUuid = $cart->createCopy();
          confirmAccount($user, $password, 2, 'account-shop', $cartUuid);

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
      sqlCommitTransaction();

      return;
    }

    if ($action == 'contact')
    {
      // obtain invoicing information
      $email =          $environment->getParam('email');
      $phone =          $environment->getParam('phone');
      $firstname =      $environment->getParam('firstname');
      $lastname =       $environment->getParam('lastname');
      $company =        $environment->getParam('company');
      $street =         $environment->getParam('street');
      $city =           $environment->getParam('city');
      $zip =            $environment->getParam('zip');
      $state =          $environment->getParam('state');
      $country =        $environment->getParam('country');
      $registrationid = $environment->getParam('registrationid');
      $vatid =          $environment->getParam('vatid');
      $terms =          $environment->getParam('terms');

      // update account invoice information
      $update = "UPDATE Account SET " .
                "InvoiceEmail=" . sqlNullString($email) . ", " .
                "InvoicePhone=" . sqlNullString($phone) . ", " .
                "InvoiceFirstName=" . sqlNullString($firstname) . ", " .
                "InvoiceLastName=" . sqlNullString($lastname) . ", " .
                "InvoiceCompany=" . sqlNullString($company) . ", " .
                "InvoiceStreet=" . sqlNullString($street) . ", " .
                "InvoiceCity=" . sqlNullString($city) . ", " .
                "InvoiceZip=" . sqlNullString($zip) . ", " .
                "InvoiceState=" . sqlNullString($state) . ", " .
                "InvoiceCountry=" . sqlNullString($country) . ", " .
                "InvoiceRegistrationId=" . sqlNullString($registrationid) . ", " .
                "InvoiceVatId=" . sqlNullString($vatid) . " " .
                "WHERE Id=" . $account['id'];
      sqlExecute($update);

      // do nothing for empty cart
      if ($cart->isEmpty())
      {
        $this->errormsg = $this->texts['ErrorEmptyCart'];
        $this->show = 'contact';
        return;
      }

      // check for the agreement with terms and conditions
      if (empty($terms))
      {
        $this->errormsg = $this->texts['MustAgree'];
        $this->show = 'contact';
        return;
      }

      // check for the required fields
      if (empty($email) || empty($firstname) || empty($lastname) || empty($street) || empty($city) || 
          empty($zip)   || empty($country))
      {
        $this->errormsg = $this->texts['EmptyField'];
        $this->show = 'contact';
        return;
      }

      // validate VAT Id, if provided
      if (!empty($vatid) && !actmonIsVatIdValid($vatid))
      {
        $this->errormsg = $this->texts['InvalidVatId'];
        $this->show = 'contact';
        return;
      }

      // generate redirect
      throw new RedirectException($this->links['ShopOrder']);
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