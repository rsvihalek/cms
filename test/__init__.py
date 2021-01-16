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
    folder = 'deploy/cache/twig'
    for filename in os.listdir(folder):
        file_path = os.path.join(folder, filename)
        if os.path.isdir(file_path):
            shutil.rmtree(file_path)

def EmptyDirectory(directory):
    print('Removing {} directory content...'.format(directory))
    for filename in os.listdir(directory):
        if not filename == '.gitignore':
            file_path = os.path.join(directory, filename)
            os.remove(file_path)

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
    EmptyDirectory('deploy/cache/sites')
    EmptyDirectory('deploy/dump/responses')
    EmptyDirectory('deploy/dump/failed')
    EmptyDirectory('deploy/dump/success')
    EmptyDirectory('deploy/backup')
    EmptyDirectory('deploy/temp')
    print()
    
    # setup database for the test
    if setupDb:
        InvokeTestGroup(context, 'setupdb')

    test.databases.PrepareTestDb(dbConnectionInfo)
    
    testGroups = [
        'admin', # this test should be the first because of the logs page
        'anonymous',
        'session',
        'account',
        'accounting',
        'cart',
        'shop',
        'cron',
        'shareit',
        'api',
        'go',
        'update',
        'rodicovskakontrola',
        'activities',
        'cloud',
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
