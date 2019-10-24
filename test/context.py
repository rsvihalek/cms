import os
from os import path
import re
import MySQLdb

import test.comparator
import test.utils

class PhpTest(object):

    def __init__(self, context, directory, basePath, scriptPath, queryString, postData, cookies, uuids,
        outputExtension, dateTime, authUser):

        self.context = context
        self.directory = directory
        self.basePath = basePath
        self.scriptPath = scriptPath
        self.queryString = queryString
        self.postData = postData
        self.cookies = cookies
        self.uuids = uuids
        self.dateTime = dateTime
        self.authUser = authUser

        self.succeeded = True
        self.errorOutput = []

        # create namea of files to wotk with
        self.outputGenerated = os.path.join(self.directory, 'output.generated.' + outputExtension)
        self.outputExpected = os.path.join(self.directory, 'output.expected.' + outputExtension)
        self.errors = os.path.join(self.directory, 'errors.generated.txt')

    def _AppendCmdLineArgs(self, cmdLineArgs, argName, args):
        for arg in args:
            cmdLineArgs.append('--{}'.format(argName))
            cmdLineArgs.append('"{}"'.format(arg))

    def Run(self):

        self.testPath = os.path.join(os.getcwd(), self.directory)

        # obtain request id
        cursor = self.context.dbConnection.cursor()
        sql = 'SELECT MAX(Id) FROM SiteRequest'
        cursor.execute(sql)
        self.requestId = cursor.fetchone()[0]
        if self.requestId is None:
            self.requestId = 1
        else:
            self.requestId += 1

        # create command line to generate PHP script output
        cmdLineArgs = [
            self.context.phpPath, self.scriptPath,
            '--path', self.testPath,
            '--curtime', '"{}"'.format(self.dateTime),
        ]
        self._AppendCmdLineArgs(cmdLineArgs, 'get', self.queryString)
        self._AppendCmdLineArgs(cmdLineArgs, 'post', self.postData)
        self._AppendCmdLineArgs(cmdLineArgs, 'cookie', self.cookies)
        self._AppendCmdLineArgs(cmdLineArgs, 'uuid', self.uuids)
        if self.authUser is not None:
            cmdLineArgs.extend([
                '--authuser', self.authUser
            ])
        cmdLine = ' '.join(cmdLineArgs)

        # invoke created PHP command line
        self.errorOutput.append('  ' + cmdLine)
        test.utils.ExecuteCmdLine(
            cmdLine,
            currentDirectory=self.basePath,
            outputFilePath=self.outputGenerated,
            errorsFilePath=self.errors
        )

    def ValidateDbLogs(self):

        # obtain id of the last performed request
        cursor = self.context.dbConnection.cursor()
        sql = 'SELECT Resource, QueryString, Post, Cookies FROM SiteRequest WHERE Id={}'.format(self.requestId)
        cursor.execute(sql)
        request = cursor.fetchone()
        if request is None:
            self.errorOutput.append('  !!! No request record found')
            self.succeeded = False
            return

        # TODO: validate record data

        # obtain all error records
        sql = 'SELECT Severity, Text FROM SiteRequestLog WHERE (RequestId={}) AND (Severity>={})'.format(
            self.requestId, 3
        )
        cursor.execute(sql)
        errors = cursor.fetchall()
        if len(errors) > 0:
            self.errorOutput.append('  !!! Database contains error records:')
            self.succeeded = False

            for error in errors:
                severity = error[0]
                text =     error[1]

                # TODO: move this dictionary to some common place
                severityName = {
                    0: 'debug2',
                    1: 'debug',
                    2: 'information',
                    3: 'warning',
                    4: 'error',
                    5: 'critical',
                }

                self.errorOutput.append('Request {}, {} ({}): {}'.format(
                    self.requestId, severityName[severity], severity, text
                ))

    def Validate(self):

        # check for the errors.txt file - for success it should be empty
        if path.exists(self.errors) and path.getsize(self.errors) > 0:
            self.errorOutput.append('  !!! There were some errors/warnings during the script processing:')
            with open(self.errors, "r") as file:
                self.errorOutput.extend(file.read().splitlines())
            self.succeeded = False

        # check database logs for failures
        self.ValidateDbLogs()

        # compare generated output with the expected one
        self.CompareGenerateFiles(self.directory)

    def CompareGenerateFiles(self, path):
        expectedFiles = []
        generatedFiles = []

        items = os.listdir(path)
        for item in items:
            itemPath = os.path.join(path, item)
            if os.path.isdir(itemPath):
                self.CompareGenerateFiles(itemPath)
            else:
                if re.match('.*?(.)expected(.).*?', item):
                    expectedFiles.append(itemPath)
                if re.match('.*?(.)generated(.).*?', item):
                    generatedFiles.append(itemPath)

        for expectedFile in expectedFiles:
            generatedFile = expectedFile.replace('.expected.', '.generated.')
            if generatedFile in generatedFiles:

                comparator = test.comparator.Get(expectedFile, generatedFile)
                comparator.Compare()
                if comparator.filesDifferent:
                    self.succeeded = False
                    self.errorOutput.extend(comparator.details)

                generatedFiles.remove(generatedFile)
            else:
                self.errorOutput.append('  !!! Generated file missing: {}'.format(generatedFile))
                self.succeeded = False

        for generatedFile in generatedFiles:
            if not re.match('.*?(.)nocompare(.).*?', generatedFile):
                self.succeeded = False
                self.errorOutput.append('  !!! No expected file for: {}'.format(generatedFile))

