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

        testActivities = {
            'directory': 'activities',
            'uri':       'page.php',
            'get':       [
                'path=aktivity',
            ],
        }
        self.InvokePhpTest(testActivities)

        testOlderEvents = {
            'directory': 'older_events',
            'uri':       'page.php',
            'get':       [
                'path=starsi-udalosti',
            ],
        }
        self.InvokePhpTest(testOlderEvents)
        
        testDownload = {
            'directory': 'download',
            'uri':       'download.php',
        }
        self.InvokePhpTest(testDownload)
        # TODO: create tests for downloads per category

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
