<?php
include_once(__DIR__ . '/../page.php');

class PageSettings extends PageContact
{
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

    $this->texts['SettingsTitle'] = '';
    $this->texts['DifferentPswd'] = '';
    $this->texts['DifferentOldPswd'] = '';
  }

  public function handleAction($action)
  {
    global $account;
    global $session;
    global $environment;

    // handle "change password" action
    if ($action == 'changepwd')
    {
      // obtain request parameters
      $oldpassword = $environment->getParam('password');
      $newpassword1 = $environment->getParam('newpassword1');
      $newpassword2 = $environment->getParam('newpassword2');

      // check for same password specification
      if ($newpassword1 != $newpassword2)
      {
        logInformation("Rejecting password change request, different new passwords");
        $this->errormsg = $this->texts['DifferentPswd'];
        return;
      }

      // obtain MD5 hash 
      $pswdmd5 = md5($oldpassword);

      // check the old password
      $select = "SELECT HEX(PasswordMd5) AS PasswordMd5 FROM AccountUser WHERE Id=" . $session['userid'];
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);
      if (strtolower($pswdmd5) != strtolower($row['PasswordMd5']))
      {
        logInformation("Rejecting password change request, invalid password specified");
        $this->errormsg = $this->texts['DifferentOldPswd'];
        return;
      }

      $pswdmd5 = md5($newpassword1);

      $update = "UPDATE AccountUser SET PasswordMd5=UNHEX('" . $pswdmd5 . "') WHERE Id=" . $session['userid'];
      sqlExecute($update);
      return;
    }

    // handle "update contact information" action
    if ($action == 'updatecontact')
    {
      // obtain invoicing information
      $email = $environment->getParam('email');
      $phone = $environment->getParam('phone');
      $firstname = $environment->getParam('firstname');
      $lastname = $environment->getParam('lastname');
      $company = $environment->getParam('company');
      $street = $environment->getParam('street');
      $city = $environment->getParam('city');
      $zip = $environment->getParam('zip');
      $state = $environment->getParam('state');
      $country = $environment->getParam('country');
      $registrationid = $environment->getParam('registrationid');
      $vatid = $environment->getParam('vatid');

      # TODO: check received data for its maximal length

      $valid = true;

      // update account invoice information
      $update = "UPDATE Account SET InvoiceEmail=" . sqlNullString($email) . ", " .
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
      return;
    }

    // call parent implementation
    parent::handleAction($action);
  }

  protected function title(): string
  {
    return $this->texts['SettingsTitle'];
  }

  protected function generateBody(): string
  {
    global $account;

    if (sessionIsAnonymous())
    {
      return '';
    }
    else
    {
      $select = "SELECT InvoiceEmail, InvoicePhone, InvoiceFirstName, InvoiceLastName, InvoiceCompany, InvoiceStreet, " .
                "InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId, InvoiceVatId " .
                "FROM Account WHERE Id=" . $account['id'];
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);

      $args = [
        'errormsg' => $this->errormsg,
        'contact' => $this->invoiceContact($row)
      ];

      return $this->renderTemplate('settings.html.twig', $args);
    }
  }
}
$page = new PageSettings();
?>