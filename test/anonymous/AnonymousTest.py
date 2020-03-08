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
            path='cs/aktivity',
            subDirectory='activities'
        )
        self.Page(
            path='cs/starsi-udalosti',
            subDirectory='older_events'
        )

        self.Page('cs/ke-stazeni', 'download')
        self.Page('cs/ke-stazeni/rodicovska-kontrola', 'download_parental')
        self.Page('cs/ke-stazeni/sledovani-zamestnancu', 'download_commercial')
        self.Page('cs/ke-stazeni/sledovani-site', 'download_network')

        self.Page('cs/podpora', 'support')

        self.Settings()

        self.Page(
            path='cs/ucet',
            subDirectory='login_form'
        )

        self.Host('rodicovska-kontrola.cz')
        self.Home('rkcz_home')

        self.Host('www.rodicovska-kontrola.cz')
        self.Home('wwwrkcz_home')
