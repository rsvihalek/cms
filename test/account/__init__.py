def Invoke(context):

    # anonymous user test definitions
    sessionUuid = '8376ab91733e4a69a3f059b4c1483850'
    sessionCookie = 'session=' + sessionUuid
    testRegistrationForm = {
        'directory': 'registration_form',
        'uri':       'registration.php',
        'uuid':      [sessionUuid],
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
        'cookies':   [sessionCookie],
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
        'cookies':   [sessionCookie],
        'uuid':      [
            '87e0129906714adb94f51c641e97cd8c', # confirmation
        ]
    }

    tests = [
        testRegistrationForm,
        testRegistrationDiffPassword,
        testRegistration,
    ]

    context.InvokeTests('account', tests)
