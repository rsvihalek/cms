import os
from os import path
from sys import platform
from importlib import import_module
import shutil

import test.utils
import test.databases
from test.context import Context

def EmptyTwigCache():
    print("Removing TWIG cache content...")
    folder = 'deploy/cache'
    for filename in os.listdir(folder):
        file_path = os.path.join(folder, filename)
        if os.path.isdir(file_path):
            shutil.rmtree(file_path)

def Invoke(dbConnectionInfo, setupDb, tests):

    # obtain path to PHP executable
    if platform == "win32":
        phpPath = os.getcwd() + '/bin/php743/php.exe'
    else:
        phpPath = 'php'

    # create test context
    context = Context(dbConnectionInfo, phpPath)

    print("Removing previously generated files...")
    utils.RemoveGeneratedFiles('test')
    EmptyTwigCache()
    print()
    
    # setup database for the test
    if setupDb:
        InvokeTestGroup(context, 'setupdb')

    test.databases.PrepareTestDb(dbConnectionInfo)
    
    testGroups = [
        'anonymous',
        'session',
        'account',
        'accounting',
        'activities',
        'admin',
        'cart',
        'shop',
        'cron',
        'shareit',
        'api',
        'cloud',
        'go',
        'update',
        'networica',
        'emulatorica',
    ]
    if tests is None:
        tests = testGroups

    print("Starting tests...")

    for group in testGroups:
        if group in tests:
            InvokeTestGroup(context, group)

    context.EndOfTest()

def InvokeTestGroup(context, group):
    print('{} tests'.format(group))

    testModule = import_module('test.' + group)
    testModule.tests.Invoke(context)
    
    print()
