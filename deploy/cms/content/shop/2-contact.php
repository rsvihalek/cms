<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../confirmation.php');

class PageShopContact extends PageShopBase
{
  private $show = '';
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

    $this->texts['DiffPasswords'] = '';
    $this->texts['EmailRegistered'] = '';
    $this->texts['EmailInvalid'] = '';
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

      // check for valid e-mail address
      if (!actmonIsEmail($user))
      {
        $this->errormsg = $this->texts['EmailInvalid'];
        return;
      }

      // check for different passwords
      if ($password != $password2)
      {
        $this->errormsg = $this->texts['DiffPasswords'];
        return;
      }

      sqlBeginTransaction();

      // check for already existing user
      $select = sprintf("SELECT Id FROM AccountUser WHERE Login='%s'",
                        sqlEscapeString(strtolower($user)));
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      if (empty($row))
      {
        $cartUuid = $cart->createCopy();
        confirmAccount($user, $password, 2, 'MailAccountShop', $cartUuid);

        $this->show = 'accountsent';
      }
      else
      {
        $this->errormsg = $this->texts['EmailRegistered'];
      }
      sqlCommitTransaction();

      return;
    }

    if ($action == 'contact')
    {
      // obtain invoicing information
      $newAccountBilling = $this->getBillingFromParams();
      $terms =             $environment->getParam('terms');

      // do nothing for empty cart
      if ($cart->isEmpty())
      {
        $this->accountBilling = $newAccountBilling;
        $this->errormsg = $this->texts['ErrorEmptyCart'];
        $this->show = 'contact';
        return;
      }

      // check for the agreement with terms and conditions
      if (empty($terms))
      {
        $this->accountBilling = $newAccountBilling;
        $this->errormsg = $this->texts['MustAgree'];
        $this->show = 'contact';
        return;
      }

      // check for the required fields
      if (empty($newAccountBilling['Email']) || empty($newAccountBilling['FirstName']) ||
          empty($newAccountBilling['LastName']) || empty($newAccountBilling['Street']) ||
          empty($newAccountBilling['City']) || empty($newAccountBilling['Zip']) ||
          empty($newAccountBilling['Country']))
      {
        $this->accountBilling = $newAccountBilling;
        $this->errormsg = $this->texts['EmptyField'];
        $this->show = 'contact';
        return;
      }

      // validate VAT Id, if provided
      if (!empty($newAccountBilling['VatId']) && !actmonIsVatIdValid($newAccountBilling['VatId']))
      {
        $this->accountBilling = $newAccountBilling;
        $this->errormsg = $this->texts['InvalidVatId'];
        $this->show = 'contact';
        return;
      }

      // generate redirect
      $this->updateAccountBilling($newAccountBilling);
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
    $args = [
      'errormsg' => $this->errormsg, // TODO: mark the text as the error
    ];
    return $this->renderTemplate('shop/2-account.html.twig', $args);
  }

  private function contact(): string
  {
    global $account;

    $args = [
      'errormsg' => $this->errormsg, // TODO: mark the text as the error
      'contact' =>  $this->invoiceContact(' *')
    ];
    return $this->renderTemplate('shop/2-contact.html.twig', $args);
  }
}
$page = new PageShopContact();
?>