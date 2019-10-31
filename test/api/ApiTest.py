from test.phptest import PhpTest

class ApiTest(PhpTest):
    def __init__(self):
        super(ApiTest, self).__init__('api')

        self.groupDefinition['hostpath'] = 'php\\api\\'

    def _Invoke(self, context):

        testActivationTrial = {
            'directory': 'activation_trial',
            'uri':       'index.php',
            'get':      [
                'action=activate',
                'type=trial',
            ],
        }
        self.PrepareUuids([
            'e8af243ef7c44fa9b19be7d3c58bf6b8', # activation
        ])
        self.InvokePhpTest(testActivationTrial)
