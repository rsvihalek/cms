import os
from os import path
from importlib import import_module
import shutil

import test.utils
import test.databases
from test.context import Context

def EmptyTwigCache():
    print("Removing TWIG cache content...")
    folder = 'php/twig/cache'
    for filename in os.listdir(folder):
        file_path = os.path.join(folder, filename)
        if os.path.isfile(file_path) or os.path.islink(file_path):
            os.unlink(file_path)
        elif os.path.isdir(file_path):
            shutil.rmtree(file_path)

def Invoke(dbConnectionInfo, tests):

    # obtain path to PHP executable
    phpPath = os.getcwd() + '\\bin\\php722\\php.exe'

    # create test context
    context = Context(dbConnectionInfo, phpPath)

    print("Removing previously generated files...")
    utils.RemoveGeneratedFiles('test')
    EmptyTwigCache()
    print()
    
    test.databases.PrepareTestDb(dbConnectionInfo)
    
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
