import test.utils

def Invoke(context):

    #print("Preparing testing database for admin tests...")
    test.utils.ExecuteSqlScript(context.dbConnectionInfo, 'test', 'test\\account\\prepare-test-db.sql')

    testGroup = {
        'name': 'account',
    }

    # anonymous user test definitions
    session1Uuid = '8376ab91733e4a69a3f059b4c1483850'
    session1Cookie = 'session=' + session1Uuid
    testRegistrationForm = {
        'directory': 'registration_form',
        'uri':       'registration.php',
        'uuid':      [session1Uuid],
    }
    testRegistrationDiffPassword = {
        'directory': 'registration_diffpassword',
        'uri':       'registration.php',
        'post':       [
            'action=register',
            'user=xyz@domain.org',
            'password=first',
            'password2=second',
        ],
        'cookies':   [session1Cookie],
    }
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
        'cookies':   [session1Cookie],
        'uuid':      [
            '87e0129906714adb94f51c641e97cd8c', # confirmation
        ]
    }
    session2Uuid = '3eca47a9dfc2462fa756c031290f3b77'
    session2Cookie = 'session=' + session2Uuid
    testConfirmation = {
        'directory': 'confirmation',
        'uri':       'confirmation.php',
        'get':       [
            'guid=87e0129906714adb94f51c641e97cd8c',
        ],
        'uuid':      [session2Uuid],
    }
    testConfirmationAlreadyRegistered = {
        'directory': 'confirmation_alreadyregistered',
        'uri':       'confirmation.php',
        'get':       [
            'guid=87e0129906714adb94f51c641e97cd8c',
        ],
        'uuid':      ['feaa97e971624de6923ff40ca954346a'],
    }
    testSettings = {
        'directory': 'settings',
        'uri':       'settings.php',
        'cookies':   [session2Cookie],
    }
    # TODO: create tests for contact information update and password change
    testLogout = {
        'directory': 'logout',
        'uri':       'user.php',
        'get':       [
            'action=logout',
        ],
        'cookies':   [session2Cookie],
    }

    tests = [
        testRegistrationForm,
        testRegistrationDiffPassword,
        testRegistration,
        testConfirmation,
        testConfirmationAlreadyRegistered,
        testSettings,
        testLogout
    ]

    context.InvokeTests(testGroup, tests)
