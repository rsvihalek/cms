from test.phptest import PhpTest
import datetime

class AccountingTest(PhpTest):
    def __init__(self):
        super(AccountingTest, self).__init__('accounting')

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

        dateTime = datetime.datetime(2021, 2, 1, 16, 6, 51)
        self.SetCurrentTime(dateTime)

        sessionUuid = '5e0499094a4944cc8573effc5a16d145'
        self.PrepareSessionUuid(sessionUuid)
        self.LoginAsAdmin('login')

        # accounting
        self.Page(
            resource='/cs/ucetnictvi',
            subDirectory='accounting'
        )

        self.Page('cs/ucetnictvi/objednavky', 'orders')

        self.DownloadInvoicePdf(
            invoiceUuid='233C68A59ED4473BBAE3F861D5677505',
            subDirectory='orders_downloadpdf_pre'
        )

        post = [
            'purchase=48CF75E0DCAB474BBAC9F0324F210756',
        ]
        self.PrepareUuids([
            'e15050da62ed4760a493d8acd01e4cf2', # invoice file
        ])
        self.Page(
            resource='/cs/ucetnictvi/objednavky',
            subDirectory='orders-regeneratepdf',
            action='updatepdf',
            post=post
        )

        self.DownloadInvoicePdf(
            invoiceUuid='233C68A59ED4473BBAE3F861D5677505',
            subDirectory='orders_downloadpdf_invalid'
        )

        self.DownloadInvoicePdf(
            invoiceUuid='e15050da62ed4760a493d8acd01e4cf2',
            subDirectory='orders_downloadpdf_post'
        )

        self.coolPeopleInvoice()

        get = [
            'purchase=0A9A2754B5F711E992D6E353F5D54CFA',
        ]
        self.Page(
            resource='/cs/ucetnictvi/objednavky',
            subDirectory='orders-cancel',
            action='cancel',
            get=get
        )

        # danove priznani k prijmu
        self.FormRequests(
            formUuid='bedf420a7b5349e4ac6ad76c4c18246a',
            formUrl='priznani-k-prijmu-fyzickych-osob/2020',
            pdfUuid='52b2852194bc4eeaa0ac20f837572781',
            subDirectory='form-incomereport'
        )
        
        # prehled pro VZP
        self.FormRequests(
            formUuid='d6c9ae78c3c14417ae91e693df8c5b91',
            formUrl='prehled/zdravotni-pojisteni/2020',
            pdfUuid='2890b6dccd364890a0194729738e5dfd',
            subDirectory='form-healthreport'
        )

        # prehled pro socialku
        self.FormRequests(
            formUuid='114a5bb152624b84b3b00a3ec192a87e',
            formUrl='prehled/socialni-pojisteni/2020',
            pdfUuid='9d90b2e833ca4051acfc871d4b98389b',
            subDirectory='form-socialreport'
        )

        # rocni prehled pro socialku
        self.FormRequests(
            formUuid='f8f33b152e904be9be9ba3719c804472',
            formUrl='prehled/rocni/2020',
            pdfUuid='2ed04588d23d45c3a532d02a891a11c3',
            subDirectory='form-annualreport'
        )

        # souhrnne hlaseni - leden
        self.FormRequests(
            formUuid='1caf9557553640ac9a881c415c2ebe34',
            formUrl='souhrnne-hlaseni/2020-1',
            pdfUuid='af9d2bdd5c7349e68dbdb6dd0a8d9569',
            subDirectory='form-sumreport01'
        )

        # souhrnne hlaseni - unor
        self.FormRequests(
            formUuid='6a49736394784d319a679a95c108cc0f',
            formUrl='souhrnne-hlaseni/2020-2',
            pdfUuid='2e804c2b6bfa450198f7952a64d84243',
            subDirectory='form-sumreport02'
        )

        # souhrnne hlaseni - brezen
        self.FormRequests(
            formUuid='c7793a6b324b4a9f95c232cae02b4ead',
            formUrl='souhrnne-hlaseni/2020-3',
            pdfUuid='eee035b857d64c9ba389b9740b03c939',
            subDirectory='form-sumreport03'
        )

        # kontrolni hlaseni
        self.FormRequests(
            formUuid='d1aee4b248e64a4f82f5012c504fc420',
            formUrl='kontrolni-hlaseni/2020-i',
            pdfUuid='ad96aedd9cad488692b202e61eb28cb9',
            subDirectory='form-controlreport1'
        )

        # kontrolni hlaseni 2020-II (negative credit record amount)
        self.FormRequests(
            formUuid='8e4350335fee4051a53b28d6439ad028',
            formUrl='kontrolni-hlaseni/2020-ii',
            pdfUuid='1dc6345b49b44c75aeedd07e037f5204',
            subDirectory='form-controlreport2'
        )

        # priznani k DPH
        self.FormRequests(
            formUuid='1da4d9180cec41bf80542b21d60d4c71',
            formUrl='priznani-k-dph/2020-i',
            pdfUuid='226640679c224504a889d124c40761a6',
            subDirectory='form-vatreport'
        )

        # add file to kontrolni hlaseni 2020-I
        self.PrepareUuids([
            '71d38d5b3dc340dd996a40536314d118', # form file
        ])
        files = [
            'file1=prihlaseni.txt'
        ]
        self.Page(
            resource='/cs/ucetnictvi/kontrolni-hlaseni/2020-i',
            subDirectory='form-addfile',
            action='addfile',
            files=files
        )

        # remove added file
        post = [
            'uuid=71d38d5b3dc340dd996a40536314d118'
        ]
        self.Page(
            resource='/cs/ucetnictvi/formular/d1aee4b248e64a4f82f5012c504fc420',
            subDirectory='form_remfile',
            action='remfile',
            post=post
        )

        # save the form
        post = [
            'name=zpackane priznani',
            #'uuid=1da4d9180cec41bf80542b21d60d4c71'
        ]
        self.Page(
            resource='/cs/ucetnictvi/formular/1da4d9180cec41bf80542b21d60d4c71',
            subDirectory='form-save',
            action='save',
            post=post
        )

        # lets view accounting page
        self.Page(
            resource='/cs/ucetnictvi',
            subDirectory='accounting2'
        )

        # delete saved form
        post = [
            #'uuid=1da4d9180cec41bf80542b21d60d4c71'
        ]
        self.Page(
            resource='/cs/ucetnictvi/formular/1da4d9180cec41bf80542b21d60d4c71',
            subDirectory='form-deletesaved',
            action='delete',
            post=post
        )

        # lets view accounting page again
        self.Page(
            resource='/cs/ucetnictvi',
            subDirectory='accounting'
        )

        # saved kontrolni hlaseni 2020-I
        self.Page(
            resource='/cs/ucetnictvi/formular/672619df754a42858dd0537df6139e3b',
            subDirectory='form-savedconrep1'
        )

        # add file to saved kontrolni hlaseni 2020-I
        self.PrepareUuids([
            '7b3b8c89a04e415096eb8d4d33f41017', # form file
        ])
        files = [
            'file1=prihlaseni.txt'
        ]
        self.Page(
            resource='/cs/ucetnictvi/formular/672619df754a42858dd0537df6139e3b',
            subDirectory='form-addfilesaved',
            action='addfile',
            files=files
        )

        # download added file
        self.Page(
            resource='/cs/ucetnictvi/formular/soubor/7b3b8c89a04e415096eb8d4d33f41017',
            subDirectory='form-file',
            extension='txt'
        )

        # remove added file
        post = [
            'uuid=7b3b8c89a04e415096eb8d4d33f41017'
        ]
        self.Page(
            resource='/cs/ucetnictvi/formular/672619df754a42858dd0537df6139e3b',
            subDirectory='form_remfilesaved',
            action='remfile',
            post=post
        )

        # test form's user provided values
        post = [
            '47=1',
            '48=2.2',
            '59=3.33',
            '84=4.444',
            '85=6.6',
            '86=7.77',
            '87=8.888',
            '87a=9',
            '87b=10.1',
            '88=11.11',
            '89=12.122',
            '90=13',
        ]
        self.Page(
            resource='/cs/ucetnictvi/priznani-k-prijmu-fyzickych-osob/2020',
            subDirectory='form-incomeuser',
            action='newvalues',
            post=post
        )

        # received invoices
        self.Page(
            resource='/cs/ucetnictvi/faktury/prijate/2020-i',
            subDirectory='invoices-received'
        )

        # issued invoices
        self.Page(
            resource='/cs/ucetnictvi/faktury/vydane/2020-i',
            subDirectory='invoices-issued'
        )

        # proforma invoices
        self.Page(
            resource='/cs/ucetnictvi/faktury/proforma/2020-i',
            subDirectory='invoices-proforma'
        )

        # new invoice
        self.Page(
            resource='/cs/ucetnictvi/faktury/nova',
            subDirectory='invoice-new-form'
        )

        invoice = {}
        for item in self.invoiceItems:
            invoice[item] = ''
        invoice['type'] = '3'
        invoice['currency'] = '1'

        # test invalid accounted date of new received invoice        
        self.NewInvoice(
            invoice=invoice,
            subDirectory='invoice-new-invalidaccounted'
        )
        # TODO: test more invalid items
        # TODO: test no items

        self.Forms2022()
        self.Forms2021()
        self.Forms2020()

        self.Logout()
        self.SessionUuid(None)

        dateTime = datetime.datetime(2021, 2, 1, 18, 45, 4)
        self.SetCurrentTime(dateTime)
        sessionUuid = '30d67e1f68a64db1b60e4d58a3fc49b6'
        self.PrepareSessionUuid(sessionUuid)
        self.LoginAsAdmin('login2')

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

        self.PrepareUuids([
            'c66b9a964f7a4051bf07d1ed54dee5e3', # invoice
            '78436d31a463487aa7b45316112f2ecd', # invoice file
        ])
        files = [
            'file1=alza_cz.pdf'
        ]
        self.NewInvoice(
            invoice=invoice,
            subDirectory='invoice-new',
            files=files
        )

        self.Page(
            resource='/cs/ucetnictvi/faktury/prijate/2020-i',
            subDirectory='invoices-received2'
        )

        self.DownloadInvoicePdf(
            invoiceUuid='78436d31a463487aa7b45316112f2ecd',
            subDirectory='invoices-file'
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
        self.NewInvoice(
            invoice=invoice,
            subDirectory='invoice-new2',
            files=files
        )

        self.Page(
            resource='/cs/ucetnictvi/faktury/prijate/2020-i',
            subDirectory='invoices-received3'
        )

        self.Page('cs/ucetnictvi/bankovni-ucty', 'bank-accounts')

        self.Logout('logout2')

    def Forms2022(self):

        # test 2022 income form
        self.PrepareUuids([
            '71d38d5b3dc340de896a40536314d138', # form
        ])
        post = [
            '47=2460',
            '48=24000',
            '59=0',
            '84=0',
            '85=47800',
            '86=0',
            '87=0',
            '87a=0',
            '87b=0',
            '88=0',
            '89=0',
            '90=0',
        ]
        self.Page(
            resource='/cs/ucetnictvi/priznani-k-prijmu-fyzickych-osob/2022',
            subDirectory='form-income2022',
            action='newvalues',
            post=post
        )

        # prehled pro socialku
        self.PrepareUuids([
            '72e38d5b3dc340de896a40536325d568', # form
        ])
        post = [
            '36=0',
        ]
        self.Page(
            resource='/cs/ucetnictvi/prehled/socialni-pojisteni/2022',
            subDirectory='form-socialreport2022',
            action='newvalues',
            post=post
        )

        # prehled pro VZP
        self.PrepareUuids([
            '72e38d5b3dc340de896a40536314d348', # form
        ])
        post = [
            '41=0',
        ]
        self.Page(
            resource='/cs/ucetnictvi/prehled/zdravotni-pojisteni/2022',
            subDirectory='form-healthreport2022',
            action='newvalues',
            post=post
        )

    def Forms2021(self):

        # test 2021 income form
        self.PrepareUuids([
            '71d38d5b3dc340de896a40536314d118', # form
        ])
        post = [
            '47=2460',
            '48=24000',
            '59=0',
            '84=0',
            '85=47800',
            '86=0',
            '87=0',
            '87a=0',
            '87b=0',
            '88=0',
            '89=0',
            '90=0',
        ]
        self.Page(
            resource='/cs/ucetnictvi/priznani-k-prijmu-fyzickych-osob/2021',
            subDirectory='form-income2021',
            action='newvalues',
            post=post
        )

        # prehled pro socialku
        self.PrepareUuids([
            '72e38d5b3dc340de896a40536325d118', # form
        ])
        post = [
            '36=0',
        ]
        self.Page(
            resource='/cs/ucetnictvi/prehled/socialni-pojisteni/2021',
            subDirectory='form-socialreport2021',
            action='newvalues',
            post=post
        )

        # prehled pro VZP 2021
        self.PrepareUuids([
            '72e38d5b3dc340de896a40536314d118', # form
        ])
        post = [
            '41=0',
        ]
        self.Page(
            resource='/cs/ucetnictvi/prehled/zdravotni-pojisteni/2021',
            subDirectory='form-healthreport2021',
            action='newvalues',
            post=post
        )

    def Forms2020(self):

        # test 2020 income form
        post = [
            '47=2460',
            '48=24000',
            '59=0',
            '84=0',
            '85=47800',
            '86=0',
            '87=0',
            '87a=0',
            '87b=0',
            '88=0',
            '89=0',
            '90=0',
        ]
        self.Page(
            resource='/cs/ucetnictvi/priznani-k-prijmu-fyzickych-osob/2020',
            subDirectory='form-income2020',
            action='newvalues',
            post=post
        )

        # prehled pro socialku
        post = [
            '36=68979',
        ]
        self.Page(
            resource='/cs/ucetnictvi/prehled/socialni-pojisteni/2020',
            subDirectory='form-socialreport2020',
            action='newvalues',
            post=post
        )

        # prehled pro VZP 2020
        post = [
            '41=37683',
        ]
        self.Page(
            resource='/cs/ucetnictvi/prehled/zdravotni-pojisteni/2020',
            subDirectory='form-healthreport2020',
            action='newvalues',
            post=post
        )

    def FormRequests(self, formUuid, formUrl, pdfUuid, subDirectory):
        self.PrepareUuids([
            formUuid, # form
        ])
        self.Page(
            resource='/cs/ucetnictvi/' + formUrl,
            subDirectory=subDirectory
        )
        self.Page(
            resource='/cs/ucetnictvi/' + formUrl,
            subDirectory=subDirectory
        )

        self.PrepareUuids([
            pdfUuid, # PDF file
        ])
        self.Page(
            resource='/cs/ucetnictvi/formular/pdf/' + formUuid,
            subDirectory=subDirectory + '-pdf',
            extension='pdf'
        )
        self.Page(
            resource='/cs/ucetnictvi/formular/pdf/' + formUuid,
            subDirectory=subDirectory + '-pdf',
            extension='pdf'
        )

    def NewInvoice(self, invoice, subDirectory, files=None):

        post = []
        for item in self.invoiceItems:
            post.append('{}={}'.format(item, invoice[item]))

        self.Page(
            resource='/cs/ucetnictvi/faktury/nova',
            subDirectory=subDirectory,
            action='insert',
            post=post,
            files=files
        )

    def coolPeopleInvoice(self):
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
            resource='/cs/ucetnictvi/objednavky',
            subDirectory='orders-coolpeople',
            action='purchase',
            post=post
        )

        self.MarkPurchaseAsPayed(
            purchaseUuid='ac4eb8cc68ad44e186b6b9992570ea22',
            subDirectory='orders-coolpeoplepayed'
        )
        self.MarkPurchaseAsTest(
            purchaseUuid='ac4eb8cc68ad44e186b6b9992570ea22',
            subDirectory='orders-coolpeoplemarktest'
        )
        self.DeleteTestPurchases()

    def cplJobsInvoice(self):
        self.PrepareUuids([
            'ac4eb8cc68ad44e186b6b9992570ea22', # purchase
            'a5a89e4f84594aabbbf7c5193f696582', # invoice
            '9ad0493e625348e3821f0c8f465483d1', # invoice file
        ])
        post = [
            'quantity=20',
            'customer=69c163d82af211eda2610242ac120002',
        ]
        self.Page(
            resource='/cs/ucetnictvi/objednavky',
            subDirectory='orders-cpljobs',
            action='purchase',
            post=post
        )

        self.MarkPurchaseAsPayed(
            purchaseUuid='ac4eb8cc68ad44e186b6b9992570ea22',
            subDirectory='orders-cpljobspayed'
        )
        self.MarkPurchaseAsTest(
            purchaseUuid='ac4eb8cc68ad44e186b6b9992570ea22',
            subDirectory='orders-cpljobsmarktest'
        )
        self.DeleteTestPurchases()
