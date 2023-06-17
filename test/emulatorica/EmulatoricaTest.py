from test.phptest import PhpTest

class EmulatoricaTest(PhpTest):
    def __init__(self):
        super(EmulatoricaTest, self).__init__('emulatorica')

        self.groupDefinition['hostpath'] = 'deploy/cms/sites/emulatorica.com/www/'
        self.groupDefinition['host'] = 'www.emulatorica.com:443'

    def _Invoke(self, context):

        self.RobotsTxt()

        # test page not found (404)
        sessionUuid = 'b723da9da3f142a889ade1811d810706'
        self.PrepareSessionUuid(sessionUuid)
        self.Page(
            resource='/unknown/page',
            subDirectory='page-not-found'
        )

        # test redirect from the root to the home page
        self.Page(
            resource='/',
            subDirectory='root'
        )

        self.Page(
            resource='/en/home',
            subDirectory='home'
        )
        self.SessionUuid(None)

        self.Host('www.emulatorica.com')
        self.PrepareSessionUuid('725cc5250c27402d8c1674d8b9730a4f')
        self.Page(
            resource='/en/home',
            subDirectory='home-www'
        )
