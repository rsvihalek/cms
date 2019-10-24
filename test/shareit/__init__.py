import test.utils

def Invoke(context):

    #print("Preparing testing database for shareit tests...")
    #test.utils.ExecuteSqlScript(context.dbConnectionInfo, 'test', 'test\\shareit\\prepare-test-db.sql')

    testGroup = {
        'name': 'shareit',
        'datetime': '2019-10-18 09:12:56',
        'hostpath': 'php\\api\\',
        'authuser': 'keygen',
    }

    # administrator test definitions
    #sessionCookie = 'session=473ffa69badb4980987a904c3da021a0'
    testParentalControl = {
        'directory': 'parental_control',
        'uri':       'shareit/index.php',
        'post':      [
            'PURCHASE_ID=300323950',
            'RUNNING_NO=1',
            'PURCHASE_DATE=22/10/2019',
            'PRODUCT_NAME=ActivityMon Parental Control',
            'PRODUCT_ID=300323950',
            'QUANTITY=1',
            'REG_NAME=Lojza Podružák',
            'ADDITIONAL1=',
            'ADDITIONAL2=',
            'RESELLER=',
            'LASTNAME=Podružák',
            'FIRSTNAME=Lojza',
            'COMPANY=Lojzovic společnost',
            'EMAIL=lojza@company.cz',
            'PHONE=123 456 789',
            'FAX=',
            'STREET=Ulice 98/7',
            'CITY=Mesto 8 - U křížku',
            'ZIP=123 45',
            'STATE=Střední Morava',
            'COUNTRY=Czech Republic',
            'ENCODING=',
            'LANGUAGE_ID=1',
            'IS_TEST=yes',
            'NLALLOW=YES',
            'PROMOTION_NAME=',
            'PROMOTION_COUPON_CODE=',
        ],
        'uuid':      [
            'b9990c0772944803b3430047c2a66e6c', # purchase
            '6832a494bed643278e7f01f715e137c0', # activation key
        ],
    }

    tests = [
        testParentalControl,

        # cleanup: reverted performed purchases
    ]

    context.InvokeTests(testGroup, tests)
