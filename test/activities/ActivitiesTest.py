from test.phptest import PhpTest
import datetime

class ActivitiesTest(PhpTest):
    def __init__(self):
        super(ActivitiesTest, self).__init__('activities')

        self.groupDefinition['hostpath'] = 'deploy/cms/sites/rodicovska-kontrola.cz/www/'
        self.groupDefinition['host'] = 'www.rodicovska-kontrola.cz'

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 10, 8, 23, 58, 37)
        self.SetCurrentTime(dateTime)

        sessionUuid = '7b6c1fea5a16486db23580e2fb0ba48a'
        self.PrepareSessionUuid(sessionUuid)
        self.LoginAsAdmin(
            subDirectory='login'
        )
        self.SessionUuid(sessionUuid)

        self.Page(
            resource='/cs/aktivity',
            subDirectory='summary'
        )

        self.Page(
            resource='/cs/aktivity/aplikace',
            subDirectory='applications'
        )

        self.Page(
            resource='/cs/aktivity/webove-stranky',
            subDirectory='websites'
        )

        self.Page(
            resource='/cs/aktivity/nastaveni',
            subDirectory='settings'
        )

        self.Logout()
