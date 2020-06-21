from test.phptest import PhpTest
import datetime

class UpdateTest(PhpTest):
    def __init__(self):
        super(UpdateTest, self).__init__('update')

        self.groupDefinition['host'] =     'update.activitymon.com'
        self.groupDefinition['hostpath'] = 'deploy/update/'
        
    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 6, 21)
        self.SetCurrentTime(dateTime)

        requests = [
            ['parental',   'cz', 'win,x64,wrk,6,1,7601'],
            ['parental',   'en', 'win,x64,wrk,6,1,7601'],
            ['commercial', 'cz', 'win,x64,wrk,6,1,7601'],
            ['commercial', 'en', 'win,x64,wrk,6,1,7601'],
            ['network',    'cz', 'win,x64,ser,6,1,7601'],
            ['network',    'en', 'win,x64,dc,6,1,7601'],
        ]
        for request in requests:
            product = request[0]
            language = request[1]
            os = request[2]

            subDirectory = '{}_{}'.format(product, language)

            self.UpdateRequest(subDirectory, product, language, os)

        # test non-bot user
        self.UpdateRequest(
            subDirectory='hit_nonbot',
            userAgent='Mozilla/5.0 (Windows NT 6.1; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/69.0.3497.100 Safari/537.36'
        )

        # test bot access
        self.UpdateRequest(
            subDirectory='hit_bot',
            userAgent='SEMrushBot'
        )

        # test obsolete home request
        testObsoleteHome = {
            'directory': 'obsolete_home',
            'uri':       'index.php',
            'useragent': 'ActivityMon',
            'get':       [
                'version=1',
                'lang=cz',
                'product=home'
            ],
            'extension': 'xml',
        }
        self.InvokePhpTest(testObsoleteHome)

    def UpdateRequest(self, subDirectory, product='', lang='', os='', userAgent='ActivityMon'):
        definition = {
            'directory': subDirectory,
            'hostpath':  'deploy/update/',
            'uri':       'index.php',
            'useragent': userAgent,
            'get':       [
                'product=' + product,
                'lang=' + lang,
                'version=1',
                'fp=77771a14206e37d1be2164018a92c86356eb2caf',
                'appver=2.0.0.0',
                'os=' + os,
                'src=setup',
                'act=b4a93e3dbb9d4077b8a10a9dd9b880ec',
                'guid=32c64e33c2f04a0d86654ebf9921b28e',
                'nav=0',
                'nis=0',
                'n360=0',
                'nss=0',
                'ngc=0',
                'avast=0',
                'avg=0',
                'eset=0',
                'sedpc=0',
                'avira=0',
                'bitd=0',
                'cis=0',
                'wdf=0',
            ],
            'extension': 'xml',
        }
        self.InvokePhpTest(definition)
