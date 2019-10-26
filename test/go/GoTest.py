from test.phptest import PhpTest

class GoTest(PhpTest):
    def __init__(self):
        super(GoTest, self).__init__('go')

    def Invoke(self, context):
        super(GoTest, self).Invoke(context)

        self.Go('buynow', 'cz', 'buynow_cz')
        self.Go('buynow', 'en', 'buynow_en')

    def Go(self, to, lang, subDirectory):
        definition = {
            'directory': subDirectory,
            'hostpath':  'php\\go\\',
            'uri':       'index.php',
            'get':       [
                'to=' + to,
                'lang=' + lang,
            ],
        }
        self.InvokePhpTest(definition)
