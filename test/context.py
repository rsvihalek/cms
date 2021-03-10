import os
from os import path
import re
import MySQLdb
import time

import test.utils

class Context(object):

    def __init__(self, dbConnectionInfo, phpPath):
        self.phpPath = phpPath

        self.startTime = time.time()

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
            'method':        'GET',
            'scheme':        'https',
            'hostpath':      'php/sites/activitymon.com/www',
            'datetime':      '2019-10-17 22:45:00',
            'reqvalidation': True,
            'xmlvalidation': True
        }

        self.testCount = 0
        self.successCount = 0
        self.failureCount = 0
        self.failedTests = []

        self.sqlInjection = [
            "-2805' UNION ALL SELECT NULL,NULL,NULL,CONCAT(0x717a6b7871,(CASE WHEN (2190=                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                2190) THEN 1 ELSE 0 END),0x7170786a71)-- OVHq",
            "-9700' UNION ALL SELECT NULL,NULL,NULL,CONCAT(0x717a6b7871,0x4b596d515541524e626d6c494b474c48486f6b6d56616e486c64617658785079726e447773666145,0x7170786a71)-- tStf",
            "-9411' UNION ALL SELECT NULL,NULL,CONCAT(0x717a6b7871,0x7852484f4b4a53556769624e6a4d78576a69596d676d5868476166665a714f62577976736b725173,0x7170786a71),NULL-- rpzS",
            "aktivity' UNION ALL SELECT CONCAT(0x717a6b7871,0x4c74564368486342736d,0x7170786a71),NULL,NULL,NULL-- RDzP",
            "parental' UNION ALL SELECT NULL,NULL,CONCAT(0x717a6b7871,0x495561425659575a6775,0x7170786a71),NULL-- sZmY",
            "parental' UNION ALL SELECT NULL,NULL,NULL,CONCAT(0x717a6b7871,0x57527849677a5878636c,0x7170786a71)-- pfdA",
            "parental' UNION ALL SELECT NULL,CONCAT(0x717a6b7871,0x797357506d4c54724d59,0x7170786a71),NULL,NULL-- IiUk",
            "parental' UNION ALL SELECT CONCAT(0x717a6b7871,0x57434a6c424f426b6f47664346564b6145575361786b4145655a4f65756774504d535068784a6e79,0x7170786a71),NULL,NULL,NULL-- DXiz",
            "parental' UNION ALL SELECT NULL,NULL,CONCAT(0x717a6b7871,0x71524d614b785677786a53655a4d464d6f437043566f647343544c51684d4e68634d796968777a67,0x7170786a71),NULL-- ElPM",
            "parental' UNION ALL SELECT NULL,NULL,NULL,CONCAT(0x717a6b7871,0x486847687047595075715566505779586d6178464970756c666747516947526455464c6165594b63,0x7170786a71)-- JlaG",
            "parental' ORDER BY 5-- Hocc",
            "parental' ORDER BY 4-- TBXS",
            "parental' ORDER BY 6-- tmlH",
            "parental' ORDER BY 10-- jqsa",
            "parental' ORDER BY 8945-- yCdD",
        ]

    def EndOfTest(self):
        if self.failureCount > 0:
            print('!!! {} test(s) failed, {} tests succeeded'.format(self.failureCount, self.successCount))
            print('\n'.join(self.failedTests))
        else:
            elapsedTime = time.time() - self.startTime
            print('All tests were executed successfully in {}...'.format(time.strftime("%H:%M:%S", time.gmtime(elapsedTime))))
