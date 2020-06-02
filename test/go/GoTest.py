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
            'cz',
            'en',
        ]

        for destination in destinations:

            for language in languages:
                self.Go(destination, language)

        for destination in destinations:

            for language in languages:
                self.Go(destination, language, 'redirect.activitymon.com')

        # try SQL injection
        for injection in context.sqlInjection:
            self.GoRaw('unknown', injection, injection)

    def Go(self, destination, language, site='go.activitymon.com'):
        subDirectory = '{}_{}'.format(destination, language)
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
