import os
from os import path
import MySQLdb

import test.utils
from test.context import Context

import test.anonymous
import test.account
import test.admin
import test.shop
import test.cron
import test.shareit

def Invoke(dbConnectionInfo):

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
    
    print("Starting tests...")

    anonymous.Invoke(context)
    account.Invoke(context)
    admin.Invoke(context)
    shop.Invoke(context)
    cron.Invoke(context)
    #shareit.Invoke(context)

    if context.failureCount > 0:
        print('!!! {} test(s) failed, {} tests succeeded'.format(context.failureCount, context.successCount))
    else:
        print('All tests were executed successfully...')
