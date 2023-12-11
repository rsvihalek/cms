from test.phptest import PhpTest
import datetime

class ApiTest(PhpTest):
    def __init__(self):
        super(ApiTest, self).__init__('api')

        self.groupDefinition['hostpath'] = 'deploy/cms/sites/activitymon.com/api/'
        self.groupDefinition['host'] = 'api.activitymon.com'
        self.groupDefinition['uri'] = '/'
        self.groupDefinition['script'] = 'index.php'

    def _Invoke(self, context):

        emptyDefinition = {}
        self.ApiTest(
            action='',
            subDirectory='hit-bot',
            definition=emptyDefinition,
            userAgent='SEMrushBot'
        )

        emptyDefinition = {}
        self.ApiTest(
            action='hacksite',
            subDirectory='hit-nonbot',
            definition=emptyDefinition,
            userAgent='Mozilla/5.0 (Windows NT 6.1; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/69.0.3497.100 Safari/537.36'
        )

        self.RobotsTxt()
        
        self.Page(
            resource='/heureka.xml',
            subDirectory='heureka-xml',
            extension='xml'
        )

        post = [
            'msg=testing message',
        ]
        self.Page(
            resource='/error',
            subDirectory='error',
            post=post
        )

        self.PrepareUuids([
            'e8af243ef7c44fa9b19be7d3c58bf6b8', # activation
        ])
        self.ActivateTrial('activation-trial-first', 2019, 11, 8)

        # activations within the trial period are valid, original activation file has to be generated
        self.ActivateTrial('activation-trial-second', 2019, 11, 11)

        # activations after the trial period must be rejected
        self.SetRemoteAddr('0011:2233:4455:6677:8899:AABB:CCDD:EEFF')
        self.ActivateTrial('activation-trial-expired', 2019, 11, 18)

        # trial activation after 6 months must pass again
        self.PrepareUuids([
            '1c40e82227d24f4890170e6086ec946c', # activation
        ])
        self.ActivateTrial('activation-trial-6months', 2020, 5, 16)

        # activation of the unknown key has to be rejected
        self.ActivateKey(None, 1000, 45677, 'activation-key-unknown')

        # TODO: test activation of blacklisted activation key

        # TODO: test multiple activations scenarios

        keyActivationUuid = '835360a417324b2f9be40a77b304f36a'
        self.ActivateKey(keyActivationUuid, 10000, 7143100723, 'activation-key')

        self.Deactivate(keyActivationUuid, 'deactivate-key')

        self.PrepareUuids([
            '3f74f63233994173997f815747d9e15c', # activation
            '4dda80d8756c4e958a027d117557ed3b', # AES256 user key
            '1ac168c5fc23442e9b1f32a3aeab47fd',
        ])
        self.ActivateSubscription(
            user='info@activitymon.com',
            password='info@activitymon.com',
            product='cloud-parental',
            subDirectory='cloudparental_activation',
            guid='32c64e33-c2f0-4a0d-8665-4ebf9921b28e'
        )
        self.ActivateSubscription(
            user='info@activitymon.com',
            password='info@activitymon.com',
            product='cloud-parental',
            subDirectory='cloudparental_activation'
        )

        self.SetupResult('install', 'success', 'setup-install')
        self.SetupResult('uninstall', 'success', 'setup-uninstall',
            ureason='troubles', uemail='honza@troubles.cz', ucomment='je to parada!')

        self.Backend()

        self.Resources()

        self.Build()

    def Backend(self):
        # test no more activation key to update
        dateTime = datetime.datetime(2020, 4, 16)
        self.SetCurrentTime(dateTime)
        testBackend = {
            'directory':  'backend-end',
            'uri':        '/backend.php',
            'remoteaddr': '86.49.249.35', # TODO: move backend IP address to single location
            'get':        [
                'action=updatekeys',
            ],
            'extension': 'xml',
        }
        self.InvokePhpTest(testBackend)

        # test of activation keys update
        dateTime = datetime.datetime(2021, 4, 1)
        self.SetCurrentTime(dateTime)
        testBackend = {
            'directory':  'backend-updatekeys',
            'uri':        '/backend.php',
            'remoteaddr': '86.49.249.35',
            'get':        [
                'action=updatekeys',
            ],
            'extension': 'xml',
        }
        self.InvokePhpTest(testBackend)

    def Resources(self):

        # test resources queries
        resources = [
            'cloud-parental',
            'cloud-parental-moncore',

            'mssql32',
            'mssql64',
            'MsSql2012x86',
            'MsSql2012x64',
            #'MsSql2014x86',
            #'MsSql2014x64',
            'MsSql2019x64',
        ]
        for resource in resources:
            testResource = {
                'directory':     'resource-{}'.format(resource),
                'uri':           'resource.php',
                'get':           [
                    'res={}'.format(resource),
                ],
                'extension':     'xml',
                'reqvalidation': False
            }
            self.InvokePhpTest(testResource)

    def Build(self):
        self.Page(
            resource='/build',
            subDirectory='build180'
        )

        self.Page(
            resource='/build',
            subDirectory='build181'
        )

    def ActivateTrial(self, subDirectory, year=2019, month=11, day=8, hour=16, minute=0, second=25):
        dateTime = datetime.datetime(year, month, day, hour, minute, second)
        self.SetCurrentTime(dateTime)
        definition = {
            'get':       [
                'type=trial',
                'product=parental',
                'fp=77771a14206e37d1be2164018a92c86356eb2caf',
                'appver=2.0.0.0',
                'comp=WORKGROUP\\COMPUTER',
                'guid=32c64e33c2f04a0d86654ebf9921b28e',
                'user=COMPUTER\\User',
            ],
        }
        self.ApiTest('activate', subDirectory, definition)

    def Deactivate(self, activationUuid, subDirectory):
        definition = {
            'get':       [
                'act=' + activationUuid,
            ],
        }
        self.ApiTest('deactivate', subDirectory, definition)

    def SetupResult(self, operation, result, subDirectory, ureason='', uemail='',
        ucomment='', fingerPrint='77771a14206e37d1be2164018a92c86356eb2caf',
        installUuid='0f51b75fb4c94e9e95d9faf1f9d63e98', type='hidden', product='parental',
        os='win,x64,wrk,10,0,18363', version='2.1.0.172', language='cz',
        avast='0', avg='0', avira='0', bitd='0', cis='0', eset='0', nav='0',
        n360='0', ngc='0', nss='0', nis='0', sedpc='0', wdf='0'):
        definition = {
            'get':       [
                'res=' + result,
                'oper=' + operation,
                'product=' + product,
                'type=' + type,
                'appver=' + version,
                'os=' + os,
                'lang=' + language,
                'fp=' + fingerPrint,
                'guid=' + installUuid,
                'avast=' + avast,
                'avg=' + avg,
                'avira=' + avira,
                'bitd=' + bitd,
                'cis=' + cis,
                'eset=' + eset,
                'nav=' + nav,
                'n360=' + n360,
                'ngc=' + ngc,
                'nss=' + nss,
                'nis=' + nis,
                'wdf=' + wdf,
                'ureason=' + ureason,
                'uemail=' + uemail,
                'ucomment=' + ucomment,
            ],
        }
        self.ApiTest('setup', subDirectory, definition)
