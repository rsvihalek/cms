from test.phptest import PhpTest
import datetime

class AdminTest(PhpTest):
    def __init__(self):
        super(AdminTest, self).__init__('admin')

        self.invoiceItems = [
            'type',
            'id',
            'varsym',
            'subject',
            'counterparty',
            'accounted',
            'issuedate',
            'vatdate',
            'duedate',
            'currency'
        ]
        for index in range(1, 7):
            item = [
                'label' + str(index),
                'quantity' + str(index),
                'price' + str(index),
                'vat' + str(index),
                'pricevat' + str(index)
            ]
            self.invoiceItems.extend(item)

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 4, 8, 16, 6, 51)
        self.SetCurrentTime(dateTime)

        sessionUuid = 'bbb30104c51b4d08a8904a1edb460dc6'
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
        self.PrepareUuids([
            'e15050da62ed4760a493d8acd01e4cf2', # invoice file
        ])
        self.Page(
            resource='/cs/administrace/objednavky',
            subDirectory='admin_orders_regeneratepdf',
            action='updatepdf',
            post=post)

        self.DownloadInvoicePdf(
            invoiceUuid='233C68A59ED4473BBAE3F861D5677505',
            subDirectory='admin_orders_downloadpdf_invalid'
        )

        self.DownloadInvoicePdf(
            invoiceUuid='e15050da62ed4760a493d8acd01e4cf2',
            subDirectory='admin_orders_downloadpdf_post'
        )

        self.PrepareUuids([
            'ac4eb8cc68ad44e186b6b9992570ea22', # purchase
            'a5a89e4f84594aabbbf7c5193f696582', # invoice
            '9ad0493e625348e3821f0c8f465483d1', # invoice file
        ])
        post = [
            'quantity=20',
            'customer=eb725d85c3fb4ff7b87ff82bdf4e9a2b',
        ]
        self.Page(
            resource='/cs/administrace/objednavky',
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
            resource='/cs/administrace/objednavky',
            subDirectory='admin_orders_cancel',
            action='cancel',
            get=get)

        # news
        self.Page(
            resource='/cs/administrace/novinky',
            subDirectory='news'
        )

        self.Page(
            resource='/cs/administrace/import-webu',
            subDirectory='admin_import',
        )

        self.Page(
            resource='/cs/administrace/kategorizace-webu',
            subDirectory='admin_sites_categories',
        )

        # account.microsoft.com
        post = [
            'site=7FF9A33E4807FB22656EF536A46399635958302D',
            'category=15'
        ]
        self.Page(
            resource='/cs/administrace/kategorizace-webu',
            subDirectory='sites_categories2',
            action='assign',
            post=post
        )

        # test web importing without category specified
        post = [
            'sites=test.activitymon.com',
            'category='
        ]
        self.Page(
            resource='/cs/administrace/import-webu',
            subDirectory='admin_import_nocategory',
            action='import',
            post=post
        )

        self.Logout()

    def DownloadInvoicePdf(self, invoiceUuid, subDirectory):
        self.Page(
            resource='/cs/ke-stazeni/faktura/' + invoiceUuid,
            subDirectory=subDirectory,
            extension='pdf'
        )

    def DownloadActivationKeyPdf(self, activationKeyUuid, subDirectory):
        self.Page(
            resource='/cs/ke-stazeni/aktivacni-klic/' + activationKeyUuid,
            subDirectory=subDirectory,
            extension='pdf'
        )
