from test.phptest import PhpTest
import datetime

class AnonymousTest(PhpTest):
    def __init__(self):
        super(AnonymousTest, self).__init__('anonymous')

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 11, 7, 18, 55, 51)
        self.SetCurrentTime(dateTime)
        self.SetRemoteAddr('10.11.12.13')

        # test unknown site handling
        sessionUuid = '683346acd83b4369872511f3a1997065'
        self.PrepareSessionUuid(sessionUuid)
        self.Host('advsoft.activitymon.com')
        self.Home(
            subDirectory='advsoft'
        )

        # test IP address ban
        self.Host('www.activitymon.com')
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
        self.Page(
            resource='/cs/uvod',
            subDirectory='cs-home'
        )
        self.Page(
            resource='/en/home',
            subDirectory='en-home'
        )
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
            resource='/cs/oceneni',
            #resource='/cs/neznama/stranka',
            subDirectory='cs-page-not-found'
        )
        self.Page(
            resource='/en/unknown/page',
            subDirectory='en-page-not-found'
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
            method='HEAD'
        )

        # test OPTIONS method
        self.Page(
            resource='/cs/uvod',
            subDirectory='method-OPTIONS',
            method='OPTIONS'
        )

        self.RobotsTxt()

        self.Page(
            resource='/cs/uvod',
            subDirectory='cs-home-http',
            scheme="http"
        )
        self.Page(
            resource='/en/home',
            subDirectory='en-home-http',
            scheme="http"
        )

        #self.Page(
        #    resource='/cs/aktivity',
        #    referer='/cs/uvod',
        #    subDirectory='cs-activities'
        #)
        #self.Page(
        #    resource='/en/activities',
        #    referer='/en/home',
        #    subDirectory='en-activities'
        #)

        self.Page(
            resource='/cs/starsi-udalosti',
            referer='/cs/aktivity',
            subDirectory='cs-older-events'
        )
        self.Page(
            resource='/en/older-events',
            referer='/en/activities',
            subDirectory='en-older-events'
        )

        self.Page(
            resource='/cs/obchod/fakturacni-udaje',
            referer='/cs/starsi-udalosti',
            subDirectory='cs-billing'
        )
        self.Page(
            resource='/en/shop/billing-information',
            referer='/en/older-events',
            subDirectory='en-billing'
        )

        self.Page('/cs/ke-stazeni', 'cs-download')
        self.Page('/cs/ke-stazeni/rodicovska-kontrola', 'cs-download-parental')
        self.Page('/cs/ke-stazeni/dohled-na-zamestnance', 'cs-download-commercial')
        self.Page('/cs/ke-stazeni/sledovani-site', 'cs-download-network')

        #self.Page('/en/download', 'en-download')
        #self.Page('/en/download/parental-control', 'en-download-parental')
        #self.Page('/en/download/employee-monitoring', 'en-download-commercial')
        #self.Page('/en/download/network-monitoring', 'en-download-network')

        self.Page('/cs/podpora', 'cs-support')
        self.Page('/podpora', 'cs-support')
        self.Page('/en/support', 'en-support')

        self.Page(
            resource='/en/history/version-2-0',
            subDirectory='en-history'
        )
        self.Page(
            resource='/en/history/version-2-0/',
            subDirectory='en-history'
        )
        self.Page(
            resource='/cs/history/version-2-0',
            subDirectory='cs-history'
        )

        # settings page
        self.Page(
            resource='/cs/ucet/nastaveni',
            subDirectory='cs-settings',
        )
        self.Page(
            resource='/en/account/settings',
            subDirectory='en-settings',
        )

        self.Page(
            resource='/cs/ucet/prihlaseni',
            subDirectory='login-form'
        )

        self.Page(
            resource='/cs/ucet',
            subDirectory='account'
        )

        # uninstall surveys
        self.Page(
            resource='/cs/dotaznik/odinstalace',
            subDirectory='cs-survey-uninstall'
        )

        post = [
            "product=commercial",
            "reason=problem",
            "email=adresa@domena.cz",
            "additional=Jste naprosto uzasni.",
        ]
        self.Page(
            resource='/cs/dotaznik/odinstalace/odeslat',
            subDirectory='cs-survey-uninstall-send',
            action='submit',
            post=post
        )

        self.Page(
            resource='/en/survey/uninstall',
            subDirectory='en-survey-uninstall'
        )
        post = [
            "product=parental",
            "reason=other",
            "email=",
            "additional=Jste naprosto uzasni.",
        ]
        self.Page(
            resource='/en/survey/uninstall/submit',
            subDirectory='en-survey-uninstall-send',
            action='submit',
            post=post
        )
        self.SessionUuid(None)
