import os
from os import path
from importlib import import_module
import MySQLdb

import test.utils
from test.context import Context

def Invoke(dbConnectionInfo, tests):

    # obtain path to PHP executable
    phpPath = os.getcwd() + '\\bin\\php722\\php.exe'

    basePath = 'php\\www\\'

    # create test context
    context = Context(dbConnectionInfo, phpPath, basePath)

    print("Removing previously generated files...")
    utils.RemoveGeneratedFiles('test')
    print()
    
    print("Preparing testing database...")
    utils.ExecuteSqlScript(dbConnectionInfo, 'test', 'test\\prepare-test-db.sql')
    print()
    
    testGroups = [
        'anonymous',
        'account',
        'admin',
        'shop',
        'cron',
        #'shareit',
    ]
    if tests is None:
        tests = testGroups

    print("Starting tests...")

    for group in testGroups:
        if group in tests:
            testModule = import_module('test.' + group)
            testModule.Invoke(context)

    if context.failureCount > 0:
        print('!!! {} test(s) failed, {} tests succeeded'.format(context.failureCount, context.successCount))
    else:
        print('All tests were executed successfully...')
