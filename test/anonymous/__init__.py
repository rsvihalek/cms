def Invoke(context):

    testGroup = {
        'name': 'anonymous',
    }

    # anonymous user test definitions
    sessionUuid = '473ffa69badb4980987a904c3da021a0'
    sessionCookie = 'session=' + sessionUuid
    testPageNotFound = {
        'directory': 'page_not_found',
        'uri':       'page.php',
        'uuid':      [sessionUuid],
    }
    testSummary = {
        'directory': 'summary',
        'uri':       'summary.php',
        'cookies':   [sessionCookie],
    }
    testOlderEvents = {
        'directory': 'older_events',
        'uri':       'page.php',
        'get':       [
            'path=starsi-udalosti',
        ],
        'cookies':   [sessionCookie],
    }
    testDownload = {
        'directory': 'download',
        'uri':       'download.php',
        'cookies':   [sessionCookie],
    }
    # TODO: create tests for downloads per category
    testSupport = {
        'directory': 'support',
        'uri':       'support.php',
        'cookies':   [sessionCookie],
    }
    testSettings = {
        'directory': 'settings',
        'uri':       'settings.php',
        'cookies':   [sessionCookie],
    }
    testLoginForm = {
        'directory': 'login_form',
        'uri':       'user.php',
        'cookies':   [sessionCookie],
    }

    tests = [
        testPageNotFound,
        testSummary,
        testOlderEvents,
        testDownload,
        testSupport,
        testSettings,
        testLoginForm,
    ]

    context.InvokeTests(testGroup, tests)
