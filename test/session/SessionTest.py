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

        # TODO: test access from other IP address

        dateTime = datetime.datetime(2020, 5, 20, 10, 50, 37)
        self.SetCurrentTime(dateTime)
        self.LoginAsAdmin()

        dateTime = datetime.datetime(2020, 5, 20, 12, 50, 30)
        self.SetCurrentTime(dateTime)
        self.Page(
            resource='/cs/administrace/ucetnictvi',
            subDirectory='accounting'
        )

        # test session expiration after 2 hours
        sessionUuid = '4a4cefab47df4c9b90a230d6134cee5f'
        self.PrepareSessionUuid(sessionUuid)
        dateTime = datetime.datetime(2020, 5, 20, 14, 50, 31)
        self.SetCurrentTime(dateTime)
        self.Page(
            resource='/cs/administrace/ucetnictvi',
            subDirectory='accounting_accessdenied'
        )
