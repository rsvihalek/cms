from test.phptest import PhpTest

class AnonymousTest(PhpTest):
    def __init__(self):
        super(AnonymousTest, self).__init__('anonymous')

    def _Invoke(self, context):

        sessionUuid = '473ffa69badb4980987a904c3da021a0'
        self.PrepareSessionUuid(sessionUuid)
        testPageNotFound = {
            'directory': 'page_not_found',
            'uri':       'page.php',
            'uuid':      [sessionUuid],
        }
        self.InvokePhpTest(testPageNotFound)

        self.Home()

        self.Page(
            path='aktivity',
            subDirectory='activities'
        )
        self.Page(
            path='starsi-udalosti',
            subDirectory='older_events'
        )

        self.Download('download')
        self.Download('download_parental', 'parental')
        self.Download('download_commercial', 'commercial')
        self.Download('download_network', 'network')

        # try SQL injection
        for injection in context.sqlInjection:
            self.Download('download', injection)

        testSupport = {
            'directory': 'support',
            'uri':       'support.php',
        }
        self.InvokePhpTest(testSupport)

        testSettings = {
            'directory': 'settings',
            'uri':       'settings.php',
        }
        self.InvokePhpTest(testSettings)

        testLoginForm = {
            'directory': 'login_form',
            'uri':       'user.php',
        }
        self.InvokePhpTest(testLoginForm)

        self.Host('rodicovska-kontrola.cz')
        self.Home('rkcz_summary')

        self.Host('www.rodicovska-kontrola.cz')
        self.Home('wwwrkcz_summary')

    def Download(self, subDirectory, product=None):
        definition = {
            'directory': subDirectory,
            'uri':       'download.php',
        }
        if not product is None:
            definition['get'] = [
                'product=' + product
            ]
        self.InvokePhpTest(definition)
