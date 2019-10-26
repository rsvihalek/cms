from test.phptest import PhpTest

class CronTest(PhpTest):
    def __init__(self):
        super(CronTest, self).__init__('cron')

    def _Invoke(self, context):

        testDaily = {
            'directory': 'daily',
            'uri':       'cron-daily.php',
            'get':       [
                'key=8963hdqIH99js',
            ],
        }
        self.InvokePhpTest(testDaily)

        # TODO: create test for invalid key
