import datetime

from test.phptest import PhpTest

class CronTest(PhpTest):
    def __init__(self):
        super(CronTest, self).__init__('cron')

        self.groupDefinition['hostpath'] = 'deploy/cms/sites/activitymon.com/api/'
        self.groupDefinition['host'] = 'api.activitymon.com'

    def _Invoke(self, context):

        # test invalid key
        dateTime = datetime.datetime(2019, 8, 9, 2, 0, 5)
        self.SetCurrentTime(dateTime)
        self.Daily('invalid_key', 'invalid')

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
        
        # summary report should be sent
        dateTime = datetime.datetime(2020, 2, 11, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.PrepareUuids([
            '6736655674c64f39aea6994fecb995fd', # summary report form
        ])
        self.Daily('daily_sum')
        
        # summary/control/vat reports should be sent
        dateTime = datetime.datetime(2020, 4, 11, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.PrepareUuids([
            'b70ba3120a61461c9d375c23ca19660f', # summary report form
            '322ecc24998949ba809bcc12b80470f5', # summary report form
            '2ef24f57040049af9d28b88a152e57c5', # control report form
            '542202e0d522432a81ef70ad8881aa31', # VAT report form
        ])
        self.Daily('daily_sumconvat')
        
        # TODO: validate there is no record older than one year

        dateTime = datetime.datetime(2020, 4, 11, 3, 0, 2)
        self.SetCurrentTime(dateTime)
        self.Hourly('hourly')

        dateTime = datetime.datetime(2020, 6, 5, 23, 0, 2)
        self.SetCurrentTime(dateTime)
        self.Hourly('hourly_backupdb')

        self.Weekly('weekly')

    def Hourly(self, subDirectory, key='8963hdqIH99js'):
        definition = {
            'directory': subDirectory,
            'uri':       'cron/hourly.php',
            'get':       [
                'key=' + key,
            ],
        }
        self.InvokePhpTest(definition)

    def Daily(self, subDirectory, key='8963hdqIH99js'):
        definition = {
            'directory': subDirectory,
            'uri':       'cron/daily.php',
            'get':       [
                'key=' + key,
            ],
        }
        self.InvokePhpTest(definition)

    def Weekly(self, subDirectory, key='8963hdqIH99js'):
        definition = {
            'directory': subDirectory,
            'uri':       'cron/weekly.php',
            'get':       [
                'key=' + key,
            ],
        }
        self.InvokePhpTest(definition)
