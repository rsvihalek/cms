from test.phptest import PhpTest

class ShopTest(PhpTest):
    def __init__(self):
        super(ShopTest, self).__init__('shop')

    def _Invoke(self, context):

        sessionUuid = '32fcb30f78df4241b768f6507cd2db82'
        self.PrepareSessionUuid(sessionUuid)
        testMain = {
            'directory': 'main',
            'uri':       'shop.php',
        }
        self.InvokePhpTest(testMain)

        testAddToCart = {
            'directory': 'add_to_cart',
            'uri':       'shop.php',
            'post':      [
                'action=tocart',
                'product=C111B4F7AA9343429E5F7220CC63DBD7',
                'quantity=1',
            ],
        }
        self.PrepareUuids([
            '880ef8355c8d4914a53e1f0120e4b927', # cart item
        ])
        self.InvokePhpTest(testAddToCart)

        testAccount = {
            'directory': 'account',
            'uri':       'shop.php',
            'get':       [
                'action=account',
            ],
        }
        self.InvokePhpTest(testAccount)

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
        }
        self.PrepareUuids([
            '579e8966b45d4a2f801891a154b3fede', # confirmation
        ])
        self.InvokePhpTest(testRegister)

        testConfirmation = {
            'directory': 'confirmation',
            'uri':       'confirmation.php',
            'get':       [
                'guid=579e8966b45d4a2f801891a154b3fede',
                'session=32fcb30f78df4241b768f6507cd2db82',
            ],
        }
        self.InvokePhpTest(testConfirmation)

        testContact = {
            'directory': 'contact',
            'uri':       'shop.php',
            'get':       [
                'show=contact',
            ],
        }
        self.InvokePhpTest(testContact)

        testTerms = {
            'directory': 'terms',
            'uri':       'page.php',
            'get':       [
                'path=obchod/obchodni-podminky',
            ],
        }
        self.InvokePhpTest(testTerms)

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
        }
        self.PrepareUuids([
            'c61a2cb47b0348b89f639441df4d7a62', # purchase
            'add7bf73fc46499899a63b4368eef000', # invoice
        ])
        self.InvokePhpTest(testOrder)

        # cancel the order from the home page
        self.Home()
        testHomeCancel = {
            'directory': 'home_cancel',
            'uri':       'summary.php',
            'get':       [
                'action=cancelorder',
                'purchase=c61a2cb47b0348b89f639441df4d7a62',
            ],
        }
        self.InvokePhpTest(testHomeCancel)

        self.Logout()

        self.LoginAsAdmin()
        self.MarkPurchaseAsTest('c61a2cb47b0348b89f639441df4d7a62', 'admin_parentalcontrol_marktest')
        self.DeleteTestPurchases()
        self.Logout()
