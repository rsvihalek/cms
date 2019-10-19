import test.utils

def Invoke(context):

    #print("Preparing testing database for admin tests...")
    #test.utils.ExecuteSqlScript(context.dbConnectionInfo, 'test', 'test\\shop\\prepare-test-db.sql')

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
        'post':       [
            'action=tocart',
            'product=C111B4F7AA9343429E5F7220CC63DBD7',
            'quantity=1',
        ],
        'cookies':   [sessionCookie],
        'uuid':      ['880ef8355c8d4914a53e1f0120e4b927'],
    }

    tests = [
        testMain,
        testAddToCart,
    ]

    context.InvokeTests('shop', tests)
