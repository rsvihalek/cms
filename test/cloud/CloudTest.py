from test.phptest import PhpTest
import datetime

class CloudTest(PhpTest):
    def __init__(self):
        super(CloudTest, self).__init__('cloud')

        self.groupDefinition['hostpath'] = 'php\\cloud\\'

    def _Invoke(self, context):

        pass
        #self.ProcessActivityXml('activity_001')
        #self.PrepareUuids([
        #    'e8af243ef7c44fa9b19be7d3c58bf6b8', # activation
        #])
        #self.ActivateTrial('activation_trial_first')

    def ProcessActivityXml(self, xmlFile):
        definition = {
            'directory': xmlFile,
            'uri':       'index.php',
            'post':      [
                'action=activate',
                'type=trial',
                'product=parental',
                'fp=77771a14206e37d1be2164018a92c86356eb2caf',
                'appver=2.0.0.0',
                'comp=WORKGROUP\\COMPUTER',
                'guid=32c64e33c2f04a0d86654ebf9921b28e',
                'user=COMPUTER\\User',
            ],
            'extension': 'xml',
        }
        self.InvokePhpTest(definition)
        