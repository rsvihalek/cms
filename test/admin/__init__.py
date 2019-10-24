import test.utils

def Invoke(context):

    #print("Preparing testing database for admin tests...")
    test.utils.ExecuteSqlScript(context.dbConnectionInfo, 'test', 'test\\admin\\prepare-test-db.sql')

    testGroup = {
        'name': 'admin',
    }

    # administrator test definitions
    sessionUuid = '5e0499094a4944cc8573effc5a16d145'
    sessionCookie = 'session=' + sessionUuid
    testLogin = {
        'directory': 'login',
        'uri':       'user.php',
        'post':      [
            'action=login',
            'user=info@activitymon.com',
            'password=info@activitymon.com',
        ],
        'uuid':      [sessionUuid],
    }
    testSummary = {
        'directory': 'summary',
        'uri':       'summary.php',
        'cookies':   [sessionCookie],
    }
    testAdminSummary = {
        'directory': 'admin_summary',
        'uri':       'page.php',
        'get':       [
            'path=administrace',
        ],
        'cookies':   [sessionCookie],
    }
    testAdminOrders = {
        'directory': 'admin_orders',
        'uri':       'page.php',
        'get':       [
            'path=administrace/objednavky',
        ],
        'cookies':   [sessionCookie],
    }
    testAdminOrdersDownloadPdfPre = {
        'directory': 'admin_orders_downloadpdf_pre',
        'uri':       'generator.php',
        'get':       [
            'action=invoice',
            'guid=233C68A59ED4473BBAE3F861D5677505',
        ],
        'cookies':   [sessionCookie],
        'extension': 'pdf',
    }
    testAdminOrdersRegeneratePdf = {
        'directory': 'admin_orders_regeneratepdf',
        'uri':       'page.php',
        'get':       [
            'path=administrace/objednavky',
            'action=updatepdf',
            'purchase=48CF75E0DCAB474BBAC9F0324F210756',
        ],
        'cookies':   [sessionCookie],
    }
    testAdminOrdersDownloadPdfPost = {
        'directory': 'admin_orders_downloadpdf_post',
        'uri':       'generator.php',
        'get':       [
            'action=invoice',
            'guid=233C68A59ED4473BBAE3F861D5677505',
        ],
        'cookies':   [sessionCookie],
        'extension': 'pdf',
    }
    testAdminOrdersAltersis = {
        'directory': 'admin_orders_altersis',
        'uri':       'page.php',
        'get':       [
            'path=administrace/objednavky',
        ],
        'post':      [
            'action=purchase',
            'quantity=160',
            'customer=ba48cc22687c43dba65fbc9ff61363e8',
        ],
        'cookies':   [sessionCookie],
        'uuid':      [
            'ac4eb8cc68ad44e186b6b9992570ea22', # purchase
            'a5a89e4f84594aabbbf7c5193f696582', # invoice
        ],
    }
    testAdminOrdersAltersisPayed = {
        'directory': 'admin_orders_altersispayed',
        'uri':       'page.php',
        'get':       [
            'path=administrace/objednavky',
            'action=payed',
            'purchase=ac4eb8cc68ad44e186b6b9992570ea22',
        ],
        'cookies':   [sessionCookie],
    }
    testAdminOrdersAltersisMarkTest = {
        'directory': 'admin_orders_altersismarktest',
        'uri':       'page.php',
        'get':       [
            'path=administrace/objednavky',
            'action=marktest',
            'purchase=ac4eb8cc68ad44e186b6b9992570ea22',
        ],
        'cookies':   [sessionCookie],
    }
    testAdminOrdersDeleteTests = {
        'directory': 'admin_orders_deletetests',
        'uri':       'page.php',
        'get':       [
            'path=administrace/objednavky',
            'action=deltests',
        ],
        'cookies':   [sessionCookie],
    }
    testLogout = {
        'directory': 'logout',
        'uri':       'user.php',
        'get':       [
            'action=logout',
        ],
        'cookies':   [sessionCookie],
    }

    tests = [
        testLogin,
        testSummary,
        testAdminSummary,
        testAdminOrders,
        testAdminOrdersDownloadPdfPre,
        testAdminOrdersRegeneratePdf,
        testAdminOrdersDownloadPdfPost,
        testAdminOrdersAltersis,
        testAdminOrdersAltersisPayed,
        testAdminOrdersAltersisMarkTest,
        testAdminOrdersDeleteTests,
        testLogout,
    ]

    context.InvokeTests(testGroup, tests)
