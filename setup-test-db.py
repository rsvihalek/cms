import MySQLdb
import os
from os import path
import subprocess
#from termcolor import colored, cprint

import test.databases

# TODO: move the database connection info into some shared file
dbConnectionInfo = {
    'host': 'localhost',
    'user': 'actmontest',
    'password': 'actmontest',
    #'database': 'test',
}

test.databases.SetupDevelopmentDb(dbConnectionInfo)
