import os
from os import path
import re
import MySQLdb

import test.utils

class Context(object):

    def __init__(self, dbConnectionInfo, phpPath):
        self.phpPath = phpPath

        # create database connection
        self.dbConnectionInfo = dbConnectionInfo
        self.dbConnection = MySQLdb.connect(
            host=dbConnectionInfo['host'],
            user=dbConnectionInfo['user'], password=dbConnectionInfo['password'],
            database=dbConnectionInfo['database']
        )
        self.dbConnection.encoding = 'utf-8'

        # global definitions
        self.definition = {
            'hostpath': 'php\\sites\\activitymon.com',
            'datetime': '2019-10-17 22:45:00',
        }

        self.testCount = 0
        self.successCount = 0
        self.failureCount = 0
        self.failedTests = []
