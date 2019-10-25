from test.phptestrequest import PhpTestRequest

class PhpTest(object):
    def __init__(self, subDirectory):

        self.groupDefinition = {
            'name': subDirectory,
            'hostpath': 'php\\www\\',
            'datetime': '2019-10-17 22:45:00',
            #'authuser': 'keygen',
        }

        self.sessionUuid = None
        self.uuids = None

    def Invoke(self, context):

        self.context = context

        # TODO: execute following script when available
        #print("Preparing testing database for shareit tests...")
        #test.utils.ExecuteSqlScript(context.dbConnectionInfo, 'test', 'test\\shareit\\prepare-test-db.sql')
        pass

    def _ApplyDefinition(self, destination, source):
        for name in source.keys():
            destination[name] = source[name]

    def InvokePhpTest(self, testDefinition):

        # create the test definition as the merge from global context, group test definition and finally the test one
        definition = {}
        self._ApplyDefinition(definition, self.context.definition)
        self._ApplyDefinition(definition, self.groupDefinition)
        self._ApplyDefinition(definition, testDefinition)

        # set session cookie into the test definition
        if self.sessionUuid is not None:
            if 'cookies' in definition:
                definition['cookies'].append('session=' + self.sessionUuid)
            else:
                definition['cookies'] = ['session=' + self.sessionUuid]

        directory = 'test\\{}\\{}'.format(definition['name'], definition['directory'])
        queryString = definition['get'] if 'get' in definition else []
        postData = definition['post'] if 'post' in definition else []
        cookies = definition['cookies'] if 'cookies' in definition else []
        uuids = [] if self.uuids is None else self.uuids
        outputExtension = definition['extension'] if 'extension' in definition else 'htm'
        authUser = definition['authuser'] if 'authuser' in definition else None

        print('{}. {}: '.format(self.context.testCount, directory), end='')
        #print(colored(self.name, 'yellow'))

        # create test object
        test = PhpTestRequest(
            self.context, directory,
            basePath=definition['hostpath'],
            scriptPath=definition['uri'],
            queryString=queryString,
            postData=postData,
            cookies=cookies,
            uuids=uuids,
            outputExtension=outputExtension,
            dateTime=definition['datetime'],
            authUser=authUser
        )
        # TODO: the rest of method should be probably on the context
        self.context.testCount += 1
        test.Run()
        test.Validate()

        # show test result
        if test.succeeded:
            self.context.successCount += 1
            print('success')
        else:
            self.context.failureCount += 1
            print('failure')
            print('\n'.join(test.errorOutput))

        # test cleanup
        self.uuids = None

    def PrepareUuids(self, uuids):
        if self.uuids is None:
            self.uuids = []
        self.uuids.extend(uuids)

    def SessionUuid(self, sessionUuid):
        self.sessionUuid = sessionUuid

    def HostPath(self, hostPath):
        self.groupDefinition['hostpath'] = hostPath

    def LoginAsAdmin(self, subDirectory='admin_login'):

        definition = {
            'directory': subDirectory,
            'hostpath': 'php\\www\\',
            'uri':       'user.php',
            'post':      [
                'action=login',
                'user=info@activitymon.com',
                'password=info@activitymon.com',
            ],
        }
        self.InvokePhpTest(definition)

    def Logout(self, subDirectory='logout'):
        definition = {
            'directory': subDirectory,
            'hostpath': 'php\\www\\',
            'uri':       'user.php',
            'get':       [
                'action=logout',
            ],
        }
        self.InvokePhpTest(definition)

    def DeleteTestPurchases(self, subDirectory='admin_deletetests'):
        definition = {
            'directory': subDirectory,
            'hostpath': 'php\\www\\',
            'uri':       'page.php',
            'get':       [
                'path=administrace/objednavky',
                'action=deltests',
            ],
        }
        self.InvokePhpTest(definition)
