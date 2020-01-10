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

    def Go(self, destination, language):
        subDirectory = '{}_{}'.format(destination, language)

        definition = {
            'directory': subDirectory,
            'hostpath':  'php\\sites\\go.activitymon.com\\',
            'uri':       'index.php',
            'get':       [
                'to=' + destination,
                'lang=' + language,
            ],
        }
        self.InvokePhpTest(definition)
