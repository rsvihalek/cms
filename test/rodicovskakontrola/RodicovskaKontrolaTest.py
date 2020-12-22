from test.phptest import PhpTest
import datetime

class RodicovskaKontrolaTest(PhpTest):
    def __init__(self):
        super(RodicovskaKontrolaTest, self).__init__('rodicovskakontrola')

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 12, 20, 18, 26, 37)
        self.SetCurrentTime(dateTime)

        sessionUuid = 'ec50ba86779a4f858dd1ffece55e8314'
        self.PrepareSessionUuid(sessionUuid)
        self.Host('rodicovska-kontrola.cz')
        self.Home('rkcz-home')

        self.Host('www.rodicovska-kontrola.cz')
        self.Home('wwwrkcz-home')
        self.SessionUuid(None)
