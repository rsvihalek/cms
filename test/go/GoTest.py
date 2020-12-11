from test.phptest import PhpTest

class GoTest(PhpTest):
    def __init__(self):
        super(GoTest, self).__init__('go')

        self.groupDefinition['host'] = 'go.activitymon.com'

    def _Invoke(self, context):

        destinations = [
            'buynow',
            'activation',
            'news',
            'contact',

            'download-parental',
            'install-parental',
            'install-home', # alias for obsolete versions

            'download-commercial',
            'install-commercial',
        ]

        languages = [
            ['cz', 'cs'],
            ['cs', 'cs'],
            ['en', 'en'],
        ]

        for destination in destinations:

            for spec in languages:
                language = spec[0]
                prefix = spec[1]

                self.Go(destination, language, prefix, site='go.activitymon.com')

        for destination in destinations:

            for spec in languages:
                language = spec[0]
                prefix = spec[1]

                self.Go(destination, language, prefix, site='redirect.activitymon.com')

        # try SQL injection
        for injection in context.sqlInjection:
            self.GoRaw('unknown', injection, injection)

    def Go(self, destination, language, dirPrefix, site):
        subDirectory = '{}-{}'.format(dirPrefix, destination)
        self.GoRaw(subDirectory, destination, language, site)

    def GoRaw(self, subDirectory, destination, language, site='go.activitymon.com'):

        definition = {
            'directory': subDirectory,
            'hostpath':  'deploy/cms/sites/activitymon.com/go/',
            'host':      site,
            'uri':       'index.php',
            'get':       [
                'to=' + destination,
                'lang=' + language,
            ],
        }
        self.InvokePhpTest(definition)
