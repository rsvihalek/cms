from test.phptest import PhpTest

class AdminTest(PhpTest):
    def __init__(self):
        super(AdminTest, self).__init__('admin')

    def _Invoke(self, context):

        sessionUuid = '5e0499094a4944cc8573effc5a16d145'
        self.PrepareSessionUuid(sessionUuid)
        self.LoginAsAdmin('login')

        self.Home()

        self.Page('administrace', 'admin_summary')

        self.Page('administrace/objednavky', 'admin_orders')

        testAdminOrdersDownloadPdfPre = {
            'directory': 'admin_orders_downloadpdf_pre',
            'uri':       'generator.php',
            'get':       [
                'action=invoice',
                'guid=233C68A59ED4473BBAE3F861D5677505',
            ],
            'extension': 'pdf',
        }
        self.InvokePhpTest(testAdminOrdersDownloadPdfPre)

        get = [
            'purchase=48CF75E0DCAB474BBAC9F0324F210756',
        ]
        self.Page(
            path='administrace/objednavky',
            subDirectory='admin_orders_regeneratepdf',
            action='updatepdf',
            get=get
        )

        testAdminOrdersDownloadPdfPost = {
            'directory': 'admin_orders_downloadpdf_post',
            'uri':       'generator.php',
            'get':       [
                'action=invoice',
                'guid=233C68A59ED4473BBAE3F861D5677505',
            ],
            'extension': 'pdf',
        }
        self.InvokePhpTest(testAdminOrdersDownloadPdfPost)

        self.PrepareUuids([
            'ac4eb8cc68ad44e186b6b9992570ea22', # purchase
            'a5a89e4f84594aabbbf7c5193f696582', # invoice
        ])
        post = [
            'quantity=20',
            'customer=eb725d85c3fb4ff7b87ff82bdf4e9a2b',
        ]
        self.Page(
            path='administrace/objednavky',
            subDirectory='admin_orders_coolpeople',
            action='purchase',
            post=post
        )

        self.MarkPurchaseAsPayed(
            purchaseUuid='ac4eb8cc68ad44e186b6b9992570ea22',
            subDirectory='admin_orders_coolpeoplepayed'
        )
        self.MarkPurchaseAsTest(
            purchaseUuid='ac4eb8cc68ad44e186b6b9992570ea22',
            subDirectory='admin_orders_coolpeoplemarktest'
        )
        self.DeleteTestPurchases()

        get = [
            'purchase=0A9A2754B5F711E992D6E353F5D54CFA',
        ]
        self.Page(
            path='administrace/objednavky',
            subDirectory='admin_orders_cancel',
            action='cancel',
            get=get)

        self.Page(
            path='administrace/import-webu',
            subDirectory='admin_import',
        )

        # test web importing without category specified
        post = [
            'sites=test.activitymon.com',
            'category=',
        ]
        self.Page(
            path='administrace/import-webu',
            subDirectory='admin_import_nocategory',
            action='import',
            post=post
        )

        self.Logout()