class Context(object):

    def __init__(self, dbConnectionInfo, phpPath):
        self.phpPath = phpPath

        # create database connection
        self.dbConnectionInfo = dbConnectionInfo
        self.dbConnection = MySQLdb.connect(
            host=dbConnectionInfo['host'],
            user=dbConnectionInfo['user'], password=dbConnectionInfo['password'],
            database=dbConnectionInfo['database']
        )
        self.dbConnection.encoding = 'utf-8'

        # global definitions
        self.definition = {
            'hostpath': 'php\\www\\',
            'datetime': '2019-10-17 22:45:00',
        }

        self.testCount = 0
        self.successCount = 0
        self.failureCount = 0

    def InvokeTest(self, testDefinition):

        directory = 'test\\{}\\{}'.format(testDefinition['name'], testDefinition['directory'])
        queryString = testDefinition['get'] if 'get' in testDefinition else []
        postData = testDefinition['post'] if 'post' in testDefinition else []
        cookies = testDefinition['cookies'] if 'cookies' in testDefinition else []
        uuids = testDefinition['uuid'] if 'uuid' in testDefinition else []
        outputExtension = testDefinition['extension'] if 'extension' in testDefinition else 'htm'
        authUser = testDefinition['authuser'] if 'authuser' in testDefinition else None

        print('{}. {}: '.format(self.testCount, directory), end='')
        #print(colored(self.name, 'yellow'))

        # create test object
        test = PhpTest(
            self, directory,
            basePath=testDefinition['hostpath'],
            scriptPath=testDefinition['uri'],
            queryString=queryString,
            postData=postData,
            cookies=cookies,
            uuids=uuids,
            outputExtension=outputExtension,
            dateTime=testDefinition['datetime'],
            authUser=authUser
        )
        test.Run()
        test.Validate()

        # show test result
        if test.succeeded:
            self.successCount += 1
            print('success')
        else:
            self.failureCount += 1
            print('failure')
            print('\n'.join(test.errorOutput))

    def _ApplyDefinition(self, destination, source):
        for name in source.keys():
            destination[name] = source[name]

    def InvokeTests(self, testGroupDefinition, testDefinitions):

        print('{} tests'.format(testGroupDefinition['name']))

        for testDefinition in testDefinitions:
            self.testCount += 1

            definition = {}
            self._ApplyDefinition(definition, self.definition)
            self._ApplyDefinition(definition, testGroupDefinition)
            self._ApplyDefinition(definition, testDefinition)

            self.InvokeTest(definition)
 
        print()
