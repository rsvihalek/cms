from test.phptest import PhpTest
import datetime

class AdminTest(PhpTest):
    def __init__(self):
        super(AdminTest, self).__init__('admin')

        self.invoiceItems = [
            'type',
            'id',
            'varsym',
            'subject',
            'counterparty',
            'accounted',
            'issuedate',
            'vatdate',
            'duedate',
            'currency'
        ]
        for index in range(1, 7):
            item = [
                'label' + str(index),
                'quantity' + str(index),
                'price' + str(index),
                'vat' + str(index),
                'pricevat' + str(index)
            ]
            self.invoiceItems.extend(item)

    def _Invoke(self, context):

        dateTime = datetime.datetime(2020, 4, 8, 16, 6, 51)
        self.SetCurrentTime(dateTime)

        sessionUuid = 'bbb30104c51b4d08a8904a1edb460dc6'
        self.PrepareSessionUuid(sessionUuid)
        self.LoginAsAdmin('login')

        self.Home()
        self.DownloadActivationKeyPdf(
            activationKeyUuid='80a774326f8b46659f56f197b3d108a5',
            subDirectory='actkey-parental'
        )

        self.Page('/cs/administrace', 'summary')

        self.Logs()

        self.WebResources()

        self.Accounts()

        # create new content
        post = [
            'name=TestNew',
            'type=1',
            'script=',
            'parameters=0',
        ]
        self.Page(
            resource='/cs/administrace/obsah',
            subDirectory='content-new',
            action='create',
            post=post
        )
        contentId = 1000

        # do not allow to create content node with same name
        post = [
            'name=TestNew',
            'type=1',
            'script=',
            'parameters=0',
        ]
        self.Page(
            resource='/cs/administrace/obsah',
            subDirectory='content-alreadyexists',
            action='create',
            post=post
        )

        # create czech template
        self.Page(
            resource='/cs/administrace/obsah/sablona/{}/1'.format(contentId),
            subDirectory='content-template'
        )

        post = [
            'title=template title',
            'template=famous template content'
        ]
        self.Page(
            resource='/cs/administrace/obsah/sablona/{}/1'.format(contentId),
            subDirectory='content-template-change',
            action='save',
            post=post
        )

        # before add URI we should receive 404
        self.Page(
            resource='/cs/nova/cesta',
            subDirectory='content-adduri-pre'
        )

        # add URI to the created content node
        post = [
            'uri=nova/cesta',
            'type=1',
            'lang=1',
            'http=',
            'category=1',
        ]
        self.Page(
            resource='/cs/administrace/obsah/uzel/{}'.format(contentId),
            subDirectory='content-adduri',
            action='adduri',
            post=post
        )

        self.Page(
            resource='/cs/nova/cesta',
            subDirectory='content-adduri-post'
        )

        # remove created URI
        post = [
            'path=1000',
        ]
        self.Page(
            resource='/cs/administrace/obsah/uzel/{}'.format(contentId),
            subDirectory='content-remuri',
            action='delpath',
            post=post
        )

        # save content node changes
        post = [
            'name=TestNew',
            'type=2',
            'script=new-script.php',
            'parameters=0',
        ]
        self.Page(
            resource='/cs/administrace/obsah/uzel/{}'.format(contentId),
            subDirectory='content-save',
            action='save',
            post=post
        )

        # remove created template
        post = [
            'template=1000',
        ]
        self.Page(
            resource='/cs/administrace/obsah/uzel/{}'.format(contentId),
            subDirectory='content-remtemplate',
            action='deltemplate',
            post=post
        )

        # create langauge neutral template
        post = [
            'title=neutral title',
            'template=language neutral'
        ]
        self.Page(
            resource='/cs/administrace/obsah/sablona/{}/0'.format(contentId),
            subDirectory='content-template-change2',
            action='save',
            post=post
        )

        post = [
            'template=1001',
        ]
        self.Page(
            resource='/cs/administrace/obsah/uzel/{}'.format(contentId),
            subDirectory='content-remtemplate',
            action='deltemplate',
            post=post
        )

        # delete created content
        post = [
        ]
        self.Page(
            resource='/cs/administrace/obsah/uzel/{}'.format(contentId),
            subDirectory='content-delete',
            action='delete',
            post=post
        )

        self.Page(
            resource='/cs/administrace/obsah/uzel/36',
            subDirectory='content-node-36'
        )

        # web sites
        self.Page('/cs/administrace/obsah/weby', 'content-sites')

        self.Page(
            resource='/cs/administrace/obsah/web/activitymon.com',
            subDirectory='content-site-activitymon-com'
        )

        # add category
        post = [
            'category=6',
            'priority=80',
        ]
        self.Page(
            resource='/cs/administrace/obsah/web/activitymon.com',
            subDirectory='content-site-addcategory',
            action='addcategory',
            post=post
        )

        # remove category
        post = [
            'category=1000'
        ]
        self.Page(
            resource='/cs/administrace/obsah/web/activitymon.com',
            subDirectory='content-site-activitymon-com',
            #subDirectory='content-site-remcategory',
            action='delcategory',
            post=post
        )

        # content categories
        self.Page(
            resource='/cs/administrace/obsah/seznam-kategorii',
            subDirectory='content-categories'
        )

        # create new content category
        post = [
            'name=new category',
            'from='
        ]
        self.Page(
            resource='/cs/administrace/obsah/seznam-kategorii',
            subDirectory='content-categories-create',
            action='create',
            post=post
        )

        # delete content category
        post = [
            'category=1000'
        ]
        self.Page(
            resource='/cs/administrace/obsah/seznam-kategorii',
            subDirectory='content-categories-delete',
            action='delete',
            post=post
        )

        # create new content category
        post = [
            'name=new category',
            'from=1'
        ]
        self.Page(
            resource='/cs/administrace/obsah/seznam-kategorii',
            subDirectory='content-categories-createcopy',
            action='create',
            post=post
        )

        # view details of new category
        self.Page(
            resource='/cs/administrace/obsah/kategorie/1001',
            subDirectory='content-category',
        )

        # delete content category
        post = [
            'category=1001'
        ]
        self.Page(
            resource='/cs/administrace/obsah/seznam-kategorii',
            subDirectory='content-categories-delete',
            action='delete',
            post=post
        )

        # news
        self.Page(
            resource='/cs/administrace/novinky',
            subDirectory='news'
        )

        # e-mails
        self.Page(
            resource='/cs/administrace/e-maily',
            subDirectory='emails'
        )

        self.Page(
            resource='/cs/administrace/e-mail/priloha/10',
            subDirectory='email-attachment-10',
            extension='pdf'
        )

        self.Page(
            resource='/cs/administrace/import-webu',
            subDirectory='admin-import',
        )

        self.Page(
            resource='/cs/administrace/kategorizace-webu',
            subDirectory='admin-sites-categories',
        )

        # account.microsoft.com
        post = [
            'site=7FF9A33E4807FB22656EF536A46399635958302D',
            'category=15'
        ]
        self.Page(
            resource='/cs/administrace/kategorizace-webu',
            subDirectory='sites-categories2',
            action='assign',
            post=post
        )

        # test web importing without category specified
        post = [
            'sites=test.activitymon.com',
            'category='
        ]
        self.Page(
            resource='/cs/administrace/import-webu',
            subDirectory='admin-import-nocategory',
            action='import',
            post=post
        )

        self.Page(
            resource='/cs/administrace/coi',
            subDirectory='coi',
        )

        self.Logout()

    def WebResources(self):

        self.Page(
            resource='/cs/administrace/webove-zdroje',
            subDirectory='web-resources'
        )

        post = [
            'name=new-resource'
        ]
        self.Page(
            resource='/cs/administrace/webove-zdroje',
            subDirectory='web-resources-create',
            action='create',
            post=post
        )

        self.Page(
            resource='/cs/administrace/webove-zdroje',
            subDirectory='web-resources2'
        )

        self.Page(
            resource='/cs/administrace/webovy-zdroj/100',
            subDirectory='web-resource1'
        )

        post = [
            'version=2.2.0.176',
            'released=2021-03-23 17:58:17',
            'size=1234567',
            'url=https://downloads.activitymon.com/2-2/MonCoreSetup-2-2-0-176.exe',
        ]
        self.Page(
            resource='/cs/administrace/webovy-zdroj/100',
            subDirectory='web-resource2',
            action='publish',
            post=post
        )

        post = [
            'resource=100'
        ]
        self.Page(
            resource='/cs/administrace/webove-zdroje',
            subDirectory='web-resources',
            action='delete',
            post=post
        )

    def Accounts(self):

        self.Page(
            resource='/cs/administrace/uzivatelske-ucty',
            subDirectory='accounts'
        )

        self.Page(
            resource='/cs/administrace/uzivatelsky-ucet/1',
            subDirectory='account'
        )

    def Logs(self):

        # content
        self.Page('/cs/administrace/obsah', 'content')

        # logs
        self.Page(
            resource='cs/administrace/logy',
            subDirectory='logs'
        )

        post = [
            'debug=on',
            'error=on',
            'critical=on',
        ]
        self.Page(
            resource='cs/administrace/logy',
            subDirectory='logs-filter',
            action='filter',
            post=post
        )

    def DownloadInvoicePdf(self, invoiceUuid, subDirectory):
        self.Page(
            resource='/cs/ke-stazeni/faktura/' + invoiceUuid,
            subDirectory=subDirectory,
            extension='pdf'
        )

    def DownloadActivationKeyPdf(self, activationKeyUuid, subDirectory):
        self.Page(
            resource='/cs/ke-stazeni/aktivacni-klic/' + activationKeyUuid,
            subDirectory=subDirectory,
            extension='pdf'
        )
