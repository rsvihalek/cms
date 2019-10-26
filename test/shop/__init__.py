from test.shop.ShopTest import ShopTest

tests = ShopTest()

def Invoke(context):

    #print("Preparing testing database for shop tests...")
    test.utils.ExecuteSqlScript(context.dbConnectionInfo, 'test', 'test\\shop\\prepare-test-db.sql')

    testGroup = {
        'name': 'shop',
    }

    # anonymous user test definitions
    sessionUuid = '32fcb30f78df4241b768f6507cd2db82'
    sessionCookie = 'session=' + sessionUuid
    testMain = {
        'directory': 'main',
        'uri':       'shop.php',
        'uuid':      [sessionUuid],
    }
    testAddToCart = {
        'directory': 'add_to_cart',
        'uri':       'shop.php',
        'post':      [
            'action=tocart',
            'product=C111B4F7AA9343429E5F7220CC63DBD7',
            'quantity=1',
        ],
        'cookies':   [sessionCookie],
        'uuid':      ['880ef8355c8d4914a53e1f0120e4b927'], # cart item
    }
    testAccount = {
        'directory': 'account',
        'uri':       'shop.php',
        'get':       [
            'action=account',
        ],
        'cookies':   [sessionCookie],
    }
    # TODO: try different password
    testRegister = {
        'directory': 'register',
        'uri':       'shop.php',
        'post':      [
            'action=register',
            'user=parental@shop.act',
            'password=kukurice',
            'password2=kukurice',
        ],
        'cookies':   [sessionCookie],
        'uuid':      ['579e8966b45d4a2f801891a154b3fede'], # confirmation
    }
    testConfirmation = {
        'directory': 'confirmation',
        'uri':       'confirmation.php',
        'get':       [
            'guid=579e8966b45d4a2f801891a154b3fede',
            'session=32fcb30f78df4241b768f6507cd2db82',
        ],
    }
    testContact = {
        'directory': 'contact',
        'uri':       'shop.php',
        'get':       [
            'show=contact',
        ],
        'cookies':   [sessionCookie],
    }
    testTerms = {
        'directory': 'terms',
        'uri':       'page.php',
        'get':       [
            'path=obchod/obchodni-podminky',
        ],
        'cookies':   [sessionCookie],
    }
    # TODO: test to not post all needed data
    testOrder = {
        'directory': 'order',
        'uri':       'shop.php',
        'get':       [
            'action=invoice',
        ],
        'post':      [
            'email=invoice@shop.act',
            'phone=602123456',
            'firstname=First',
            'lastname=Last',
            'company=',
            'street=Street 35',
            'city=City',
            'zip=123 00',
            'state=',
            'country=Ceska Republika',
            'registrationid=',
            'vatid=',
            'terms=agree',
        ],
        'cookies':   [sessionCookie],
        'uuid':      [
            'c61a2cb47b0348b89f639441df4d7a62', # purchase
            'add7bf73fc46499899a63b4368eef000', # invoice
        ],
    }
    testLogout = {
        'directory': 'logout',
        'uri':       'user.php',
        'get':       [
            'action=logout',
        ],
        'cookies':   [sessionCookie],
    }
    testAdminLogin = {
        'directory': 'admin_login',
        'uri':       'user.php',
        'post':      [
            'action=login',
            'user=info@activitymon.com',
            'password=info@activitymon.com',
        ],
        'cookies':   [sessionCookie],
    }
    testAdminParentalControlMarkTest = {
        'directory': 'admin_parentalcontrol_marktest',
        'uri':       'page.php',
        'get':       [
            'path=administrace/objednavky',
            'action=marktest',
            'purchase=c61a2cb47b0348b89f639441df4d7a62',
        ],
        'cookies':   [sessionCookie],
    }
    testAdminDeleteTests = {
        'directory': 'admin_deletetests',
        'uri':       'page.php',
        'get':       [
            'path=administrace/objednavky',
            'action=deltests',
        ],
        'cookies':   [sessionCookie],
    }
    testAdminLogout = {
        'directory': 'admin_logout',
        'uri':       'user.php',
        'get':       [
            'action=logout',
        ],
        'cookies':   [sessionCookie],
    }

    tests = [
        # order ActivityMon Parentel Control
        testMain,
        testAddToCart,
        testAccount,
        testRegister,
        testConfirmation,
        testContact,
        testTerms,
        testOrder,
        testLogout,

        # mark purchase as payed under the administrator account
        testAdminLogin,
        testAdminParentalControlMarkTest,
        testAdminDeleteTests,
        testAdminLogout,
    ]

    context.InvokeTests(testGroup, tests)
