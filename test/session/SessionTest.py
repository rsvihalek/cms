from test.phptest import PhpTest
import datetime

class SessionTest(PhpTest):
    def __init__(self):
        super(SessionTest, self).__init__('session')

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 5, 20, 9, 50, 37)
        self.SetCurrentTime(dateTime)
        sessionUuid = '897f151d2d9c4229abb59dc9f49d1410'
        self.PrepareSessionUuid(sessionUuid)
        self.Home()

        dateTime = datetime.datetime(2020, 5, 20, 10, 48, 15)
        self.SetCurrentTime(dateTime)
        self.LoginAsAdmin('admin_login1')

        dateTime = datetime.datetime(2020, 5, 20, 12, 47, 49)
        self.SetCurrentTime(dateTime)
        self.Accounting('accounting1')

        # test access from other IP address
        self.SetRemoteAddr('9.8.7.6')
        sessionUuid = '30d67e1f68a64db1b60e4d58a3fc49b6'
        self.PrepareSessionUuid(sessionUuid)
        self.Accounting('accounting_accessdenied1')

        dateTime = datetime.datetime(2020, 5, 20, 14, 47, 45)
        self.SetCurrentTime(dateTime)
        self.LoginAsAdmin('admin_login2')

        dateTime = datetime.datetime(2020, 5, 20, 12, 50, 30)
        self.SetCurrentTime(dateTime)
        self.Accounting('accounting2')

        # test session expiration after 2 hours
        sessionUuid = '4a4cefab47df4c9b90a230d6134cee5f'
        self.PrepareSessionUuid(sessionUuid)
        dateTime = datetime.datetime(2020, 5, 20, 14, 50, 31)
        self.SetCurrentTime(dateTime)
        self.Accounting('accounting_accessdenied2')
