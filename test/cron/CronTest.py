import datetime

from test.phptest import PhpTest

class CronTest(PhpTest):
    def __init__(self):
        super(CronTest, self).__init__('cron')

    def _Invoke(self, context):

        # before the proforma invoices expire, no e-mail should be sent
        dateTime = datetime.datetime(2019, 8, 10, 16, 0, 25)
        self.SetCurrentTime(dateTime)
        self.Daily('daily_pre')

        # two orders should be canceled
        dateTime = datetime.datetime(2019, 8, 21, 4, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily_cancel')
        # TODO: verify database

        # no e-mail should be sent
        dateTime = datetime.datetime(2019, 8, 22, 4, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily_post')

        # TODO: create test for invalid key

    def Daily(self, subDirectory, key='8963hdqIH99js'):
        definition = {
            'directory': subDirectory,
            'uri':       'cron-daily.php',
            'get':       [
                'key=' + key,
            ],
        }
        self.InvokePhpTest(definition)
