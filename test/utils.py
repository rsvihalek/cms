import os
from os import path
import subprocess
import re
import MySQLdb

def ExecuteCmdLine(cmdLine, currentDirectory=None, inputFilePath=None, outputFilePath=None, errorsFilePath=None):

    # obtain input file
    if inputFilePath is None:
        inputFile = None
    else:
        inputFile = open(inputFilePath, "r")

    # obtain output file
    if outputFilePath is None:
        outputFile = None
    else:
        outputFile = open(outputFilePath, "w")

    # obtain error file
    if errorsFilePath is None:
        errorFile = None
    else:
        errorFile = open(errorsFilePath, "w")

    subprocess.run(cmdLine, cwd=currentDirectory, stdin=inputFile, stdout=outputFile, stderr=errorFile, encoding='utf-8')

    if errorFile is not None:
        errorFile.close()
        if path.getsize(errorsFilePath) == 0:
            os.unlink(errorsFilePath)

    # TODO: return command line result

def ExecuteSqlScript(databaseConn, databaseName, scriptPath):

    cmdLineArgs = [
        'mysql',
        '--user=' + databaseConn['user'],
        '--password=' + databaseConn['password'],
        '--database=' + databaseName,
        '-t'
    ]
    cmdLine = ' '.join(cmdLineArgs)
    #print('  ' + cmdLine)
    ExecuteCmdLine(cmdLine, inputFilePath=scriptPath
#                   , outputFilePath='output.txt'
                   )

def RemoveGeneratedFiles(path):
    items = os.listdir(path)
    for item in items:
        itemPath = os.path.join(path, item)
        if os.path.isdir(itemPath):
            RemoveGeneratedFiles(itemPath)
        else:
            if re.match('.*?(.)(generated|diff)(.).*?', item):
                os.unlink(itemPath)

def GeneratedFilesToExpected(path):
    items = os.listdir(path)
    for item in items:
        itemPath = os.path.join(path, item)
        if os.path.isdir(itemPath):
            GeneratedFilesToExpected(itemPath)
        else:
            if re.match('.*?(.)generated(.).*?', item) and not re.match('.*?(.)nocompare(.).*?', item):
                expectedFile = itemPath.replace('.generated.', '.expected.')
                if os.path.exists(expectedFile):
                    os.unlink(expectedFile)
                os.rename(itemPath, expectedFile)

def EmptyDatabase(databaseConn, databaseName):

    dbconn = MySQLdb.connect(host=databaseConn['host'], user=databaseConn['user'], password=databaseConn['password'], database=databaseName)
    dbconn.encoding = 'utf-8'
    dbconn.autocommit = False

    cursor = dbconn.cursor()
    sql = 'SELECT table_name FROM information_schema.tables WHERE table_schema = \'' + databaseName + '\''
    cursor.execute(sql)
    tables = cursor.fetchall()

    for table in tables:
        sql = 'DROP TABLE ' + table[0]
        #print('  ' + sql)
        cursor.execute(sql)

    sql = 'SELECT name FROM mysql.proc WHERE db = \'' +  databaseName + '\' AND type = \'PROCEDURE\';'
    cursor.execute(sql)
    procedures = cursor.fetchall()
    for procedure in procedures:
        sql = 'DROP PROCEDURE ' + procedure[0]
        print('  ' + sql)
        cursor.execute(sql)

    sql = 'SELECT name FROM mysql.proc WHERE db = \'' +  databaseName + '\' AND type = \'FUNCTION\';'
    cursor.execute(sql)
    procedures = cursor.fetchall()
    for procedure in procedures:
        sql = 'DROP FUNCTION ' + procedure[0]
        print('  ' + sql)
        cursor.execute(sql)

    dbconn.commit()

def SetupDb(dbConnectionInfo):

    databases = {
        'actmon':      'test',
        'actmoncloud': 'testcloud',
    }

    for database in databases:
        testingDb = databases[database]

        # cleanup previous database
        print('Seting up database {} ({})...'.format(testingDb, database))
        print('  Removing previous database content...')
        EmptyDatabase(dbConnectionInfo, testingDb)

        # setup production database
        print('  Setting up production data...')
        ExecuteSqlScript(dbConnectionInfo, testingDb, 'test\\databases\\{}\\production.sql'.format(database))

        # apply development database changes
        print('  Applying development database changes...')
        ExecuteSqlScript(dbConnectionInfo, testingDb, 'test\\databases\\{}\\to-development.sql'.format(database))

        print()
