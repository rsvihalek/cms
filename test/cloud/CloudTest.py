from test.phptest import PhpTest
import datetime
import os

class CloudTest(PhpTest):
    def __init__(self):
        super(CloudTest, self).__init__('cloud')

        self.groupDefinition['hostpath'] = 'deploy/cms/sites/activitymon.com/cloud/'
        self.groupDefinition['host'] = 'cloud.activitymon.com'

    def _Invoke(self, context):

        activationUuid = '7ac75d3c14ed11e998ef87561d8b6351'

        self.ProcessActivityXml(activationUuid, 'activity_001')
        #self.PrepareUuids([
        #    'e8af243ef7c44fa9b19be7d3c58bf6b8', # activation
        #])
        #self.ActivateTrial('activation_trial_first')

    def ProcessActivityXml(self, activationUuid, xmlFile):

        xmlFilePath = os.path.join(os.getcwd(), 'test/cloud/{}.xml'.format(xmlFile))

        definition = {
            'directory': xmlFile,
            'uri':       'v1/index.php',
            'post':      [
                'act=' + activationUuid,
                'distrib=file://' + xmlFilePath,
            ],
            'extension': 'xml',
        }
        self.InvokePhpTest(definition)
        