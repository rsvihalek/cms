from test.phptest import PhpTest

class AdminTest(PhpTest):
    def __init__(self):
        super(AdminTest, self).__init__('admin')

    def _Invoke(self, context):

        sessionUuid = '5e0499094a4944cc8573effc5a16d145'
        self.PrepareSessionUuid(sessionUuid)
        self.LoginAsAdmin('login')

        self.Home()
        self.DownloadActivationKeyPdf(
            activationKeyUuid='80a774326f8b46659f56f197b3d108a5',
            subDirectory='actkey_parental'
        )

        self.Page('cs/administrace', 'admin_summary')

        self.Page('cs/administrace/objednavky', 'admin_orders')

        self.DownloadInvoicePdf(
            invoiceUuid='233C68A59ED4473BBAE3F861D5677505',
            subDirectory='admin_orders_downloadpdf_pre'
        )

        post = [
            'purchase=48CF75E0DCAB474BBAC9F0324F210756',
        ]
        self.Page(
            path='administrace/objednavky',
            subDirectory='admin_orders_regeneratepdf',
            action='updatepdf',
            post=post)

        self.DownloadInvoicePdf(
            invoiceUuid='233C68A59ED4473BBAE3F861D5677505',
            subDirectory='admin_orders_downloadpdf_post'
        )

        self.PrepareUuids([
            'ac4eb8cc68ad44e186b6b9992570ea22', # purchase
            'a5a89e4f84594aabbbf7c5193f696582', # invoice
        ])
        post = [
            'quantity=160',
            'customer=ba48cc22687c43dba65fbc9ff61363e8',
        ]
        self.Page(
            path='administrace/objednavky',
            subDirectory='admin_orders_altersis',
            action='purchase',
            post=post)

        self.MarkPurchaseAsPayed(
            purchaseUuid='ac4eb8cc68ad44e186b6b9992570ea22',
            subDirectory='admin_orders_altersispayed'
        )
        self.MarkPurchaseAsTest(
            purchaseUuid='ac4eb8cc68ad44e186b6b9992570ea22',
            subDirectory='admin_orders_altersismarktest'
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

    def DownloadInvoicePdf(self, invoiceUuid, subDirectory):
        self.Page(
            path='cs/ke-stazeni/faktura/' + invoiceUuid,
            subDirectory=subDirectory,
            extension='pdf'
        )

    def DownloadActivationKeyPdf(self, activationKeyUuid, subDirectory):
        self.Page(
            path='cs/ke-stazeni/aktivacni-klic/' + activationKeyUuid,
            subDirectory=subDirectory,
            extension='pdf'
        )
