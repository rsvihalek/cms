from test.phptest import PhpTest

class AdminTest(PhpTest):
    def __init__(self):
        super(AdminTest, self).__init__('admin')

        self.invoiceItems = [
            'id',
            'varsym',
            'issuer',
            'receiver',
            'issuedate',
            'vatdate',
            'duedate'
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
            resource='/cs/administrace/objednavky',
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

        # test invalid id of new received invoice
        invoice = {}
        for item in self.invoiceItems:
            invoice[item] = ''
        self.NewReceivedInvoice(
            invoice=invoice,
            subDirectory='received_invalidid'
        )

        # test invalid VAT date of new received invoice        
        invoice['id'] = '2200003486'
        self.NewReceivedInvoice(
            invoice=invoice,
            subDirectory='received_invalidvatdate'
        )
        # TODO: test more invalid items
        # TODO: test no items

        invoice['issuer'] = '7d2c50463e8348b0b65fb8910a58c80d'
        invoice['receiver'] = 'b6d7bc6fcead4b4b8d0780c1b2200dc6'
        invoice['vatdate'] = '2020-01-01'

        invoice['label1'] =    'WD My Cloud'
        invoice['quantity1'] = '1'
        invoice['price1'] =    ''
        invoice['vat1'] =      ''
        invoice['pricevat1'] = '13990'

        invoice['label2'] =    'Pinnacle Studio'
        invoice['quantity2'] = '1'
        invoice['price2'] =    '1817.36'
        invoice['vat2'] =      '0.21'
        invoice['pricevat2'] = ''

        self.PrepareUuids([
            'c66b9a964f7a4051bf07d1ed54dee5e3', # invoice
            '4046049f28c94d428cf27cc607e9e9ae', # named file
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
