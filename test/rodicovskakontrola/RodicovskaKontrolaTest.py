from test.phptest import PhpTest
import datetime

class RodicovskaKontrolaTest(PhpTest):
    def __init__(self):
        super(RodicovskaKontrolaTest, self).__init__('rodicovskakontrola')

        self.groupDefinition['hostpath'] = 'deploy/cms/sites/rodicovska-kontrola.cz/www/'

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 12, 29, 23, 0, 24)
        self.SetCurrentTime(dateTime)

        self.RobotsTxt()

        sessionUuid = 'ec50ba86779a4f858dd1ffece55e8314'
        self.PrepareSessionUuid(sessionUuid)
        self.Host('rodicovska-kontrola.cz')
        self.Home('cs-home')

        self.Host('www.rodicovska-kontrola.cz')
        self.Home('cs-home-www')
        
        self.Page(
            resource='/cs/podpora',
            subDirectory='cs-support'
        )

        self.SessionUuid(None)
