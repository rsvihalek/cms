from test.phptest import PhpTest
import datetime

class ShareItTest(PhpTest):
    def __init__(self):
        super(ShareItTest, self).__init__('shareit')

    def _Invoke(self, context):

        # ActivityMon Parental Control
        dateTime = datetime.datetime(2020, 4, 11, 16, 26, 14)
        self.SetCurrentTime(dateTime)
        parentalControlPurchaseUuid = 'b9990c0772944803b3430047c2a66e6c'
        self.Purchase(
            productName =       'ActivityMon Parental Control',
            subDirectory =      'parental-control',
            productId =         '300323950',
            purchaseId =        '300323950',
            purchaseUuid =      parentalControlPurchaseUuid,
            activationKeyUuid = '6832a494bed643278e7f01f715e137c0',
            email =             'info@activitymon.com'
        )
        self.ActivateKey(
            '9064a0a046b147c4b27fa6ff5f18357d',
            10131,
            21529209867,
            'parental-control-activation'
        )

        # ActivityMon Terminal Server
        userEmail = 'lojza@company.cz'
        dateTime = datetime.datetime(2020, 4, 12, 13, 26, 14)
        self.SetCurrentTime(dateTime)
        terminalServerPurchaseUuid = '8c603bd25de94fc5961733609cd05db5'
        self.Purchase(
            productName =       'ActivityMon Terminal Server',
            quantity =          50,
            subDirectory =      'terminal-server',
            productId =         '300390140',
            purchaseId =        '651051183',
            purchaseUuid =      terminalServerPurchaseUuid,
            activationKeyUuid = 'f1441e0a2e314676a2ca1546d8a13328',
            email =             userEmail
        )
        self.ActivateKey(
            'e05bca2955ae4e8e804be08c0c291cfd',
            10137,
            21295501632,
            'terminal-server-activation'
        )

        # TODO: add tests for other products

        # test if activation key will be assigned to the new account
        self.SessionUuid(None)
        sessionUuid = '54fd1565074b4084a80f433ba10531e4'
        self.PrepareSessionUuid(sessionUuid)
        post = [
            'user=' + userEmail,
            'password=second',
            'password2=second'
        ]
        confirmationUuid = '43700dbb44734139b01ee0db8b76e930'
        self.PrepareUuids([
            confirmationUuid, # confirmation
        ])
        self.Page(
            resource='/cs/ucet/registrace',
            subDirectory='assign-registration',
            action='register',
            post=post
        )
        
        self.Confirmation(
            confirmationUuid=confirmationUuid,
            subDirectory='assign-confirmation'
        )

        self.AccountSummary(subDirectory='assign-account')

        # cleanup: login as administrator and delete testing purchases
        self.SessionUuid(None)
        sessionUuid = '0ae1da348ed94269abff7f9777cebcab'
        self.PrepareSessionUuid(sessionUuid)
        self.LoginAsAdmin()

        # check if ActivityMon Parental has been assigned to the account
        self.AccountSummary()

        self.MarkPurchaseAsPayed(parentalControlPurchaseUuid, 'admin-parental-payed')
        #self.MarkPurchaseAsPayed(terminalServerPurchaseUuid, 'admin-terminal-payed')

        self.DeleteTestPurchases()
        self.Logout('admin-logout')

    def Purchase(self, productName, subDirectory, productId, purchaseId, purchaseUuid, activationKeyUuid,
        quantity=1, email='lojza@company.cz'):
        self.PrepareUuids([
            purchaseUuid,
            activationKeyUuid
        ])

        purchaseDefinition = {
            'directory': subDirectory,
            'hostpath': 'deploy/cms/sites/activitymon.com/api/',
            'host':     'api.activitymon.com',
            'uri':      'shareit/index.php',
            'authuser': 'keygen',
            'post':      [
                'PURCHASE_ID=' + purchaseId,
                'RUNNING_NO=1',
                'PURCHASE_DATE=11/04/2020',
                'PRODUCT_NAME=' + productName,
                'PRODUCT_ID=' + productId,
                'QUANTITY=' + str(quantity),
                'REG_NAME=Lojza Podružák',
                'ADDITIONAL1=',
                'ADDITIONAL2=',
                'RESELLER=',
                'LASTNAME=Podružák',
                'FIRSTNAME=Lojza',
                'COMPANY=Lojzovic společnost',
                'EMAIL=' + email,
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
        }

        self.InvokePhpTest(purchaseDefinition)
