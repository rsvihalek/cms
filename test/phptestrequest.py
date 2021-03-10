import os
from os import path
import re
import xml.dom.minidom

import test.comparator
import test.utils

class PhpTestRequest(object):

    def __init__(self, context, directory, basePath, method, scheme, requestUri, scriptPath, queryString, postData,
        files, cookies, uuids, outputExtension, dateTime, authUser, userAgent, host, referer, remoteAddr, validateRequest,
        validateResponseXml):

        self.requestId = None
        self.context = context
        self.directory = directory
        self.basePath = basePath
        self.method = method
        self.scheme = scheme
        self.requestUri = requestUri
        self.scriptPath = scriptPath
        self.queryString = queryString
        self.postData = postData
        self.files = files
        self.cookies = cookies
        self.uuids = uuids
        self.dateTime = dateTime
        self.authUser = authUser
        self.userAgent = userAgent
        self.host = host
        self.referer = referer
        self.remoteAddr = remoteAddr
        self.outputExtension = outputExtension
        self.validateRequest = validateRequest
        self.validateResponseXml = validateResponseXml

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
        if self.validateRequest:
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
            '--method', self.method,
            '--scheme', self.scheme,
            '--requesturi', self.requestUri,
            '--path', self.testPath,
            '--curtime', '"{}"'.format(self.dateTime),
            '--host', '"{}"'.format(self.host),
            '--referer', '"{}"'.format(self.referer),
            '--remoteaddr', '"{}"'.format(self.remoteAddr),
        ]
        self._AppendCmdLineArgs(cmdLineArgs, 'get', self.queryString)
        self._AppendCmdLineArgs(cmdLineArgs, 'post', self.postData)
        self._AppendCmdLineArgs(cmdLineArgs, 'file', self.files)
        self._AppendCmdLineArgs(cmdLineArgs, 'cookie', self.cookies)
        self._AppendCmdLineArgs(cmdLineArgs, 'uuid', self.uuids)

        if self.authUser is not None:
            cmdLineArgs.extend([
                '--authuser', self.authUser
            ])
        if self.userAgent is not None:
            cmdLineArgs.extend([
                '--useragent', '"{}"'.format(self.userAgent)
            ])

        cmdLine = ' '.join(cmdLineArgs)

        cmdLineFileName = os.path.join(self.directory, 'cmdline.nocompare.generated.txt')
        open(cmdLineFileName, 'wt', encoding='utf-8').write(cmdLine)

        # invoke created PHP command line
        self.errorOutput.append('  ' + cmdLine)
        test.utils.ExecuteCmdLine(
            cmdLine,
            currentDirectory=self.basePath,
            outputFilePath=self.outputGenerated,
            errorsFilePath=self.errors
        )

    def ValidateDbLogs(self):

        self.context.dbConnection.commit()

        # obtain id of the last performed request
        sql = 'SELECT sr.Resource, sr.Post, sr.Cookies FROM SiteRequest sr ' \
              'WHERE sr.Id={}'.format(self.requestId)
        cursor = self.context.dbConnection.cursor()
        cursor.execute(sql)
        request = cursor.fetchone()
        if request is None:
            self.context.dbConnection.commit()
            
            self.errorOutput.append('  !!! No request record found')
            self.succeeded = False
            return

        # TODO: validate record data

        # obtain all error records
        recordsFile = os.path.join(self.directory, 'db-errors.generated.txt')
        sql = 'SELECT Severity, Text FROM SiteRequestLog WHERE (RequestId={}) AND (Severity>={}) ORDER BY Id ASC'.format(
            self.requestId, 3
        )
        cursor = self.context.dbConnection.cursor()
        cursor.execute(sql)
        errors = cursor.fetchall()
        if len(errors) > 0:
            records = []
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

                records.append('{} ({}): {}'.format(
                    severityName[severity], severity, text
                ))

            open(recordsFile, 'wt').writelines(records)
        else:
            if os.path.exists(recordsFile):
                os.unlink(recordsFile)

        self.context.dbConnection.commit()
        
    def ValidateOutput(self):

        # check if stored output contains same data as the real one
        if not self.requestId is None:
            dumpFile = 'deploy/dump/responses/{}.htm'.format(self.requestId)
            if os.path.exists(dumpFile):
                dumpFileContent = open(dumpFile, 'rb').read()
                outputFileContent = open(self.outputGenerated, 'rb').read()
                if not outputFileContent == dumpFileContent:
                    self.errorOutput.append('  !!! Stored output does not match the real one')
                    self.succeeded = False
            else:
                self.errorOutput.append('  !!! There is no stored output')
                self.succeeded = False

        if self.validateResponseXml:
            try:
                if self.outputExtension == 'htm' or self.outputExtension == 'xml':
                    lines = open(self.outputGenerated, 'r', encoding='utf-8').readlines()[1:]

                    xmlOutput = "".join(lines)
                    if len(xmlOutput) > 0:
                        xmlOutput = xmlOutput.replace('&nbsp;', '')
                        xmlOutput = xmlOutput.replace('&copy;', '(c)')
                        xmlOutput = xmlOutput.replace('&reg;', '(r)')
                        xmlOutput = xmlOutput.replace('script async', 'script')
                        xmlOutput = xmlOutput.replace(' checked />', '/>')
                        xmlOutput = xmlOutput.replace(' selected>', '>')
                        xmlOutput = xmlOutput.replace('&aacute;', 'á')
                        xmlOutput = xmlOutput.replace('&iacute;', 'í')
                        xmlOutput = xmlOutput.replace('&scaron;', 'š')

                        root = xml.dom.minidom.parseString(xmlOutput)
                        self.ValidateTags(root, 'a', 'href')
                        self.ValidateTags(root, 'img', 'src')
                        self.ValidateTags(root, 'form', 'action')

            except xml.parsers.expat.ExpatError as e:
                self.errorOutput.append('  !!! XML parsing failed:' + str(e))
                self.succeeded = False

    def ValidateTags(self, doc, tag, attribute):
        nodes = doc.getElementsByTagName(tag)

        for node in nodes:
            if attribute in node.attributes:
                link = node.attributes[attribute].nodeValue

                if len(link) == 0:
                    self.errorOutput.append('  !!! Empty link: {} tag, {} attribute'.format(tag, attribute))
                    self.succeeded = False

    def Validate(self):

        # check for the errors.txt file - for success it should be empty
        if path.exists(self.errors) and path.getsize(self.errors) > 0:
            self.errorOutput.append('  !!! There were some errors/warnings during the script processing:')
            with open(self.errors, "r") as file:
                self.errorOutput.extend(file.read().splitlines())
            self.succeeded = False

        # check database logs for failures
        if self.validateRequest:
            self.ValidateDbLogs()

        # compare generated output with the expected one
        self.CompareGenerateFiles(self.directory)

        # validate script output
        self.ValidateOutput()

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
