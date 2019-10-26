from test.phptest import PhpTest

class UpdateTest(PhpTest):
    def __init__(self):
        super(UpdateTest, self).__init__('update')

        self.groupDefinition['useragent'] = 'ActivityMon'

    def Invoke(self, context):
        super(UpdateTest, self).Invoke(context)

        products = [
            'parental',
            'commercial',
            'network',
        ]
        for product in products:
            self.UpdateRequest(product, 'cz', product + '_cz')
            self.UpdateRequest(product, 'en', product + '_en')

    def UpdateRequest(self, product, lang, subDirectory):
        definition = {
            'directory': subDirectory,
            'hostpath':  'php\\update\\',
            'uri':       'index.php',
            'get':       [
                'product=' + product,
                'lang=' + lang,
                'version=1',
                'fp=77771a14206e37d1be2164018a92c86356eb2caf',
                'appver=2.0.0.0',
                'os=win,x64,wrk,6,1,7601',
                'src=setup',
                'act=bd975a03a3fc4cc8b40746c3cd233867',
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
