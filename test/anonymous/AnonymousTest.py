from test.phptest import PhpTest
import datetime

class AnonymousTest(PhpTest):
    def __init__(self):
        super(AnonymousTest, self).__init__('anonymous')

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 11, 7, 18, 55, 51)
        self.SetCurrentTime(dateTime)
        self.SetRemoteAddr('10.11.12.13')

        # test IP address ban
        sessionUuid = '683346acd83b4369872511f3a1997065'
        self.PrepareSessionUuid(sessionUuid)
        self.Page(
            resource='/wp-login.php',
            subDirectory='ban-ip'
        )

        # IP address has to be banned for 10 minutes
        dateTime = datetime.datetime(2020, 11, 7, 19, 4, 51)
        self.SetCurrentTime(dateTime)
        self.Home(
            subDirectory='ban-ip-home'
        )
        # TODO: test access from another IP address

        # home page has to accessible after 10 minutes
        dateTime = datetime.datetime(2020, 11, 7, 19, 5, 52)
        self.SetCurrentTime(dateTime)
        self.Home()
        self.SessionUuid(None)

        # test redirect to https scheme
        self.SetRemoteAddr('1.2.3.4')
        self.Page(
            resource='/',
            subDirectory='root-http',
            scheme="http"
        )

        # test page not found (404)
        sessionUuid = '473ffa69badb4980987a904c3da021a0'
        self.PrepareSessionUuid(sessionUuid)
        self.Page(
            resource='/neznama/stranka',
            subDirectory='page-not-found'
        )

        # test redirect from the root to the home page
        self.Page(
            resource='/',
            subDirectory='root'
        )

        # test unknown method (405)
        self.Page(
            resource='/cs/uvod',
            subDirectory='method-unknown',
            method="DELETEALL"
        )

        # test HEAD method
        self.Page(
            resource='/cs/uvod',
            subDirectory='method-HEAD',
            method="HEAD"
        )

        self.Page(
            resource='/cs/uvod',
            subDirectory='home-http',
            scheme="http"
        )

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
        self.Page('/cs/ke-stazeni/rodicovska-kontrola', 'download-parental')
        self.Page('/cs/ke-stazeni/sledovani-zamestnancu', 'download-commercial')
        self.Page('/cs/ke-stazeni/sledovani-site', 'download-network')

        self.Page('/cs/podpora', 'support')

        self.Settings()

        self.Page(
            resource='/cs/ucet/prihlaseni',
            subDirectory='login-form'
        )

        self.Host('rodicovska-kontrola.cz')
        self.Home('rkcz-home')

        self.Host('www.rodicovska-kontrola.cz')
        self.Home('wwwrkcz-home')
        self.SessionUuid(None)
