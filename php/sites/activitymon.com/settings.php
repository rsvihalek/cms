<?php
include_once '../../pageobsolete.php';

class frontendSettings extends PageObsolete
{
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct(8);
  }

  public function handleAction($action)
  {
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
        $this->errormsg = frontendText('DifferentOldPswd');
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

  public function generateBody()
  {
    global $account;

    if (sessionIsAnonymous())
    {

    }
    else
    {
      if (!empty($this->errormsg))
      {
        echo("<p>" . $this->errormsg . "</p>");
      }
?>
<form id="password" name="password" action="/settings.php" method="post">
  <input type="hidden" id="action" name="action" value="changepwd" />

  <table>
    <tr><td><?php frontendEchoText('OldPassword'); ?>:</td>
    <td><input type="password" name="password" id="password" /></td></tr>

    <tr><td><?php frontendEchoText('NewPassword1'); ?>:</td>
    <td><input type="password" name="newpassword1" id="newpassword1" /></td></tr>

    <tr><td><?php frontendEchoText('NewPassword2'); ?>:</td>
    <td><input type="password" name="newpassword2" id="newpassword2" /></td></tr>
  </table>

  <input type="submit" value="<?php frontendEchoText('ChangePassword'); ?>" />
</form>

<br /><br />

<form id="contact" name="contact" action="/settings.php" method="post">
  <input type="hidden" id="action" name="action" value="updatecontact" />
<?php
    $select = "SELECT InvoiceEmail, InvoicePhone, InvoiceFirstName, InvoiceLastName, InvoiceCompany, InvoiceStreet, " .
              "InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId, InvoiceVatId " .
              "FROM Account WHERE Id=" . $account['id'];
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $this->invoiceContact($row);
?>
  <input type="submit" value="<?php frontendEchoText('UpdateContact'); ?> " />
</form>
<?php
    }
  }
}
function pageCreate()
{
  return new frontendSettings();
}

pageProcess();
?>
