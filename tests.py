import argparse

import test

# TODO: move the database connection info into some shared file
dbConnectionInfo = {
    'host': 'localhost',
    'user': 'actmontest',
    'password': 'actmontest',
    'database': 'test',
}

parser = argparse.ArgumentParser(description='ActivityMon website test suite')
parser.add_argument('--nodbsetup', dest='dbsetup', action='store_false', required=False,
                    help='supress the testing database setup steps')
args = parser.parse_args()

# setup database if allowed
if 'dbsetup' in args and args.dbsetup:
    test.utils.SetupDb(dbConnectionInfo)

# invoke tests
test.Invoke(dbConnectionInfo)
#Test()
