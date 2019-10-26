from test.phptest import PhpTest

class AdminTest(PhpTest):
    def __init__(self):
        super(AdminTest, self).__init__('admin')

    def Invoke(self, context):
        super(AdminTest, self).Invoke(context)

        sessionUuid = '5e0499094a4944cc8573effc5a16d145'
        self.PrepareSessionUuid(sessionUuid)
        self.LoginAsAdmin('login')

        testSummary = {
            'directory': 'summary',
            'uri':       'summary.php',
        }
        self.InvokePhpTest(testSummary)

        testAdminSummary = {
            'directory': 'admin_summary',
            'uri':       'page.php',
            'get':       [
                'path=administrace',
            ],
        }
        self.InvokePhpTest(testAdminSummary)

        testAdminOrders = {
            'directory': 'admin_orders',
            'uri':       'page.php',
            'get':       [
                'path=administrace/objednavky',
            ],
        }
        self.InvokePhpTest(testAdminOrders)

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

        testAdminOrdersRegeneratePdf = {
            'directory': 'admin_orders_regeneratepdf',
            'uri':       'page.php',
            'get':       [
                'path=administrace/objednavky',
                'action=updatepdf',
                'purchase=48CF75E0DCAB474BBAC9F0324F210756',
            ],
        }
        self.InvokePhpTest(testAdminOrdersRegeneratePdf)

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
        }
        self.PrepareUuids([
            'ac4eb8cc68ad44e186b6b9992570ea22', # purchase
            'a5a89e4f84594aabbbf7c5193f696582', # invoice
        ])
        self.InvokePhpTest(testAdminOrdersAltersis)

        testAdminOrdersAltersisPayed = {
            'directory': 'admin_orders_altersispayed',
            'uri':       'page.php',
            'get':       [
                'path=administrace/objednavky',
                'action=payed',
                'purchase=ac4eb8cc68ad44e186b6b9992570ea22',
            ],
        }
        self.InvokePhpTest(testAdminOrdersAltersisPayed)

        self.MarkPurchaseAsTest('ac4eb8cc68ad44e186b6b9992570ea22', 'admin_orders_altersismarktest')
        self.DeleteTestPurchases()

        testAdminOrdersCancel = {
            'directory': 'admin_orders_cancel',
            'uri':       'page.php',
            'get':       [
                'path=administrace/objednavky',
                'action=cancel',
                'purchase=0A9A2754B5F711E992D6E353F5D54CFA',
            ],
        }
        self.InvokePhpTest(testAdminOrdersCancel)

        self.Logout()
