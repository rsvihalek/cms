from test.phptest import PhpTest

class AnonymousTest(PhpTest):
    def __init__(self):
        super(AnonymousTest, self).__init__('anonymous')

    def _Invoke(self, context):

        # test redirect to https scheme
        self.Page(
            resource='/',
            subDirectory='scheme_http',
            scheme="http"
        )

        # test page not found (404)
        sessionUuid = '473ffa69badb4980987a904c3da021a0'
        self.PrepareSessionUuid(sessionUuid)
        self.Page(
            resource='/neznama/stranka',
            subDirectory='page_not_found'
        )

        # test unknown method (405)
        self.Page(
            resource='/cs/uvod',
            subDirectory='method_unknown',
            method="DELETEALL"
        )

        # test HEAD method
        self.Page(
            resource='/cs/uvod',
            subDirectory='method_HEAD',
            method="HEAD"
        )

        self.Home()

        self.Page(
            resource='/cs/aktivity',
            referer='/cs/uvod',
            subDirectory='activities'
        )
        self.Page(
            resource='/cs/starsi-udalosti',
            referer='/cs/aktivity',
            subDirectory='older_events'
        )

        self.Page(
            resource='/cs/obchod/fakturacni-udaje',
            referer='/cs/starsi-udalosti',
            subDirectory='billing'
        )

        self.Page('/cs/ke-stazeni', 'download')
        self.Page('/cs/ke-stazeni/rodicovska-kontrola', 'download_parental')
        self.Page('/cs/ke-stazeni/sledovani-zamestnancu', 'download_commercial')
        self.Page('/cs/ke-stazeni/sledovani-site', 'download_network')

        self.Page('/cs/podpora', 'support')

        self.Settings()

        self.Page(
            resource='/cs/ucet',
            subDirectory='login_form'
        )

        self.Host('rodicovska-kontrola.cz')
        self.Home('rkcz_home')

        self.Host('www.rodicovska-kontrola.cz')
        self.Home('wwwrkcz_home')
        self.SessionUuid(None)

        self.Host('www.emulatorica.com')
        self.PrepareSessionUuid('0a2d4a071b344d82a662aa955b099653')
        self.Page(
            resource='/en/home',
            subDirectory='emulatorica'
        )
