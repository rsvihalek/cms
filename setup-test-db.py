import MySQLdb
import os
from os import path
import subprocess
#from termcolor import colored, cprint

import test.utils

# TODO: move the database connection info into some shared file
dbConnectionInfo = {
    'host': 'localhost',
    'user': 'actmontest',
    'password': 'actmontest',
    #'database': 'test',
}

def EmptyDatabase(databaseConn, databaseName):

    dbconn = MySQLdb.connect(host=databaseConn['host'], user=databaseConn['user'], password=databaseConn['password'], database='test')
    dbconn.encoding = 'utf-8'
    dbconn.autocommit = False

    cursor = dbconn.cursor()
    sql = 'SELECT table_name FROM information_schema.tables WHERE table_schema = \'' + databaseName + '\''
    cursor.execute(sql)
    tables = cursor.fetchall()

    for table in tables:
        sql = 'DROP TABLE ' + table[0]
        print('  ' + sql)
        cursor.execute(sql)
    dbconn.commit()

# cleanup previous database
print('Cleaning testing database...')
EmptyDatabase(dbConnectionInfo, 'test')
print()

# setup production database
print('Setting up testing database with production data...')
test.utils.ExecuteSqlScript(dbConnectionInfo, 'test', 'test\\production-db.sql')
print()

# apply development database changes
print("Applying development database changes...")
test.utils.ExecuteSqlScript(dbConnectionInfo, 'test', 'test\\alter-production-to-development.sql')
print()
