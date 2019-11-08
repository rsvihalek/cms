from test.phptest import PhpTest
import datetime

class ApiTest(PhpTest):
    def __init__(self):
        super(ApiTest, self).__init__('api')

        self.groupDefinition['hostpath'] = 'php\\api\\'

    def _Invoke(self, context):

        self.PrepareUuids([
            'e8af243ef7c44fa9b19be7d3c58bf6b8', # activation
        ])
        self.ActivateTrial('activation_trial_first')

        # activations within the trial period are valid, original activation file has to be generated
        self.ActivateTrial('activation_trial_second', 2019, 11, 11)

        # activations after the trial period must be rejected
        self.ActivateTrial('activation_trial_expired', 2019, 11, 18)

        # activation of the unknown key has to be rejected
        self.ActivateKey(1000, 45677, 'activation_key_unknown')

        # TODO: test activation of blacklisted activation key

    def ActivateTrial(self, subDirectory, year=2019, month=11, day=8, hour=16, minute=0, second=25):
        dateTime = datetime.datetime(year, month, day, hour, minute, second)
        self.SetCurrentTime(dateTime)
        definition = {
            'directory': subDirectory,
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
        self.InvokePhpTest(definition)

    def ActivateKey(self, customerNumber, activationKeyHash, subDirectory, year=2019, month=11, day=8, hour=16, minute=0, second=25):
        dateTime = datetime.datetime(year, month, day, hour, minute, second)
        self.SetCurrentTime(dateTime)
        definition = {
            'directory': subDirectory,
            'uri':       'index.php',
            'get':      [
                'action=activate',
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
        self.InvokePhpTest(definition)
