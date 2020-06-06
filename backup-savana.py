from ftplib import FTP

class Cloud(object):

    def __init__(self):
        self._ftp = None

    def Backup(self):

        # create FTP connection
        self._ftp = FTP()
        self._ftp.connect('activitymon.com')
        self._ftp.login('rsvihalek', 'potapec')

        self._ftp.cwd('production/backup')

        items = []
        self._ftp.retrlines('LIST', items.append) 
        items = map(str.split, items)

        files = []
        directories = []
        for item in items:
            if item[0][0] == '-':
                files.append(item.pop())
            if item[0][0] == 'd':
                directories.append(item.pop())

        #for subDirectory in directories:
        #    self.FtpRemoveDirectory(subDirectory)

        for file in files:
            filePath = '/home/svihalek/backup/{}'.format(file)

            print('Downloading {}...'.format(file))
            self._ftp.retrbinary("RETR " + file, open(filePath, 'wb').write)
            self._ftp.delete(file)

        self._ftp.quit()

cloud = Cloud()
cloud.Backup()
