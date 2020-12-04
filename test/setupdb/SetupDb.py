from test.phptest import PhpTest
import datetime

class SetupDb(PhpTest):
    def __init__(self):
        super(SetupDb, self).__init__('setupdb')

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 11, 19, 16, 52, 0)
        self.SetCurrentTime(dateTime)

        # backup old database
        recreateDb = {
            'directory':     'backup_db',
            'hostpath':      'deploy/cms/sites/activitymon.com/www',
            'uri':           'db/backup.php',
            'reqvalidation': False
        }
        self.InvokePhpTest(recreateDb)

        # recreate database with production data
        recreateDb = {
            'directory':     'recreate_db',
            'hostpath':      'deploy/cms/sites/activitymon.com/www',
            'uri':           'db/recreate.php',
            'reqvalidation': False
        }
        self.InvokePhpTest(recreateDb)

        # update production database to the development one
        updateDb = {
            'directory':     'update_db',
            'hostpath':      'deploy/cms/sites/activitymon.com/www',
            'uri':           'db/update.php',
            'reqvalidation': False
        }
        self.InvokePhpTest(updateDb)

        # invoke post-update processing to allow more complex database changes
        postUdateDb = {
            'directory': 'postupdate_db',
            'hostpath':  'deploy/cms/sites/activitymon.com/www',
            'uri':       'db/post-update.php',
        }
        self.InvokePhpTest(postUdateDb)
