from test.phptest import PhpTest

class AnonymousTest(PhpTest):
    def __init__(self):
        super(AnonymousTest, self).__init__('anonymous')

    def _Invoke(self, context):

        sessionUuid = '473ffa69badb4980987a904c3da021a0'
        self.PrepareSessionUuid(sessionUuid)
        testPageNotFound = {
            'directory': 'page_not_found',
            'uri':       'page.php',
            'uuid':      [sessionUuid],
        }
        self.InvokePhpTest(testPageNotFound)

        self.Home()

        testActivities = {
            'directory': 'activities',
            'uri':       'page.php',
            'get':       [
                'path=aktivity',
            ],
        }
        self.InvokePhpTest(testActivities)

        testOlderEvents = {
            'directory': 'older_events',
            'uri':       'page.php',
            'get':       [
                'path=starsi-udalosti',
            ],
        }
        self.InvokePhpTest(testOlderEvents)
        
        self.Download('download')
        self.Download('download_parental', 'parental')
        self.Download('download_commercial', 'commercial')
        self.Download('download_network', 'network')

        # try hacking parameters
        hackProducts = [
            "-2805' UNION ALL SELECT NULL,NULL,NULL,CONCAT(0x717a6b7871,(CASE WHEN (2190=                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                2190) THEN 1 ELSE 0 END),0x7170786a71)-- OVHq",
            "-9700' UNION ALL SELECT NULL,NULL,NULL,CONCAT(0x717a6b7871,0x4b596d515541524e626d6c494b474c48486f6b6d56616e486c64617658785079726e447773666145,0x7170786a71)-- tStf",
            "-9411' UNION ALL SELECT NULL,NULL,CONCAT(0x717a6b7871,0x7852484f4b4a53556769624e6a4d78576a69596d676d5868476166665a714f62577976736b725173,0x7170786a71),NULL-- rpzS",
            "parental' UNION ALL SELECT CONCAT(0x717a6b7871,0x4c74564368486342736d,0x7170786a71),NULL,NULL,NULL-- RDzP",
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
        for hackProduct in hackProducts:
            self.Download('download', hackProduct)

        testSupport = {
            'directory': 'support',
            'uri':       'support.php',
        }
        self.InvokePhpTest(testSupport)

        testSettings = {
            'directory': 'settings',
            'uri':       'settings.php',
        }
        self.InvokePhpTest(testSettings)

        testLoginForm = {
            'directory': 'login_form',
            'uri':       'user.php',
        }
        self.InvokePhpTest(testLoginForm)

        self.Host('rodicovska-kontrola.cz')
        self.Home('rkcz_summary')

        self.Host('www.rodicovska-kontrola.cz')
        self.Home('wwwrkcz_summary')

    def Download(self, subDirectory, product=None):
        definition = {
            'directory': subDirectory,
            'uri':       'download.php',
        }
        if not product is None:
            definition['get'] = [
                'product=' + product
            ]
        self.InvokePhpTest(definition)
