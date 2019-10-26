from test.phptest import PhpTest

class AccountTest(PhpTest):
    def __init__(self):
        super(AccountTest, self).__init__('account')

    def Invoke(self, context):
        super(AccountTest, self).Invoke(context)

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
                'user=xyz@domain.org',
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
                'user=xyz@domain.org',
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

        # TODO: create tests for contact information update and password change

        self.Logout()
