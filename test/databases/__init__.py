import MySQLdb

import test.utils

list = {
    'actmon':      'test',
    'actmoncloud': 'testcloud',
}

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

def SetupDevelopmentDb(dbConnectionInfo):

    for database in list:
        testingDb = list[database]

        # cleanup previous database
        print('Seting up database {} ({})...'.format(testingDb, database))
        print('  Removing previous database content...')
        EmptyDatabase(dbConnectionInfo, testingDb)

        # setup production database
        print('  Setting up production data...')
        test.utils.ExecuteSqlScript(dbConnectionInfo, testingDb, 'test\\databases\\{}\\production.sql'.format(database))

        # apply development database changes
        print('  Applying development database changes...')
        test.utils.ExecuteSqlScript(dbConnectionInfo, testingDb, 'test\\databases\\{}\\to-development.sql'.format(database))

        print()

def PrepareTestDb(dbConnectionInfo):
    print("Preparing testing databases...")

    for database in list:
        testingDb = list[database]
        test.utils.ExecuteSqlScript(dbConnectionInfo, testingDb, 'test\\databases\\{}\\to-test.sql'.format(database))

    print()
