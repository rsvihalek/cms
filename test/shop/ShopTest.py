import datetime

from test.phptest import PhpTest

class ShopTest(PhpTest):
    def __init__(self):
        super(ShopTest, self).__init__('shop')

        self._contact = {
            'Email' :     '',
            'Phone' :     '',
            'FirstName' : '',
            'LastName' :  '',
            'Company' :   '',
            'Street' :    '',
            'City' :      '',
            'Zip' :       '',
            'State' :     '',
            'Country' :   '',
            'TaxId' :     '',
            'VatId' :     '',
        }

    def _Invoke(self, context):

        self._user =     'parental@shop.act'
        self._password = 'kukurice'

        dateTime = datetime.datetime(2021, 2, 11, 16, 6, 51)
        self.SetCurrentTime(dateTime)

        sessionUuid = '32fcb30f78df4241b768f6507cd2db82'
        self.PrepareSessionUuid(sessionUuid)
        self.Page(
            resource='/cs/obchod',
            subDirectory='main'
        )

        self.AddToCart(
            productUuid=self.productUuid['parentalkey'],
            quantity=1,
            newCartUuid='715ec9d8f6b14378b04bfc06e1858d5e',
            cartItemUuid='880ef8355c8d4914a53e1f0120e4b927',
            subDirectory='cancel-tocart'
        )
        self.Account('account')

        # TODO: try already existing account
        # TODO: try different password

        # try to register with empty e-mail
        post = [
            'user=',
            'password=' + self._password,
            'password2=' + self._password
        ]
        self.Page(
            resource='/cs/obchod/2-ze-3-fakturacni-udaje',
            subDirectory='register_emailempty',
            action='register',
            post=post
        )

        # register user
        confirmationUuid='579e8966b45d4a2f801891a154b3fede'
        post = [
            'user=' + self._user,
            'password=' + self._password,
            'password2=' + self._password
        ]
        self.PrepareUuids([
            '331d40cb1f0b4383aca5abd6918fa79c', # cart
            '3c928f1551fc431fbcd814b3aaf7aab4', # cart item
            confirmationUuid # confirmation
        ])
        self.Page(
            resource='/cs/obchod/2-ze-3-fakturacni-udaje',
            subDirectory='register',
            action='register',
            post=post
        )
        self.SessionUuid(None)

        self.PrepareSessionUuid('8f07ab728b0049f9aa62962d06b33703')
        self.Confirmation(
            confirmationUuid=confirmationUuid,
            subDirectory='confirmation'
        )
        #testConfirmation = {
        #    'directory': 'confirmation',
        #    'uri':       'confirmation.php',
        #    'get':       [
        #        'guid=579e8966b45d4a2f801891a154b3fede',
        #        'session=32fcb30f78df4241b768f6507cd2db82',
        #    ],
        #}
        #self.InvokePhpTest(testConfirmation)

        self.Page(
            resource='/cs/obchod/2-ze-3-fakturacni-udaje',
            subDirectory='contact-form'
        )

        self.Page(
            resource='/cs/obchod/obchodni-podminky',
            subDirectory='terms'
        )

        # test form without the e-mail address
        # TODO: enable this when empty e-mail address will be handled by the script
        #self.Contact(
        #    subDirectory='contact_email'
        #)
        self._contact['Email'] = 'invoice@shop.act'

        # test form without agreement
        self.Contact(
            subDirectory='contact-agree',
            terms=None
        )

        # test form without the first name
        self.Contact(
            subDirectory='contact-firstname'
        )

        # test form without the last name
        self._contact['FirstName'] = 'First'
        self.Contact(
            subDirectory='contact-lastname'
        )

        # test form without the street
        self._contact['LastName'] = 'Last'
        self.Contact(
            subDirectory='contact-street'
        )

        # test form without the city
        self._contact['Street'] = 'Street 35'
        self.Contact(
            subDirectory='contact_city'
        )

        # test form without the ZIP code
        self._contact['City'] = 'City'
        self.Contact(
            subDirectory='contact_zip'
        )

        # test form without the country
        self._contact['Zip'] = '123 00'
        self.Contact(
            subDirectory='contact_country'
        )

        self._contact['Phone'] = '602123456'
        self._contact['Country'] = 'Ceska Republika'
        self.PrepareUuids([
            '331d40cb1f0b4383aca5abd6918fa79c', # subject
            '3c928f1551fc431fbcd814b3aaf7aab4' # subject billing
        ])
        self.Contact(
            subDirectory='contact'
        )

        proformaPdfUuid = '3bb0fefdde92498a83cdb75e7f36a23d'
        self.Order(
            purchaseUuid='c61a2cb47b0348b89f639441df4d7a62',
            proformaUuid='add7bf73fc46499899a63b4368eef000',
            proformaPdfUuid=proformaPdfUuid,
            subDirectory='order'
        )

        self.AccountSummary()

        # download proforma invoice
        self.Page(
            resource='/cs/ke-stazeni/faktura/' + proformaPdfUuid,
            subDirectory='proforma-download',
            extension='pdf'
        )

        # cancel the order from the home page
        post = [
            'action=cancelorder',
            'purchase=c61a2cb47b0348b89f639441df4d7a62'
        ]
        self.AccountSummary('account-summary-cancel', post)

        # test successfull ActivityMon Parental Control activation key purchase
        parentalKeyPurchaseUuid='ce1a12bfc5d1493eba29ebf5c6102024'
        dateTime = datetime.datetime(2021, 2, 11, 16, 9, 51)
        self.PurchaseActivationKey(
            subDirectoryPrefix='parentalkey',
            dateTime=dateTime,
            productUuid=self.productUuid['parentalkey'], # ActivityMon Parental Control
            quantity=1,
            customerNumber=10131,
            activationKeyHash=21529209867,
            cartItemUuid='8dd4531b98334a8ebe3b09b1db30de21', # generated
            purchaseUuid=parentalKeyPurchaseUuid,
            proformaUuid='847b6bdb402448929180e24ed4da99af', # generated
            proformaPdfUuid='538b9936c4974d66b6690c796de3413b',
            invoiceUuid='f645891cb33a4ff6be738a39170c3c5d', # generated
            invoicePdfUuid='929961b7d1b446e1a7e1c994910d3c9e',
            activationKeyUuid='84009cbc2f8640ba828d626771d81384', # generated
            activationUuid='609e8421078547ae8dfb62fe4ac2f5eb', # generated
        )

        # test successfull ActivityMon Parental Control 1 month subscription purchase
        dateTime = datetime.datetime(2021, 2, 11, 16, 26, 14)
        self.SetCurrentTime(dateTime)
        self.Login(self._user, self._password, 'parental1month_login')
        parentalControl1MonthPurchaseUuid='52f9aa66e339461e8aafb7dd4be8c281'
        parentalControl1MonthProformaUuid='3cf1af345a6b4880bdcaca39cc5b2bf3'
        parentalControl1MonthInvoiceUuid='92f00e587b5d41e985af7662fe4f97ea'
        self.AddToCart(
            productUuid=self.productUuid['parental1month'],
            cartItemUuid='d93da6b8be2b4d1f99a96516db2f77e9',
            subDirectory='parental1month_tocart'
        )
        self.Account('parental1month_account')
        self.Order(
            purchaseUuid=parentalControl1MonthPurchaseUuid,
            proformaUuid=parentalControl1MonthProformaUuid,
            proformaPdfUuid='2308e748962c4219950579a34c8309d7',
            subDirectory='parental1month_order'
        )
        self.Logout()

        self.LoginAsAdmin()

        self.PrepareUuids([
            parentalControl1MonthInvoiceUuid,   # invoice
            'd7f6702579e0425ba6a3e34c194033b3', # invoice PDF file
            '0dbf0671407844769a958f1cff332c7d', # subscription
        ])
        self.MarkPurchaseAsPayed(parentalControl1MonthPurchaseUuid, 'admin-parental1month-payed')
        self.Logout()

        self.PrepareUuids([
            'ffe0e83600744aacacab8175b7d726ee', # activation
        ])
        self.ActivateSubscription(self._user, self._password, 'parental', 'parental1month_activation')
        self.ActivateSubscription(self._user, self._password, 'parental', 'parental1month_activation')

        # test subscription activation after its expiration
        # script should return 404 status code
        dateTime = datetime.datetime(2021, 4, 11, 16, 6, 52)
        self.SetCurrentTime(dateTime)
        self.ActivateSubscription(self._user, self._password, 'parental', 'parental1month-expired')

        # test successfull ActivityMon Workstation activation key purchase
        workstationKeyPurchaseUuid='ba1f73f0c10d4cfca0dd40cf5a312c4c'
        dateTime = datetime.datetime(2021, 2, 11, 17, 1, 3)
        self.LoginAndPurchaseActivationKey(
            subDirectoryPrefix='workstationkey',
            dateTime=dateTime,
            productUuid=self.productUuid['workstationkey'], # ActivityMon Workstation
            quantity=6,
            customerNumber=10055,
            activationKeyHash=14065794803,
            cartItemUuid='93aa9e24539343fd9746cccdff278809', # generated
            purchaseUuid=workstationKeyPurchaseUuid,
            proformaUuid='a35e19c15b3341bca60b530cd3e321bc', # generated
            proformaPdfUuid='91ece4e6004046bcbaa9056882ff9130',
            invoiceUuid='e7e8c2c0e5614e289ca0dd5d15853181', # generated
            invoicePdfUuid='4451b31c103a4ef0a946e49b851624f7',
            activationKeyUuid='bf818a1208194675a9a5113adb397937', # generated
            activationUuid='ebc75cc059c349fb8255b9d47a3f685f', # generated
            discountCoupon='RTSOFTDISTRIBUTOR30'
        )

        # test successfull ActivityMon Server activation key purchase
        self._contact['VatId'] = 'SK2020171967'
        serverKeyPurchaseUuid='3f5ebd226efa40edbe3d6d0098c236b0'
        dateTime = datetime.datetime(2021, 2, 11, 17, 28, 43)
        self.LoginAndPurchaseActivationKey(
            subDirectoryPrefix='serverkey',
            dateTime=dateTime,
            productUuid='78a96eb6b1f14ef89fdf309b1c120011', # ActivityMon Server
            quantity=1,
            customerNumber=10134,
            activationKeyHash=1928059812,
            cartItemUuid='ef00b94a4d2c42aeb0872e99beb32922', # generated
            purchaseUuid=serverKeyPurchaseUuid,
            proformaUuid='0f0effc0d40d46cdb20369486f068620', # generated
            proformaPdfUuid='fdabfd0f2d214af3845398997273792f',
            invoiceUuid='826d7540b6334d4cbf4a7bbef67eb9ba', # generated
            invoicePdfUuid='00e06d01365c4472994d79a306d2a0aa',
            activationKeyUuid='b0a29b1cb38e45cdbfb27b6a9ee39f64', # generated
            activationUuid='024b90e5deda4d488e764dff977f2a13', # generated
            subjectUuid='9972483edd6a428ea2b5af3673451345' # generated
        )
        self._contact['VatId'] = ''

        self._user =     'obchod@sofe.cz'
        self._password = 'info@activitymon.com'

        # test successfull ActivityMon Terminal Server activation key purchase
        terminalKeyPurchaseUuid='a6fe7511c74f4c7f9fca732ff8c06b06'
        dateTime = datetime.datetime(2021, 2, 11, 17, 47, 27)
        self.LoginAndPurchaseActivationKey(
            subDirectoryPrefix='terminalkey',
            dateTime=dateTime,
            productUuid='e94f75db85d6482cb40e12a2c32e606f', # ActivityMon Terminal Server
            quantity=4,
            customerNumber=10136,
            activationKeyHash=29306042451,
            cartItemUuid='db28caec5a78475a97de0ae7c95ffc38', # generated
            purchaseUuid=terminalKeyPurchaseUuid,
            proformaUuid='d678825957bd413084741f0c21a9146e', # generated
            proformaPdfUuid='b5c0fea9a048432db6342504944358f4',
            invoiceUuid='b2da7ad3668f4c7c82171bb696942936', # generated
            invoicePdfUuid='b45b3541da3e42aeaf37739f5dca3565',
            activationKeyUuid='00f181d680604e7eaab77e946fac7e8a', # generated
            activationUuid='776905a3dde94ca6b6f6b6435a1b8f20', # generated
            discountCoupon='SOFECZDISTRIBUTOR30',
            subjectUuid='795d951ad11b4b8cbbee26a39c42953e'
        )

        # perform final cleanup, remove testing purchases
        self.LoginAsAdmin()
        self.MarkPurchaseAsTest('c61a2cb47b0348b89f639441df4d7a62', 'admin-cancel-marktest')
        self.MarkPurchaseAsTest(parentalKeyPurchaseUuid, 'admin-parentalkey-marktest')
        self.MarkPurchaseAsTest(parentalControl1MonthPurchaseUuid, 'admin-parental1month-marktest')
        self.MarkPurchaseAsTest(workstationKeyPurchaseUuid, 'admin-workstationkey-marktest')
        self.MarkPurchaseAsTest(serverKeyPurchaseUuid, 'admin-serverkey-marktest')
        self.MarkPurchaseAsTest(terminalKeyPurchaseUuid, 'admin-terminalkey-marktest')
        self.DeleteTestPurchases()
        self.Logout('admin_logout')

    def LoginAndPurchaseActivationKey(self, subDirectoryPrefix, dateTime,
        productUuid, quantity,
        customerNumber, activationKeyHash,
        cartItemUuid, purchaseUuid,
        proformaUuid, proformaPdfUuid, invoiceUuid, invoicePdfUuid,
        activationKeyUuid, activationUuid, discountCoupon=None, subjectUuid=None):

        self.SetCurrentTime(dateTime)

        self.Login(self._user, self._password, subDirectoryPrefix + '_login')

        self.PurchaseActivationKey(subDirectoryPrefix, dateTime,
            productUuid, quantity,
            customerNumber, activationKeyHash,
            cartItemUuid, purchaseUuid, proformaUuid, proformaPdfUuid, invoiceUuid, invoicePdfUuid,
            activationKeyUuid, activationUuid,
            discountCoupon, subjectUuid)

    def PurchaseActivationKey(self, subDirectoryPrefix, dateTime,
        productUuid, quantity,
        customerNumber, activationKeyHash,
        cartItemUuid, purchaseUuid,
        proformaUuid, proformaPdfUuid, invoiceUuid, invoicePdfUuid,
        activationKeyUuid, activationUuid, discountCoupon=None, subjectUuid=None):
        subDirectory = subDirectoryPrefix
        subDirectoryPrefix += '_'

        self.SetCurrentTime(dateTime)

        self.AddToCart(
            productUuid=productUuid,
            cartItemUuid=cartItemUuid,
            quantity=quantity,
            subDirectory=subDirectoryPrefix + 'tocart'
        )

        # apply discount coupon if specified
        if discountCoupon is not None:
            self.ApplyCoupon(
                discountCoupon=discountCoupon,
                subDirectory=subDirectoryPrefix + 'coupon',
                cartItemUuid='e5662ada550c4c0dbdea3d4081b01ad7'
            )

        self.Account(subDirectoryPrefix + 'account')

        if subjectUuid is not None:
            self.PrepareUuids([
                subjectUuid, # subject
                subjectUuid, # subject billing
            ])
        self.Contact(subDirectoryPrefix + 'contact')

        self.Order(
            purchaseUuid=purchaseUuid,
            proformaUuid=proformaUuid,
            proformaPdfUuid=proformaPdfUuid,
            subDirectory=subDirectoryPrefix + 'order'
        )
        self.Logout()

        self.LoginAsAdmin()

        self.PrepareUuids([
            invoiceUuid,       # invoice
            invoicePdfUuid,    # invoice PDF file
            activationKeyUuid, # activation key
        ])
        self.MarkPurchaseAsPayed(purchaseUuid, 'admin-{}-payed'.format(subDirectory))
        self.ActivateKey(activationUuid, customerNumber, activationKeyHash, subDirectoryPrefix + 'activation')
        self.Logout()

    def Account(self, subDirectory):
        self.Page(
            resource='/cs/obchod/2-ze-3-fakturacni-udaje',
            subDirectory=subDirectory
        )

    def Contact(self, subDirectory, terms='agree'):

        post = [
            'email=' + self._contact['Email'],
            'phone=' + self._contact['Phone'],
            'firstname=' + self._contact['FirstName'],
            'lastname=' + self._contact['LastName'],
            'company=' + self._contact['Company'],
            'street=' + self._contact['Street'],
            'city=' + self._contact['City'],
            'zip=' + self._contact['Zip'],
            'state=' + self._contact['State'],
            'country=' + self._contact['Country'],
            'taxid=' + self._contact['TaxId'],
            'vatid=' + self._contact['VatId']
        ]
        if terms is not None:
            post.append('terms=' + terms)

        self.Page(
            resource='/cs/obchod/2-ze-3-fakturacni-udaje',
            subDirectory=subDirectory,
            action='contact',
            post=post
        )

    def Order(self, purchaseUuid, proformaUuid, proformaPdfUuid, subDirectory):

        self.PrepareUuids([
            purchaseUuid, # purchase
            proformaUuid, # proforma invoice
            proformaPdfUuid, # proforma PDF file
        ])
        self.Page(
            resource='/cs/obchod/3-ze-3-objednavka',
            subDirectory=subDirectory
        )
