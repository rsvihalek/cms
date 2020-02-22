from test.phptest import PhpTest

class AccountTest(PhpTest):
    def __init__(self):
        super(AccountTest, self).__init__('account')

    def _Invoke(self, context):

        userEmail = 'xyz@domain.org'

        session1Uuid = '8376ab91733e4a69a3f059b4c1483850'
        testRegistrationForm = {
            'directory': 'registration_form',
            'uri':       'registration.php',
        }
        self.PrepareSessionUuid(session1Uuid)
        self.InvokePhpTest(testRegistrationForm)
        self.SessionUuid(session1Uuid)

        testRegistrationDiffPassword = {
            'directory': 'registration_diffpassword',
            'uri':       'registration.php',
            'post':       [
                'action=register',
                'user=' + userEmail,
                'password=first',
                'password2=second',
            ],
        }
        self.InvokePhpTest(testRegistrationDiffPassword)

        # TODO: create test for already used e-mail address

        testRegistration = {
            'directory': 'registration',
            'uri':       'registration.php',
            'post':       [
                'action=register',
                'user=' + userEmail,
                'password=second',
                'password2=second',
            ],
        }
        self.PrepareUuids([
            '87e0129906714adb94f51c641e97cd8c', # confirmation
        ])
        self.InvokePhpTest(testRegistration)

        session2Uuid = '3eca47a9dfc2462fa756c031290f3b77'
        testConfirmation = {
            'directory': 'confirmation',
            'uri':       'confirmation.php',
            'get':       [
                'guid=87e0129906714adb94f51c641e97cd8c',
            ],
        }
        self.SessionUuid(None)
        self.PrepareSessionUuid(session2Uuid)
        self.InvokePhpTest(testConfirmation)

        testConfirmationAlreadyRegistered = {
            'directory': 'confirmation_alreadyregistered',
            'uri':       'confirmation.php',
            'get':       [
                'guid=87e0129906714adb94f51c641e97cd8c',
            ],
        }
        self.SessionUuid(None)
        self.PrepareUuids([
            'feaa97e971624de6923ff40ca954346a' # temporary session
        ])
        self.InvokePhpTest(testConfirmationAlreadyRegistered)
        self.SessionUuid(session2Uuid)

        testSettings = {
            'directory': 'settings',
            'uri':       'settings.php',
        }
        self.InvokePhpTest(testSettings)

        # try to change password with invalid old password
        self.ChangePassword(
            subDirectory='pswdchange_invalid',
            oldPassword='old',
            newPassword1='third',
            newPassword2='third'
        )

        # try to change password with different new passwords
        self.ChangePassword(
            subDirectory='pswdchange_diff',
            oldPassword='old',
            newPassword1='third',
            newPassword2='diff'
        )

        # change account password
        self.ChangePassword(
            subDirectory='pswdchange',
            oldPassword='second',
            newPassword1='third',
            newPassword2='third'
        )
        self.Logout()
        self.Login(userEmail, 'third')

        # change account's contact information
        testChangeContact = {
            'directory': 'settings_contact',
            'uri':       'settings.php',
            'post':      [
                'action=updatecontact',
                'email=new email',
                'phone=new phone',
                'firstname=new firstname',
                'lastname=new lastname',
                'company=new company',
                'street=new street',
                'city=new city',
                'zip=newzip',
                'state=new state',
                'country=new country',
                'registrationid=123456789012345',
                'vatid=new vatid',
            ],
        }
        self.InvokePhpTest(testChangeContact)

        self.Logout()

        # try to reset account password
        testResetForm = {
            'directory': 'reset_form',
            'uri':       'password-reset.php',
        }
        self.InvokePhpTest(testResetForm)

        # TODO: test unknown e-mail
        # TODO: test different passwords

        newPassword = 'newPassword'
        testResetRequest = {
            'directory': 'reset_request',
            'uri':       'password-reset.php',
            'post':      [
                'action=resetpwd',
                'user=' + userEmail,
                'password=' + newPassword,
                'password2=' + newPassword,
            ],
        }
        self.PrepareUuids([
            '38cd5ad687fa4fe98015870b6e877df3', # confirmation
        ])
        self.InvokePhpTest(testResetRequest)

        # simulate the user clicked on the link in the e-mail
        session3Uuid = 'ba3cd7b302b947b6b2ca0c9298fbd49b'
        testResetConfirmation = {
            'directory': 'reset_confirm',
            'uri':       'confirmation.php',
            'get':       [
                'guid=38cd5ad687fa4fe98015870b6e877df3',
            ],
        }
        self.SessionUuid(None)
        self.PrepareSessionUuid(session3Uuid)
        self.InvokePhpTest(testResetConfirmation)

        self.Logout('reset_logout')

        # login with new password
        self.Login(userEmail, newPassword, 'reset_login')
        self.Logout('reset_logout')

    def ChangePassword(self, subDirectory, oldPassword, newPassword1, newPassword2=None):

        if newPassword2 is None:
            newPassword2 = newPassword1

        testDefinition = {
            'directory': subDirectory,
            'uri':       'settings.php',
            'post':      [
                'action=changepwd',
                'password=' + oldPassword,
                'newpassword1=' + newPassword1,
                'newpassword2=' + newPassword2,
            ],
        }
        self.InvokePhpTest(testDefinition)
