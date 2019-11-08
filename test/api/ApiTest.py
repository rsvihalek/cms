from test.phptest import PhpTest
import datetime

class ApiTest(PhpTest):
    def __init__(self):
        super(ApiTest, self).__init__('api')

        self.groupDefinition['hostpath'] = 'php\\api\\'

    def _Invoke(self, context):

        dateTime = datetime.datetime(2019, 11, 8, 16, 0, 25)
        self.SetCurrentTime(dateTime)
        testActivationFirstTrial = {
            'directory': 'activation_first_trial',
            'uri':       'index.php',
            'get':      [
                'action=activate',
                'type=trial',
                'product=parental',
                'fp=77771a14206e37d1be2164018a92c86356eb2caf',
                'appver=2.0.0.0',
                'comp=WORKGROUP\\COMPUTER',
                'guid=32c64e33c2f04a0d86654ebf9921b28e',
                'user=COMPUTER\\User',
            ],
        }
        self.PrepareUuids([
            'e8af243ef7c44fa9b19be7d3c58bf6b8', # activation
        ])
        self.InvokePhpTest(testActivationFirstTrial)

        # activations within the trial period are valid, original activation file has to be generated
        dateTime = datetime.datetime(2019, 11, 11, 16, 0, 25)
        self.SetCurrentTime(dateTime)
        testActivationSecondTrial = {
            'directory': 'activation_second_trial',
            'uri':       'index.php',
            'get':      [
                'action=activate',
                'type=trial',
                'product=parental',
                'fp=77771a14206e37d1be2164018a92c86356eb2caf',
                'appver=2.0.0.0',
                'comp=WORKGROUP\\COMPUTER',
                'guid=32c64e33c2f04a0d86654ebf9921b28e',
                'user=COMPUTER\\User',
            ],
        }
        self.InvokePhpTest(testActivationSecondTrial)
