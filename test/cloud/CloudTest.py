from test.phptest import PhpTest
import datetime

class CloudTest(PhpTest):
    def __init__(self):
        super(CloudTest, self).__init__('cloud')

        self.groupDefinition['hostpath'] = 'php\\cloud\\'

    def _Invoke(self, context):

        pass
        #self.PrepareUuids([
        #    'e8af243ef7c44fa9b19be7d3c58bf6b8', # activation
        #])
        #self.ActivateTrial('activation_trial_first')
