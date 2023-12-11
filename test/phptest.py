import os
from os import path
import datetime
import hashlib

import test.utils
from test.phptestrequest import PhpTestRequest

class PhpTest(object):
    def __init__(self, subDirectory):

        self.groupDefinition = {
            'name':       subDirectory,
            'hostpath':   'deploy/cms/sites/activitymon.com/www/',
            'datetime':   '2019-10-17 22:45:00',
            'host':       'www.activitymon.com',
            'remoteaddr': '1.2.3.4',
            #'authuser': 'keygen',
        }

        self.productUuid = {
            'parentalkey':    'C111B4F7AA9343429E5F7220CC63DBD7',
            'parental1month': '8db4f56f92ed4b1a9cd426668cd42e8a',
            'workstationkey': '6ea884bebf5e4b69912dd642f4b58d66'
        }

        self.sessionUuid = None
        self.sessionUuidAfterTest = None
        self.uuids = None

    def Invoke(self, context):

        self.context = context

        name = self.groupDefinition['name']
        undoDbSql = 'test/{}/undo-test-db.sql'.format(name)
        scriptExists = path.exists(undoDbSql)
        if scriptExists:
            print("Preparing testing database...")
            test.utils.ExecuteSqlScript(context.dbConnectionInfo, 'test', undoDbSql)

        self._Invoke(context)

        if scriptExists:
            print("Cleaning testing database...")
            test.utils.ExecuteSqlScript(context.dbConnectionInfo, 'test', undoDbSql)

    def _Invoke(self, context):

        # inherited classes have to implement this method
        assert False

    def _ApplyDefinition(self, destination, source):
        for name in source.keys():
            destination[name] = source[name]

    def InvokePhpTest(self, testDefinition):

        # create the test definition as the merge from global context, group test definition and finally the test one
        definition = {}
        self._ApplyDefinition(definition, self.context.definition)
        self._ApplyDefinition(definition, self.groupDefinition)
        self._ApplyDefinition(definition, testDefinition)

        # set session cookie into the test definition
        if self.sessionUuid is not None:
            if 'cookies' in definition:
                definition['cookies'].append('session=' + self.sessionUuid)
            else:
                definition['cookies'] = ['session=' + self.sessionUuid]

        directory = 'test/{}/{}'.format(definition['name'], definition['directory'])
        scriptPath = definition['script'] if 'script' in definition else definition['uri']
        method = definition['method']
        scheme = definition['scheme']
        queryString = definition['get'] if 'get' in definition else []
        postData = definition['post'] if 'post' in definition else []
        files = definition['files'] if 'files' in definition else []
        cookies = definition['cookies'] if 'cookies' in definition else []
        uuids = [] if self.uuids is None else self.uuids
        outputExtension = definition['extension'] if 'extension' in definition else 'htm'
        authUser = definition['authuser'] if 'authuser' in definition else None
        userAgent = definition['useragent'] if 'useragent' in definition else None
        host = definition['host']
        referer = definition['referer'] if 'referer' in definition else None
        remoteAddr = definition['remoteaddr']
        validateRequest = definition['reqvalidation']
        validateResponseXml = definition['xmlvalidation']

        self.context.testCount += 1

        if 'additional' in definition:
            testName = '{}. {} ({})'.format(self.context.testCount, directory, definition['additional'])
        else:
            testName = '{}. {}'.format(self.context.testCount, directory)

        print('{}: '.format(testName), end='')
        #print(colored(self.name, 'yellow'))

        # create test object
        test = PhpTestRequest(
            self.context, directory,
            basePath=definition['hostpath'],
            method=method,
            scheme=scheme,
            requestUri=definition['uri'],
            scriptPath=scriptPath,
            queryString=queryString,
            postData=postData,
            files=files,
            cookies=cookies,
            uuids=uuids,
            outputExtension=outputExtension,
            dateTime=definition['datetime'],
            authUser=authUser,
            userAgent=userAgent,
            host=host,
            referer=referer,
            remoteAddr=remoteAddr,
            validateRequest=validateRequest,
            validateResponseXml=validateResponseXml
        )
        # TODO: the rest of method should be probably on the context
        test.Run()
        test.Validate()

        # show test result
        if test.succeeded:
            self.context.successCount += 1
            print('success')
        else:
            self.context.failureCount += 1
            self.context.failedTests.append(testName)
            print('failure')
            print('\n'.join(test.errorOutput))

        # test cleanup
        if self.sessionUuidAfterTest is not None:
            self.sessionUuid = self.sessionUuidAfterTest
            self.sessionUuidAfterTest = None
        self.uuids = None

    def PrepareUuids(self, uuids):
        if self.uuids is None:
            self.uuids = []
        self.uuids.extend(uuids)

    def PrepareSessionUuid(self, sessionUuid):
        self.sessionUuidAfterTest = sessionUuid
        self.PrepareUuids([sessionUuid])

    def SessionUuid(self, sessionUuid):
        self.sessionUuid = sessionUuid

    def SetCurrentTime(self, dateTime):
        self.groupDefinition['datetime'] = dateTime.strftime('%Y-%m-%d %H:%M:%S')

    def HostPath(self, hostPath):
        self.groupDefinition['hostpath'] = hostPath

    def Host(self, host):
        self.groupDefinition['host'] = host

    def SetRemoteAddr(self, remoteAddr):
        self.groupDefinition['remoteaddr'] = remoteAddr

    def Page(self, resource, subDirectory, action=None, get=None, post=None, files=None, method=None,
        scheme='https', referer=None, extension='htm'):

        definition = self.CreatePageDefinition(resource, subDirectory, action, get, post, files, method,
            scheme, referer, extension)
        self.InvokePhpTest(definition)

    def CreatePageDefinition(self, resource, subDirectory, action=None, get=None, post=None, files=None,
        method=None, scheme='https', referer=None, extension='htm'):

        testGet = []
        if get is not None:
            if not action is None:
                testGet.append('action=' + action)
                action = None
            testGet.extend(get)

        testPost = []
        if post is not None or action is not None:
            if action is not None:
                testPost.append('action=' + action)
                action = None
            if post is not None:
                testPost.extend(post)

            if method is None:
                method = 'POST'

        if method is None:
            method = 'GET'

        definition = {
            'directory': subDirectory,
            #'hostpath':  'deploy/cms/sites/activitymon.com/www/',
            'method':    method,
            'scheme':    scheme,
            'uri':       resource,
            'script':    'index.php',
            'extension': extension
        }
        if len(testGet) > 0:
            definition['get'] = testGet
        if len(testPost) > 0:
            definition['post'] = testPost
        if files is not None:
            definition['files'] = files
        if referer is not None:
            definition['referer'] = referer

        return definition

    def RobotsTxt(self, subDirectory='robots-txt'):
        self.Page(
            scheme='http',
            resource='/robots.txt',
            subDirectory=subDirectory,
            extension='txt'
        )

    def Home(self, subDirectory='home', post=None):
        self.Page(
            resource='/cs/uvod',
            subDirectory=subDirectory,
            post=post
        )

    def AccountSummary(self, subDirectory='account-summary', post=None):

        definition =  self.CreatePageDefinition(
            resource='/cs/ucet',
            subDirectory=subDirectory,
            post=post
        )
        definition['xmlvalidation'] = False

        self.InvokePhpTest(definition)

    def Login(self, user, password, subDirectory='login'):
        post = [
            'user=' + user,
            'password=' + password
        ]
        self.Page(
            resource='/cs/ucet/prihlaseni',
            subDirectory=subDirectory,
            action='login',
            post=post
        )

    def LoginAsAdmin(self, subDirectory='admin-login'):
        self.Login(
            user='info@activitymon.com',
            password='info@activitymon.com',
            subDirectory=subDirectory
        )

    def Logout(self, subDirectory='logout'):
        self.Page(
            resource='/cs/ucet/odhlasit',
            subDirectory=subDirectory
        )

    def ApiTest(self, action, subDirectory, definition, userAgent='ActivityMon'):
        definition['hostpath'] =  'deploy/cms/sites/activitymon.com/api/'
        definition['host'] =      'api.activitymon.com'
        definition['uri'] =       '/'
        definition['script'] =    'index.php'
        definition['extension'] = 'xml'
        definition['useragent'] = userAgent
        definition['directory'] = subDirectory

        get = [ 'action=' + action ]
        if 'get' in definition:
            get.extend(definition['get'])
        definition['get'] = get

        self.InvokePhpTest(definition)

    def ActivateKey(self, activationUuid, customerNumber, activationKeyHash, subDirectory):

        definition = {
            'get':      [
                'type=key',
                'product=parental',
                'fp=77771a14206e37d1be2164018a92c86356eb2caf',
                'appver=2.0.0.0',
                'comp=WORKGROUP\\COMPUTER',
                'guid=32c64e33c2f04a0d86654ebf9921b28e',
                'user=COMPUTER\\User',
                'cn=' + str(customerNumber),
                'akh=' + str(activationKeyHash),
            ],
        }

        if not activationUuid is None:
            self.PrepareUuids([
                activationUuid, # activation
            ])
        self.ApiTest('activate', subDirectory, definition)

    def ActivateSubscription(self, user, password, product, subDirectory, guid='32c64e33c2f04a0d86654ebf9921b28e'):

        m = hashlib.md5()
        m.update(password.encode('utf-8'))
        passwordMd5 = m.hexdigest()

        definition = {
            'get':       [
                'type=subscription',
                'product=' + product,
                'fp=77771a14206e37d1be2164018a92c86356eb2caf',
                'appver=2.0.0.0',
                'comp=WORKGROUP\\COMPUTER',
                'guid=' + guid,
                'user=COMPUTER\\User',
                'login=' + user,
                'pswdmd5=' + passwordMd5,
            ],
        }
        self.ApiTest('activate', subDirectory, definition)

    def MarkPurchaseAsTest(self, purchaseUuid, subDirectory):
        post = [
            'purchase=' + purchaseUuid,
        ]
        self.Page(
            resource='/cs/ucetnictvi/objednavky',
            subDirectory=subDirectory,
            action='marktest',
            post=post
        )

    def MarkPurchaseAsPayed(self, purchaseUuid, subDirectory):
        post = [
            'purchase=' + purchaseUuid,
        ]
        self.Page(
            resource='/cs/ucetnictvi/objednavky',
            subDirectory=subDirectory,
            action='payed',
            post=post
        )

    def DeleteTestPurchases(self, subDirectory='orders-deletetests'):
        self.Page(
            resource='/cs/ucetnictvi/objednavky',
            subDirectory=subDirectory,
            action='deltests'
        )

    def Confirmation(self, confirmationUuid, subDirectory, post=None):
        self.Page(
            resource='/cs/potvrzeni/' + confirmationUuid,
            subDirectory=subDirectory,
            post=post
        )
        
    def Settings(self, subDirectory='settings', post=None):
        self.Page(
            resource='/cs/ucet/nastaveni',
            subDirectory=subDirectory,
            post=post
        )

    def AddToCart(self, productUuid, cartItemUuid, subDirectory, quantity=1, newCartUuid=None):
        uuids = []
        if newCartUuid is not None:
            uuids.append(newCartUuid)
        uuids.append(cartItemUuid)
        self.PrepareUuids(uuids)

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

    def DownloadInvoicePdf(self, invoiceUuid, subDirectory):
        self.Page(
            resource='/cs/ke-stazeni/faktura/' + invoiceUuid,
            subDirectory=subDirectory,
            extension='pdf'
        )

    def Accounting(self, subDirectory):
        self.Page(
            resource='/cs/ucetnictvi',
            subDirectory=subDirectory
        )
