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
parser.add_argument('--group', dest='tests', action='append', required=False,
                    help='group of tests to be launched')
args = parser.parse_args()

# setup database if allowed
#if args.dbsetup:
#    test.databases.SetupDevelopmentDb(dbConnectionInfo)

# invoke tests
test.Invoke(dbConnectionInfo, args.dbsetup, args.tests)
