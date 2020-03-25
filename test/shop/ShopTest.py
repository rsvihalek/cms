import datetime

from test.phptest import PhpTest

class ShopTest(PhpTest):
    def __init__(self):
        super(ShopTest, self).__init__('shop')

        self._user =     'parental@shop.act'
        self._password = 'kukurice'

        self._contact = {
            'Email' :          '',
            'Phone' :          '',
            'FirstName' :      '',
            'LastName' :       '',
            'Company' :        '',
            'Street' :         '',
            'City' :           '',
            'Zip' :            '',
            'State' :          '',
            'Country' :        '',
            'RegistrationId' : '',
            'VatId' :          '',
        }

    def _Invoke(self, context):

        parentalKeyProductUuid =           'C111B4F7AA9343429E5F7220CC63DBD7'
        parentalControl1MonthProductUuid = '8db4f56f92ed4b1a9cd426668cd42e8a'
        workstationKeyProductUuid =        '6ea884bebf5e4b69912dd642f4b58d66'

        sessionUuid = '32fcb30f78df4241b768f6507cd2db82'
        self.PrepareSessionUuid(sessionUuid)
        self.Page(
            resource='/cs/obchod',
            subDirectory='main'
        )

        # test cart item removal
        cartItemUuid='cbc1a74cf05c4749bab09b03799c6392'
        self.AddToCart(
            productUuid=workstationKeyProductUuid,
            quantity=3,
            cartItemUuid=cartItemUuid,
            subDirectory='cancel_tocart'
        )
        self.RemoveFromCart(
            cartItemUuid=cartItemUuid,
            subDirectory='cancel_cartremove'
        )

        self.AddToCart(
            productUuid=parentalKeyProductUuid,
            quantity=1,
            cartItemUuid='880ef8355c8d4914a53e1f0120e4b927',
            subDirectory='cancel_tocart2'
        )
        self.ApplyCoupon(
            discountCoupon='',
            subDirectory='cancel_invalidcoupon'
        )
        self.Account('account')

        # TODO: try different password
        confirmationUuid='579e8966b45d4a2f801891a154b3fede'
        post = [
            'user=' + self._user,
            'password=' + self._password,
            'password2=' + self._password
        ]
        self.PrepareUuids([
            confirmationUuid # confirmation
        ])
        self.Page(
            resource='/cs/obchod/2-ze-3-fakturacni-udaje',
            subDirectory='register',
            action='register',
            post=post
        )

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
            subDirectory='contact_form'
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
            subDirectory='contact_agree',
            terms=None
        )

        # test form without the first name
        self.Contact(
            subDirectory='contact_firstname'
        )

        # test form without the last name
        self._contact['FirstName'] = 'First'
        self.Contact(
            subDirectory='contact_lastname'
        )

        # test form without the street
        self._contact['LastName'] = 'Last'
        self.Contact(
            subDirectory='contact_street'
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
        self.Contact(
            subDirectory='contact'
        )

        self.Order(
            purchaseUuid='c61a2cb47b0348b89f639441df4d7a62',
            proformaUuid='add7bf73fc46499899a63b4368eef000',
            subDirectory='order'
        )

        # cancel the order from the home page
        self.Home()

        post = [
            'action=cancelorder',
            'purchase=c61a2cb47b0348b89f639441df4d7a62'
        ]
        self.Home('home_cancel', post)

        # test successfull ActivityMon Parental Control activation key purchase
        parentalKeyPurchaseUuid='ce1a12bfc5d1493eba29ebf5c6102024'
        dateTime = datetime.datetime(2019, 10, 18, 9, 31, 28)
        self.PurchaseActivationKey(
            subDirectoryPrefix='parentalkey',
            dateTime=dateTime,
            productUuid=parentalKeyProductUuid, # ActivityMon Parental Control
            quantity=1,
            customerNumber=10128,
            activationKeyHash=4572876256,
            cartItemUuid='8dd4531b98334a8ebe3b09b1db30de21', # generated
            purchaseUuid=parentalKeyPurchaseUuid,
            proformaUuid='847b6bdb402448929180e24ed4da99af', # generated
            invoiceUuid='f645891cb33a4ff6be738a39170c3c5d', # generated
            activationKeyUuid='84009cbc2f8640ba828d626771d81384', # generated
            activationUuid='609e8421078547ae8dfb62fe4ac2f5eb', # generated
        )

        # test successfull ActivityMon Parental Control 1 month subscription purchase
        dateTime = datetime.datetime(2019, 11, 8, 16, 0, 25)
        self.SetCurrentTime(dateTime)
        self.Login(self._user, self._password, 'parental1month_login')
        parentalControl1MonthPurchaseUuid='52f9aa66e339461e8aafb7dd4be8c281'
        parentalControl1MonthProformaUuid='3cf1af345a6b4880bdcaca39cc5b2bf3'
        parentalControl1MonthInvoiceUuid='92f00e587b5d41e985af7662fe4f97ea'
        self.AddToCart(
            productUuid=parentalControl1MonthProductUuid,
            cartItemUuid='d93da6b8be2b4d1f99a96516db2f77e9',
            subDirectory='parental1month_tocart'
        )
        self.Account('parental1month_account')
        self.Order(
            purchaseUuid=parentalControl1MonthPurchaseUuid,
            proformaUuid=parentalControl1MonthProformaUuid,
            subDirectory='parental1month_order'
        )
        self.Logout()

        self.LoginAsAdmin()

        self.PrepareUuids([
            parentalControl1MonthInvoiceUuid,   # invoice
            '0dbf0671407844769a958f1cff332c7d', # subscription
        ])
        self.MarkPurchaseAsPayed(parentalControl1MonthPurchaseUuid, 'admin_parental1month_payed')
        self.PrepareUuids([
            'ffe0e83600744aacacab8175b7d726ee', # activation
        ])
        self.ActivateSubscription(self._user, self._password, 'parental1month_activation')
        self.Logout()

        # test successfull ActivityMon Workstation activation key purchase
        workstationKeyPurchaseUuid='ba1f73f0c10d4cfca0dd40cf5a312c4c'
        dateTime = datetime.datetime(2019, 11, 9, 16, 0, 25)
        self.LoginAndPurchaseActivationKey(
            subDirectoryPrefix='workstationkey',
            dateTime=dateTime,
            productUuid=workstationKeyProductUuid, # ActivityMon Workstation
            quantity=6,
            customerNumber=10055,
            activationKeyHash=20615651532,
            cartItemUuid='93aa9e24539343fd9746cccdff278809', # generated
            purchaseUuid=workstationKeyPurchaseUuid,
            proformaUuid='a35e19c15b3341bca60b530cd3e321bc', # generated
            invoiceUuid='e7e8c2c0e5614e289ca0dd5d15853181', # generated
            activationKeyUuid='bf818a1208194675a9a5113adb397937', # generated
            activationUuid='ebc75cc059c349fb8255b9d47a3f685f', # generated
            discountCoupon='RTSOFTDISTRIBUTOR30'
        )

        # test successfull ActivityMon Server activation key purchase
        serverKeyPurchaseUuid='3f5ebd226efa40edbe3d6d0098c236b0'
        dateTime = datetime.datetime(2019, 11, 10, 11, 35, 14)
        self.LoginAndPurchaseActivationKey(
            subDirectoryPrefix='serverkey',
            dateTime=dateTime,
            productUuid='78a96eb6b1f14ef89fdf309b1c120011', # ActivityMon Server
            quantity=1,
            customerNumber=10002,
            activationKeyHash=4323565296,
            cartItemUuid='ef00b94a4d2c42aeb0872e99beb32922', # generated
            purchaseUuid=serverKeyPurchaseUuid,
            proformaUuid='0f0effc0d40d46cdb20369486f068620', # generated
            invoiceUuid='826d7540b6334d4cbf4a7bbef67eb9ba', # generated
            activationKeyUuid='b0a29b1cb38e45cdbfb27b6a9ee39f64', # generated
            activationUuid='024b90e5deda4d488e764dff977f2a13', # generated
        )

        # test successfull ActivityMon Terminal Server activation key purchase
        terminalKeyPurchaseUuid='a6fe7511c74f4c7f9fca732ff8c06b06'
        dateTime = datetime.datetime(2019, 11, 10, 19, 1, 2)
        self.LoginAndPurchaseActivationKey(
            subDirectoryPrefix='terminalkey',
            dateTime=dateTime,
            productUuid='e94f75db85d6482cb40e12a2c32e606f', # ActivityMon Terminal Server
            quantity=6,
            customerNumber=10006,
            activationKeyHash=17305808704,
            cartItemUuid='db28caec5a78475a97de0ae7c95ffc38', # generated
            purchaseUuid=terminalKeyPurchaseUuid,
            proformaUuid='d678825957bd413084741f0c21a9146e', # generated
            invoiceUuid='b2da7ad3668f4c7c82171bb696942936', # generated
            activationKeyUuid='00f181d680604e7eaab77e946fac7e8a', # generated
            activationUuid='776905a3dde94ca6b6f6b6435a1b8f20', # generated
        )

        # perform final cleanup, remove testing purchases
        self.LoginAsAdmin()
        self.MarkPurchaseAsTest('c61a2cb47b0348b89f639441df4d7a62', 'admin_cancel_marktest')
        self.MarkPurchaseAsTest(parentalKeyPurchaseUuid, 'admin_parentalkey_marktest')
        self.MarkPurchaseAsTest(parentalControl1MonthPurchaseUuid, 'admin_parental1month_marktest')
        self.MarkPurchaseAsTest(workstationKeyPurchaseUuid, 'admin_workstationkey_marktest')
        self.MarkPurchaseAsTest(serverKeyPurchaseUuid, 'admin_serverkey_marktest')
        self.MarkPurchaseAsTest(terminalKeyPurchaseUuid, 'admin_terminalkey_marktest')
        self.DeleteTestPurchases()
        self.Logout('admin_logout')

    def LoginAndPurchaseActivationKey(self, subDirectoryPrefix, dateTime,
        productUuid, quantity,
        customerNumber, activationKeyHash,
        cartItemUuid, purchaseUuid, proformaUuid, invoiceUuid, activationKeyUuid, activationUuid,
        discountCoupon=None):

        self.Login(self._user, self._password, subDirectoryPrefix + '_login')

        self.PurchaseActivationKey(subDirectoryPrefix, dateTime,
            productUuid, quantity,
            customerNumber, activationKeyHash,
            cartItemUuid, purchaseUuid, proformaUuid, invoiceUuid, activationKeyUuid, activationUuid,
            discountCoupon)

    def PurchaseActivationKey(self, subDirectoryPrefix, dateTime,
        productUuid, quantity,
        customerNumber, activationKeyHash,
        cartItemUuid, purchaseUuid, proformaUuid, invoiceUuid, activationKeyUuid, activationUuid,
        discountCoupon=None):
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

        self.Contact(subDirectoryPrefix + 'contact')

        self.Order(
            purchaseUuid=purchaseUuid,
            proformaUuid=proformaUuid,
            subDirectory=subDirectoryPrefix + 'order'
        )
        self.Logout()

        self.LoginAsAdmin()

        self.PrepareUuids([
            invoiceUuid,       # invoice
            activationKeyUuid, # activation key
        ])
        self.MarkPurchaseAsPayed(purchaseUuid, 'admin_{}payed'.format(subDirectoryPrefix))
        self.PrepareUuids([
            activationUuid, # activation
        ])
        self.ActivateKey(customerNumber, activationKeyHash, subDirectoryPrefix + 'activation')
        self.Logout()

    def AddToCart(self, productUuid, cartItemUuid, subDirectory, quantity=1):
        self.PrepareUuids([
            cartItemUuid, # cart item
        ])

        post = [
            'product=' + productUuid,
            'quantity=' + str(quantity)
        ]
        self.Page(
            resource='/cs/obchod/1-ze-3-nakupni-kosik',
            subDirectory=subDirectory,
            action='tocart',
            post=post
        )

    def RemoveFromCart(self, cartItemUuid, subDirectory):
        self.Page(
            resource='/cs/obchod/1-ze-3-nakupni-kosik/odstranit/' + cartItemUuid,
            subDirectory=subDirectory
        )
            
    def ApplyCoupon(self, discountCoupon, subDirectory, cartItemUuid=None):
        post = [
            'coupon=' + discountCoupon
        ]
        if cartItemUuid is not None:
            self.PrepareUuids([
                cartItemUuid, # cart item
            ])
        self.Page(
            resource='/cs/obchod/1-ze-3-nakupni-kosik',
            subDirectory=subDirectory,
            action='coupon',
            post=post
        )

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
            'registrationid=' + self._contact['RegistrationId'],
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

    def Order(self, purchaseUuid, proformaUuid, subDirectory):

        self.PrepareUuids([
            purchaseUuid, # purchase
            proformaUuid, # proforma invoice
        ])
        self.Page(
            resource='/cs/obchod/3-ze-3-objednavka',
            subDirectory=subDirectory
        )
