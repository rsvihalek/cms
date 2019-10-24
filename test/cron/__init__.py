def Invoke(context):

    testGroup = {
        'name': 'cron',
    }

    # cron test definitions
    # TODO: set timestamp, it is crucial to the cron
    testDaily = {
        'directory': 'daily',
        'uri':       'cron-daily.php',
        'get':       [
            'key=8963hdqIH99js',
        ],
    }
    # TODO: create test for invalid key

    tests = [
        testDaily,
    ]

    context.InvokeTests(testGroup, tests)
