from test.phptest import PhpTest

class GoTest(PhpTest):
    def __init__(self):
        super(GoTest, self).__init__('go')

        self.sites = [
            'go.activitymon.com',
            'redirect.activitymon.com',
        ]
        self.groupDefinition['host'] = self.sites[0]
        self.groupDefinition['hostpath'] = 'deploy/cms/sites/activitymon.com/go/'

        self.languages = [
            ['cz', 'cs'],
            ['cs'],
            ['en'],
        ]

    def _Invoke(self, context):

        self.RobotsTxt()

        redirects = {
            'facebook':
            {
                'actual': ['facebook']
            },

            'activation':
            {
                'both': ['activation']
            },

            'buynow':
            {
                'both': ['buynow']
            },

            'buyparental':
            {
                'both': ['buy-parental']
            },

            'buycloud':
            {
                'actual': ['buy-cloud']
            },

            'company':
            {
                'both': ['company']
            },

            'comparison':
            {
                'both': ['comparison']
            },

            'download':
            {
                'both': ['download'],
            },

            'download-parental':
            {
                'both':     ['download-parental'],
                'obsolete': ['download-home'],
            },

            'install-parental':
            {
                'both':     ['install-parental'],
                'obsolete': ['install-home'],
            },

            'download-commercial':
            {
                'both': ['download-commercial']
            },

            'install-commercial':
            {
                'actual':   ['install-commercial'],
                'obsolete': ['install'],
            },

            'support':
            {
                'both':     ['support', 'contact', 'news'],
                'obsolete': ['help'],
            },

            'issue-avast':
            {
                'both':     ['issue-avast'],
                'obsolete': ['issue_avast'],
            },

            'issue-avg':
            {
                'both': ['issue-avg'],
            },

            'issue-cis':
            {
                'both': ['issue-cis'],
            },

            'issue-n360':
            {
                'actual':   ['issue-n360'],
                'obsolete': ['issue_n360'],
            },

            'issue-nav':
            {
                'actual':   ['issue-nav'],
                'obsolete': ['issue_nav', 'issue_nis'],
            },

            'issue-wdf':
            {
                'actual':   ['issue-wdf'],
            },

            # obsolete uninstall surveys
            'uninstall-commercial':
            {
                'obsolete': ['uninstall']
            },

            'uninstall-home':
            {
                'obsolete': ['uninstall-home']
            },

            'uninstall-network':
            {
                'obsolete': ['uninstall-network']
            },
        }
        self.Go(redirects, 'actual')
        self.Go(redirects, 'both')

        self.GoObsolete(redirects, 'both')
        self.GoObsolete(redirects, 'obsolete')

        # try SQL injection
        for injection in context.sqlInjection:
            self.GoObsoleteRaw('unknown', injection, injection, self.sites[1])

    def Go(self, redirects, key):

        for testDirectory, definition in redirects.items():
            if key in definition:
                for redirect in definition[key]:
                    for spec in self.languages:

                        if len(spec) == 1:
                            language = spec[0]

                            uri = '/{}/to/{}'.format(language, redirect)

                            subDirectory = '{}-{}'.format(language, testDirectory)

                            definition = {
                                'additional': uri,
                                'directory':  subDirectory,
                                'hostpath':   'deploy/cms/sites/activitymon.com/go/',
                                'uri':        uri,
                                'script':     'index.php',
                            }
                            self.InvokePhpTest(definition)

    def GoObsolete(self, redirects, key):

        for testDirectory, definition in redirects.items():
            if key in definition:
                for redirect in definition[key]:
                    for site in self.sites:
                        for spec in self.languages:
                            language = spec[0]
                            if len(spec) >= 2:
                                prefix = spec[1]
                            else:
                                prefix = language

                            subDirectory = '{}-{}'.format(prefix, testDirectory)

                            name = '/?to={}&lang={}'.format(redirect, language)

                            self.GoObsoleteRaw(subDirectory, redirect, language, site, name)

    def GoObsoleteRaw(self, subDirectory, redirect, language, site, additional=None):

        definition = {
            'directory':  subDirectory,
            'scheme':     'http',
            'hostpath':   'deploy/cms/sites/activitymon.com/go/',
            'host':       site,
            'uri':        '/',
            'script':     'index.php',
            'get':        [
                'to=' + redirect,
                'lang=' + language,
            ],
        }
        if additional is not None:
            definition['additional'] = additional

        self.InvokePhpTest(definition)
