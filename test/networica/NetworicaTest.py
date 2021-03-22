from test.phptest import PhpTest

class NetworicaTest(PhpTest):
    def __init__(self):
        super(NetworicaTest, self).__init__('networica')

        self.groupDefinition['hostpath'] = 'deploy/cms/sites/networica.com/www/'
        self.groupDefinition['host'] = 'www.networica.com'

    def _Invoke(self, context):

        self.RobotsTxt()

        # test redirect from the root to the home page
        self.Page(
            resource='/',
            subDirectory='root'
        )

        sessionUuid = 'a202b569f17b4ea495496b7463ddd86d'
        self.PrepareSessionUuid(sessionUuid)
        self.Home()
        self.SessionUuid(None)
