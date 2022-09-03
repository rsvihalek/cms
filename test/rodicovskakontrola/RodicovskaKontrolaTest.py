from test.phptest import PhpTest
import datetime
import os

class RodicovskaKontrolaTest(PhpTest):
    def __init__(self):
        super(RodicovskaKontrolaTest, self).__init__('rodicovskakontrola')

        self.groupDefinition['hostpath'] = 'deploy/cms/sites/rodicovska-kontrola.cz/www/'

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 12, 29, 23, 0, 24)
        self.SetCurrentTime(dateTime)

        self.RobotsTxt()

        # test empty request
        dateTime = datetime.datetime(2021, 3, 29, 8, 11, 45)
        self.SetCurrentTime(dateTime)
        definition = {
            'hostpath':  'deploy/cms/sites/activitymon.com/cloud/',
            'host':      'cloud.activitymon.com',
            'directory': 'empty',
            'uri':       'v1/index.php'
        }
        self.InvokePhpTest(definition)

        self.ProcessActivityXml('de707f5c-7dd5-4020-8047-9bc63cc5f661', 'invalid_001', dateTime)

        dateTime = datetime.datetime(2021, 5, 4, 23, 43, 14)
        self.SetCurrentTime(dateTime)

        sessionUuid = 'ec50ba86779a4f858dd1ffece55e8314'
        self.PrepareSessionUuid(sessionUuid)
        self.Host('rodicovska-kontrola.cz')
        self.Home('cs-home')

        self.Host('www.rodicovska-kontrola.cz')
        self.Home('cs-home-www')
        
        # test redirect from the root to the home page
        self.Page(
            resource='/',
            subDirectory='root'
        )

        self.Page(
            resource='/cs/ke-stazeni',
            subDirectory='cs-download'
        )

        self.Page(
            resource='/cs/podpora',
            subDirectory='cs-support'
        )

        self.ViewActivities('activities-anonymous')

        self.Page(
            resource='/cs/ucet/registrace',
            subDirectory='registration-form'
        )

        userEmail = 'rodic@seznam.cz'
        password = 'heslo'
        post = [
            'user=' + userEmail,
            'password=' + password,
            'password2=' + password
        ]
        confirmationUuid = 'fd7375c2ab3f4b6280caf4d7486985a6'
        self.PrepareUuids([
            confirmationUuid, # confirmation
        ])
        self.Page(
            resource='/cs/ucet/registrace',
            subDirectory='registration',
            action='register',
            post=post
        )

        session2Uuid = 'c17fae8e5bdd4b65a50630de69dfdcf8'
        self.SessionUuid(None)
        self.PrepareSessionUuid(session2Uuid)
        self.Confirmation(
            confirmationUuid=confirmationUuid,
            subDirectory='confirmation'
        )

        # activities pages should contain information about no subscription activation
        # TODO: account summary should contain information about free subscription offer
        self.ViewActivities('activities-nosubscription')

        # invoke BETA subscription request
        self.PrepareUuids([
            '1b2d187e5e1c464bbcd19b5b00d5761e', # subscription
        ])
        self.Page(
            resource='/cs/predplatne/beta',
            subDirectory='subscription-beta'
        )

        # activities pages should contain information about no activation activation
        self.ViewActivities('activities-noactivation')

        activationUuid = 'eea77fa5c92b41358c6b18d39a9f2763'
        self.PrepareUuids([
            activationUuid,                     # activation
            '92373d90694d4d2eb328d94c9919b4e5', # AES256 user key
            'e0075ee571df4e3ea3e1e5bcbb0b0818',
        ])
        self.ActivateSubscription(
            user=userEmail,
            password=password,
            product='cloud-parental',
            subDirectory='activation'
        )

        # activities pages should contain information about no user confirmed yet
        self.ProcessActivityXml(activationUuid, 'activity-001', dateTime)
        self.ViewActivities('activities-nouser')

        # confirm user as the child
        userUuid = '302632eb29c24f919a034830afaa6e5a'
        confirmationUuid = '1b2d187e5e1c475bbcd19b5b00d5761e'
        self.PrepareUuids([
            confirmationUuid, # confirmation
        ])
        self.Page(
            resource='/cs/aktivity/uzivatel/' + userUuid,
            subDirectory='confirmation-request'
        )
        self.PrepareUuids([
            'f522c052cce1473bbe1a0d42b8d34dfa', # monitored user
        ])
        self.Confirmation(
            confirmationUuid=confirmationUuid,
            subDirectory='confirmation-user'
        )

        self.ViewActivities('activity-001')

        dateTime = datetime.datetime(2021, 5, 4, 23, 54, 14)
        self.ProcessActivityXmlAndView(activationUuid, 'activity-002', dateTime)

        dateTime = datetime.datetime(2021, 5, 5, 0, 4, 14)
        self.ProcessActivityXmlAndView(activationUuid, 'activity-003', dateTime)

        dateTime = datetime.datetime(2021, 5, 5, 0, 14, 15)
        self.ProcessActivityXmlAndView(activationUuid, 'activity-004', dateTime)

        #dateTime = datetime.datetime(2021, 5, 4, 11, 33, 0)
        #self.ProcessActivityXml(activationUuid, 'activity_005', dateTime)

        #dateTime = datetime.datetime(2021, 5, 4, 11, 43, 0)
        #self.ProcessActivityXml(activationUuid, 'activity_006', dateTime)

        #dateTime = datetime.datetime(2021, 5, 4, 11, 53, 0)
        #self.ProcessActivityXml(activationUuid, 'activity_007', dateTime)

        dateTime = datetime.datetime(2021, 8, 5, 10, 53, 0)
        self.SetCurrentTime(dateTime)
        sessionUuid = '29d418c5b4c742d6902f251c513066cc'
        self.SessionUuid(None)
        self.PrepareSessionUuid(sessionUuid)
        self.Login(userEmail, password)
        self.AccountSummary('subscription-expired')

    def ViewActivities(self, subDirectory):
        self.AccountSummary(subDirectory + '-sum')
        self.ActivitiesSettings(subDirectory + '-settings')
        self.ActivitiesApplications(subDirectory + '-apps')
        self.ActivitiesWebSites(subDirectory + '-webs')
        #self.Page(
        #    resource='/cs/aktivity/nastaveni',
        #    subDirectory='settings'
        #)

    def ProcessActivityXmlAndView(self, activationUuid, xmlFile, dateTime):
        self.ProcessActivityXml(activationUuid, xmlFile, dateTime)
        self.ViewActivities(xmlFile)

    def ProcessActivityXml(self, activationUuid, xmlFile, dateTime):
        self.SetCurrentTime(dateTime)

        xmlFilePath = os.path.join(os.getcwd(), 'test/rodicovskakontrola/{}.xml'.format(xmlFile))
        post = [
            'act=' + activationUuid,
            'distrib=file://' + xmlFilePath
        ]

        definition = {
            'directory': xmlFile,
            'hostpath':  'deploy/cms/sites/activitymon.com/cloud/',
            'host':      'cloud.activitymon.com',
            'uri':       'v1/index.php',
            'post':      post,
            'extension': 'xml',
        }
        self.InvokePhpTest(definition)

    def ActivitiesSettings(self, subDirectory):
        self.Page(
            resource='/cs/aktivity/nastaveni',
            subDirectory=subDirectory
        )

    def ActivitiesApplications(self, subDirectory):
        self.Page(
            resource='/cs/aktivity/aplikace',
            subDirectory=subDirectory
        )

    def ActivitiesWebSites(self, subDirectory):
        self.Page(
            resource='/cs/aktivity/webove-stranky',
            subDirectory=subDirectory
        )
