import os
from os import path
import re
import difflib
import MySQLdb

import test.utils

class PhpTest(object):

    def __init__(self, name, context, scriptPath, queryString, postData, cookies, uuids, outputExtension):

        self.name = name
        self.context = context
        self.scriptPath = scriptPath
        self.queryString = queryString
        self.postData = postData
        self.cookies = cookies
        self.uuids = uuids

        self.succeeded = True

        # create namea of files to wotk with
        self.outputGenerated = os.path.join(self.name, 'output.generated.' + outputExtension)
        self.outputExpected = os.path.join(self.name, 'output.expected.' + outputExtension)
        self.errors = os.path.join(self.name, 'errors.generated.txt')

    def _AppendCmdLineArgs(self, cmdLineArgs, argName, args):
        for arg in args:
            cmdLineArgs.append('--{}'.format(argName))
            cmdLineArgs.append(arg)

    def Run(self):

        self.testPath = os.path.join(os.getcwd(), self.name)

        # create command line to generate PHP script output
        cmdLineArgs = [
            self.context.phpPath, self.scriptPath,
            '--path', self.testPath
        ]
        self._AppendCmdLineArgs(cmdLineArgs, 'get', self.queryString)
        self._AppendCmdLineArgs(cmdLineArgs, 'post', self.postData)
        self._AppendCmdLineArgs(cmdLineArgs, 'cookie', self.cookies)
        self._AppendCmdLineArgs(cmdLineArgs, 'uuid', self.uuids)
        cmdLine = ' '.join(cmdLineArgs)

        # invoke created PHP command line
        print(self.name)
        #print(colored(self.name, 'yellow'))
        print('  ' + cmdLine)
        test.utils.ExecuteCmdLine(
            cmdLine,
            currentDirectory=self.context.basePath,
            outputFilePath=self.outputGenerated,
            errorsFilePath=self.errors
        )

    def ValidateDbLogs(self):

        # obtain id of the last performed request
        cursor = self.context.dbConnection.cursor()
        sql = 'SELECT MAX(Id) FROM SiteRequest'
        cursor.execute(sql)
        requestId = cursor.fetchone()[0]

        # obtain all error records
        sql = 'SELECT Severity, Text FROM SiteRequestLog WHERE (RequestId={}) AND (Severity>={})'.format(
            requestId, 3
        )
        cursor.execute(sql)
        errors = cursor.fetchall()
        if len(errors) > 0:
            print('  !!! Database contains error records:')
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

                print('Request {}, {} ({}): {}'.format(
                    requestId, severityName[severity], severity, text
                ))

    def Validate(self):

        # check database logs for failures
        self.ValidateDbLogs()

        # check for the errors.txt file - for success it should be empty
        if path.exists(self.errors) and path.getsize(self.errors) > 0:
            print('  !!! There were some errors/warnings during the script processing:')
            with open(self.errors, "r") as file:
                print(file.read())
            self.succeeded = False

        # compare generated output with the expected one
        self.CompareGenerateFiles(self.name)

        if self.succeeded:
            print('  Success')
            #print('  ' + colored('Success', 'green'))
        else:
            print('  Failure')
            #print('  ' + colored('Failure', 'red'))

        print()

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

                # compare text files content
                _, extension = os.path.splitext(generatedFile)
                extension.lower()
                if extension == '.htm' or extension == '.txt':
                    expectedContent = open(expectedFile, 'r', encoding='utf-8').readlines()
                    generatedContent = open(generatedFile, 'r', encoding='utf-8').readlines()
                    unifiedDiff = difflib.unified_diff(expectedContent, generatedContent)
                    diffContent = []
                    for line in unifiedDiff:
                        diffContent.append(line)

                    if len(diffContent) > 0:
                        print('  !!! Text files are different: {}, {}'.format(expectedFile, generatedFile))
                        print(''.join(diffContent))
                        self.succeeded = False

                        # create diff file
                        diffFile, _ = os.path.splitext(expectedFile.replace('.expected.', '.diff.'))
                        open(diffFile + '.txt', 'w', encoding='utf-8').writelines(diffContent)
                
                else:
                    # compare binary files
                    if os.path.getsize(expectedFile) == os.path.getsize(generatedFile):
                        expectedContent = open(expectedFile, 'rb').read()
                        generatedContent = open(generatedFile, 'rb').read()
                        if extension == '.pdf':
                            expectedContent = expectedContent[:-512]
                            generatedContent = generatedContent[:-512]
                        if expectedContent != generatedContent:
                            self.succeeded = False
                    else:
                        self.succeeded = False

                    if not self.succeeded:
                        print('  !!! Binary files are different: {}, {}'.format(expectedFile, generatedFile))

                generatedFiles.remove(generatedFile)
            else:
                print('  !!! Generated file missing: {}'.format(generatedFile))
                self.succeeded = False

        if len(generatedFiles) > 0:
            self.succeeded = False
            for generatedFile in generatedFiles:
                print('  !!! No expected file for: {}'.format(generatedFile))

class Context(object):

    def __init__(self, dbConnectionInfo, phpPath, basePath):
        self.phpPath = phpPath
        self.basePath = basePath

        # create database connection
        self.dbConnectionInfo = dbConnectionInfo
        self.dbConnection = MySQLdb.connect(
            host=dbConnectionInfo['host'],
            user=dbConnectionInfo['user'], password=dbConnectionInfo['password'],
            database=dbConnectionInfo['database']
        )
        self.dbConnection.encoding = 'utf-8'

        self.successCount = 0
        self.failureCount = 0

    def InvokeTest(self, testDefinition, testsSubDirectory):

        directory = 'test\\{}\\{}'.format(testsSubDirectory, testDefinition['directory'])
        uri = testDefinition['uri']
        queryString = testDefinition['get'] if 'get' in testDefinition else []
        postData = testDefinition['post'] if 'post' in testDefinition else []
        cookies = testDefinition['cookies'] if 'cookies' in testDefinition else []
        uuids = testDefinition['uuid'] if 'uuid' in testDefinition else []
        outputExtension = testDefinition['extension'] if 'extension' in testDefinition else 'htm'

        # create test object
        test = PhpTest(directory, self, uri, queryString, postData, cookies, uuids, outputExtension)
        test.Run()
        test.Validate()

    def InvokeTests(self, testsSubDirectory, testDefinitions):

        for testDefinition in testDefinitions:
            self.InvokeTest(testDefinition, testsSubDirectory)
 