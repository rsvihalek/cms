import test

# TODO: move the database connection info into some shared file
dbConnectionInfo = {
    'host': 'localhost',
    'user': 'actmontest',
    'password': 'actmontest',
    'database': 'test',
}

# invoke tests
test.Invoke(dbConnectionInfo)
#Test()
