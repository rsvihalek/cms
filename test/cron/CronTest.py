import datetime

from test.phptest import PhpTest

class CronTest(PhpTest):
    def __init__(self):
        super(CronTest, self).__init__('cron')

        self.groupDefinition['hostpath'] = 'deploy/cms/sites/activitymon.com/api/'
        self.groupDefinition['host'] = 'api.activitymon.com'
        self.groupDefinition['script'] = 'index.php'

    def _Invoke(self, context):

        # test invalid key
        dateTime = datetime.datetime(2019, 8, 9, 2, 0, 5)
        self.SetCurrentTime(dateTime)
        self.Daily('invalid-key', 'invalid')

        # before the proforma invoices expire, no e-mail should be sent
        dateTime = datetime.datetime(2019, 8, 9, 16, 0, 25)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-pre')

        # send notification about the proforma invoice has not been payed yet
        dateTime = datetime.datetime(2019, 8, 10, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-notpayed')

        # two orders should be canceled
        dateTime = datetime.datetime(2019, 8, 21, 4, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-cancel')
        # TODO: verify database

        # no e-mail should be sent
        dateTime = datetime.datetime(2019, 8, 22, 4, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-post')
        
        # send notification about the near end of subscription
        dateTime = datetime.datetime(2021, 1, 15, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-endsubscriptionnear')
        
        # send notification about the end of subscription
        dateTime = datetime.datetime(2021, 1, 30, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-endsubscription')
        
        # send notification about the near end of update period
        dateTime = datetime.datetime(2021, 3, 18, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-endkeyupdatenear')
        
        # send notification about the end of update period
        dateTime = datetime.datetime(2021, 4, 1, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-endkeyupdate')
        
        # send notification about the near end of update period (ShareIt)
        dateTime = datetime.datetime(2021, 4, 17, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-endkeyupdate2near')
        
        # send notification about the end of update period (ShareIt)
        dateTime = datetime.datetime(2021, 5, 1, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.Daily('daily-endkeyupdate2')
        
        # summary report should be sent
        dateTime = datetime.datetime(2020, 6, 11, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.PrepareUuids([
            '6736655674c64f39aea6994fecb995fd', # summary report form
            '71dfd261d3d1457cad12b23fbd9f7215', # PDF file
        ])
        self.Daily('daily-sum')
        
        # summary/control/vat reports should be sent
        dateTime = datetime.datetime(2020, 4, 11, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.PrepareUuids([
            'b70ba3120a61461c9d375c23ca19660f', # summary report form
            '322ecc24998949ba809bcc12b80470f5', # summary report form
            '35daf72864044349927c7dd72082a9cb', # summary report PDF file
            '2ef24f57040049af9d28b88a152e57c5', # control report form
            '2737d2e05fb049899deb89dbe5b331b8', # control report PDF file
            '542202e0d522432a81ef70ad8881aa31', # VAT report form
            '450f44d36d5044a385f2a622596528fd', # VAT report PDF file
        ])
        self.Daily('daily-sumconvat')
        
        # annual reports should be sent
        dateTime = datetime.datetime(2021, 2, 11, 2, 0, 0)
        self.SetCurrentTime(dateTime)
        self.PrepareUuids([
            '876ee5b428734dad9bca0eee14ab4fe2', # summary report form
            '8399540c0b844db2858e828840ac029c', # social report form
            'ed6cfb6769a0465d9861228c6edce47c', # social report PDF file
            '2d545ed79df54d7abd9b0e82f74480b6', # health report form
            '2ac09eabb8714b9cab0550733ee54b3f', # health report PDF file
            '284b3b5813914d9487d06a2c681d9a4f', # income report form
            '7837a9b873f04ff28851676050f54d24', # income report PDF file
            '4a456aa2c9e943299cf4387717f7e620', # annual report form
            'b65fbfa0e3fb4011a98b45f773f1dce7', # annual report PDF file
        ])
        self.Daily('daily-annual')
        
        # TODO: validate there is no record older than one year

        dateTime = datetime.datetime(2020, 4, 11, 3, 0, 2)
        self.SetCurrentTime(dateTime)
        self.Hourly('hourly')

        dateTime = datetime.datetime(2020, 6, 5, 23, 0, 2)
        self.SetCurrentTime(dateTime)
        self.Hourly('hourly-backupdb')

        self.Weekly('weekly')

    def Hourly(self, subDirectory, key='8963hdqIH99js'):
        definition = {
            'directory': subDirectory,
            'uri':       '/cron/hourly',
            'get':       [
                'key=' + key,
            ],
        }
        self.InvokePhpTest(definition)

    def Daily(self, subDirectory, key='8963hdqIH99js'):
        definition = {
            'directory': subDirectory,
            'uri':       '/cron/daily',
            'get':       [
                'key=' + key,
            ],
        }
        self.InvokePhpTest(definition)

    def Weekly(self, subDirectory, key='8963hdqIH99js'):
        definition = {
            'directory': subDirectory,
            'uri':       '/cron/weekly',
            'get':       [
                'key=' + key,
            ],
        }
        self.InvokePhpTest(definition)
