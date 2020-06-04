from test.phptest import PhpTest
import datetime

class SetupDb(PhpTest):
    def __init__(self):
        super(SetupDb, self).__init__('setupdb')

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 6, 2)
        self.SetCurrentTime(dateTime)

        # backup old database
        recreateDb = {
            'directory':     'backup_db',
            'hostpath':      'deploy/cms/sites/activitymon.com/www/db',
            'uri':           'backup.php',
            'reqvalidation': False
        }
        self.InvokePhpTest(recreateDb)

        # recreate database with production data
        recreateDb = {
            'directory':     'recreate_db',
            'hostpath':      'deploy/cms/sites/activitymon.com/www/db',
            'uri':           'recreate.php',
            'reqvalidation': False
        }
        self.InvokePhpTest(recreateDb)

        # update production database to the development one
        updateDb = {
            'directory':     'update_db',
            'hostpath':      'deploy/cms/sites/activitymon.com/www/db',
            'uri':           'update.php',
            'reqvalidation': False
        }
        self.InvokePhpTest(updateDb)

        # invoke post-update processing to allow more complex database changes
        postUdateDb = {
            'directory': 'postupdate_db',
            'hostpath':  'deploy/cms/sites/activitymon.com/www/db',
            'uri':       'post-update.php',
        }
        self.InvokePhpTest(postUdateDb)
