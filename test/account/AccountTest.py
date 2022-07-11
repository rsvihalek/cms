from test.phptest import PhpTest

class AccountTest(PhpTest):
    def __init__(self):
        super(AccountTest, self).__init__('account')

    def _Invoke(self, context):

        userEmail = 'xyz@domain.org'

        session1Uuid = '8376ab91733e4a69a3f059b4c1483850'
        self.PrepareSessionUuid(session1Uuid)
        self.Page(
            resource='/cs/ucet/registrace',
            subDirectory='registration-form'
        )
        self.SessionUuid(session1Uuid)

        post = [
            'user=neplatny@email',
            'password=first',
            'password2=first'
        ]
        self.Page(
            resource='/cs/ucet/registrace',
            subDirectory='registration-invalidemail',
            action='register',
            post=post
        )

        post = [
            'user=' + userEmail,
            'password=first',
            'password2=second'
        ]
        self.Page(
            resource='/cs/ucet/registrace',
            subDirectory='registration-diffpassword',
            action='register',
            post=post
        )

        # TODO: create test for already used e-mail address

        post = [
            'user=' + userEmail,
            'password=second',
            'password2=second'
        ]
        confirmationUuid = '87e0129906714adb94f51c641e97cd8c'
        self.PrepareUuids([
            confirmationUuid, # confirmation
        ])
        self.Page(
            resource='/cs/ucet/registrace',
            subDirectory='registration',
            action='register',
            post=post
        )

        session2Uuid = '3eca47a9dfc2462fa756c031290f3b77'
        self.SessionUuid(None)
        self.PrepareSessionUuid(session2Uuid)
        self.Confirmation(
            confirmationUuid=confirmationUuid,
            subDirectory='confirmation'
        )

        self.SessionUuid(None)
        self.PrepareUuids([
            'feaa97e971624de6923ff40ca954346a' # temporary session
        ])
        self.Confirmation(
            confirmationUuid=confirmationUuid,
            subDirectory='confirmation-alreadyregistered'
        )
        self.SessionUuid(session2Uuid)

        self.Settings()

        # try to change password with invalid old password
        self.ChangePassword(
            subDirectory='pswdchange-invalid',
            oldPassword='old',
            newPassword1='third',
            newPassword2='third'
        )

        # try to change password with different new passwords
        self.ChangePassword(
            subDirectory='pswdchange-diff',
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
        self.Login(userEmail, 'second', 'login-wrongpswd')
        self.Login(userEmail, 'third')

        # change account's contact information
        self.PrepareUuids([
            'ebf7bbfeb4284aa79cf26aa40b001f20', # subject
            '26fb43ea83194691be695c5d76ab4ff7' # subject billing
        ])
        post = [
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
            'taxid=123456789012345',
            'vatid=new vatid'
        ]
        self.Settings(
            subDirectory='settings-contact',
            post=post
        )

        self.Logout()

        # try to reset account password
        self.Page(
            resource='/cs/ucet/obnova-hesla',
            subDirectory='reset-form'
        )

        # test unknown e-mail
        newPassword = 'newPassword'
        post = [
            'action=resetpwd',
            'user=invalid.email',
            'password=' + newPassword,
            'password2=' + newPassword,
        ]
        self.Page(
            resource='/cs/ucet/obnova-hesla',
            subDirectory='reset-invalidemail',
            post=post
        )

        # TODO: test different passwords

        confirmationUuid = '38cd5ad687fa4fe98015870b6e877df3'
        post = [
            'action=resetpwd',
            'user=' + userEmail,
            'password=' + newPassword,
            'password2=' + newPassword,
        ]
        self.PrepareUuids([
            confirmationUuid, # confirmation
        ])
        self.Page(
            resource='/cs/ucet/obnova-hesla',
            subDirectory='reset-request',
            post=post
        )

        # simulate the user clicked on the link in the e-mail
        session3Uuid = 'ba3cd7b302b947b6b2ca0c9298fbd49b'
        self.SessionUuid(None)
        self.PrepareSessionUuid(session3Uuid)
        self.Confirmation(
            confirmationUuid=confirmationUuid,
            subDirectory='reset-confirm'
        )

        self.Logout('reset-logout')

        # login with new password
        self.Login(userEmail, newPassword, 'reset-login')
        self.Logout('reset-logout')

        # delete created account
        self.LoginAsAdmin(
            subDirectory='admin-login'
        )
        post = [
            'action=delete',
            'account=2000'
        ]
        self.Page(
            resource='/cs/administrace/uzivatelske-ucty',
            subDirectory='admin-delete-account',
            post=post
        )
        self.Logout(
            subDirectory='admin-logout'
        )

    def ChangePassword(self, subDirectory, oldPassword, newPassword1, newPassword2=None):

        if newPassword2 is None:
            newPassword2 = newPassword1

        post = [
            'action=changepwd',
            'password=' + oldPassword,
            'newpassword1=' + newPassword1,
            'newpassword2=' + newPassword2
        ]
        self.Settings(
            subDirectory=subDirectory,
            post=post
        )
