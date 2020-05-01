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

        # received invoices
        self.Page(
            resource='/cs/administrace/prijate-faktury',
            subDirectory='received'
        )

        self.Page(
            resource='/cs/administrace/prijate-faktury/nova',
            subDirectory='received_newform'
        )

        invoice = {}
        for item in self.invoiceItems:
            invoice[item] = ''
        invoice['type'] = '3'
        invoice['currency'] = '1'

        # test invalid id of new received invoice
        #self.NewReceivedInvoice(
        #    invoice=invoice,
        #    subDirectory='received_invalidid'
        #)

        # test invalid accounted date of new received invoice        
        self.NewReceivedInvoice(
            invoice=invoice,
            subDirectory='received_invalidaccounted'
        )
        # TODO: test more invalid items
        # TODO: test no items

        invoice['counterparty'] = '7d2c50463e8348b0b65fb8910a58c80d'
        invoice['subject'] = 'b6d7bc6fcead4b4b8d0780c1b2200dc6'
        invoice['accounted'] = '2020-01-01'
        invoice['vatdate'] = '2020-01-01'

        invoice['label1'] =    'WD My Cloud'
        invoice['quantity1'] = ''
        invoice['price1'] =    ''
        invoice['vat1'] =      ''
        invoice['pricevat1'] = '13990'

        invoice['label2'] =    'Pinnacle Studio'
        invoice['quantity2'] = '1'
        invoice['price2'] =    '1 817.36'
        invoice['vat2'] =      '0.21'
        invoice['pricevat2'] = ''

        dateTime = datetime.datetime(2020, 4, 9)
        self.SetCurrentTime(dateTime)
        self.PrepareUuids([
            'c66b9a964f7a4051bf07d1ed54dee5e3', # invoice
            '78436d31a463487aa7b45316112f2ecd', # invoice file
        ])
        files = [
            'file1=alza_cz.pdf'
        ]
        self.NewReceivedInvoice(
            invoice=invoice,
            subDirectory='received_new',
            files=files
        )

        self.Page(
            resource='/cs/administrace/prijate-faktury',
            subDirectory='received2'
        )

        self.DownloadInvoicePdf(
            invoiceUuid='78436d31a463487aa7b45316112f2ecd',
            subDirectory='received_file'
        )

        # test submit the invoice with same file and name
        invoice['id'] = '2200003486'
        invoice['accounted'] = '2020-02-17'
        invoice['vatdate'] = '2020-02-17'

        invoice['quantity2'] = '2'

        self.PrepareUuids([
            '3beaad9fc79949f68b5bc441f2a69069', # invoice
            'fa8ffe2c90194e82bd5e93504d86fe6c', # invoice file
        ])
        files = [
            'file1=alza_cz.pdf'
        ]
        self.NewReceivedInvoice(
            invoice=invoice,
            subDirectory='received_new2',
            files=files
        )

        self.Page(
            resource='/cs/administrace/prijate-faktury',
            subDirectory='received3'
        )

        # accounting
        self.Page(
            resource='/cs/administrace/ucetnictvi',
            subDirectory='accounting'
        )

        # news
        self.Page(
            resource='/cs/administrace/novinky',
            subDirectory='news'
        )

        self.Page(
            resource='/cs/administrace/import-webu',
            subDirectory='admin_import',
        )

        # test web importing without category specified
        post = [
            'sites=test.activitymon.com',
            'category=',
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

    def NewReceivedInvoice(self, invoice, subDirectory, files=None):

        post = []
        for item in self.invoiceItems:
            post.append('{}={}'.format(item, invoice[item]))

        self.Page(
            resource='/cs/administrace/prijate-faktury/nova',
            subDirectory=subDirectory,
            action='insert',
            post=post,
            files=files
        )
