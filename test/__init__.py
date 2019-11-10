import os
from os import path
from importlib import import_module
import MySQLdb

import test.utils
from test.context import Context

def Invoke(dbConnectionInfo, tests):

    # obtain path to PHP executable
    phpPath = os.getcwd() + '\\bin\\php722\\php.exe'

    # create test context
    context = Context(dbConnectionInfo, phpPath)

    print("Removing previously generated files...")
    utils.RemoveGeneratedFiles('test')
    print()
    
    print("Preparing testing databases...")
    # TODO: share the list of databases with database setup
    utils.ExecuteSqlScript(dbConnectionInfo, 'test', 'test\\prepare-test-db.sql')
    print()
    
    testGroups = [
        'anonymous',
        'account',
        'admin',
        'shop',
        'cron',
        'shareit',
        'api',
        'cloud',
        'go',
        'update',
    ]
    if tests is None:
        tests = testGroups

    print("Starting tests...")

    for group in testGroups:
        if group in tests:
            print('{} tests'.format(group))

            testModule = import_module('test.' + group)
            testModule.tests.Invoke(context)
            
            print()

    if context.failureCount > 0:
        print('!!! {} test(s) failed, {} tests succeeded'.format(context.failureCount, context.successCount))
        print('\n'.join(context.failedTests))
    else:
        print('All tests were executed successfully...')
