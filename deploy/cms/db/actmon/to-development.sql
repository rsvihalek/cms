/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- en: 0 => 2
UPDATE `Language` SET Id=2 WHERE Id=0;
UPDATE `Announcement` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `AccountUserSession` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `SiteContentPath` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `ContentTemplate` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `AccountUser` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `MailTemplate` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `Redirect` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `SetupReleaseFile` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `SetupResult` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `SiteFrontend` SET DefaultLanguageId=2 WHERE DefaultLanguageId=0;
UPDATE `Html` SET LanguageId=2 WHERE LanguageId=0;
UPDATE `ScriptText` SET LanguageId=2 WHERE LanguageId=0;

ALTER TABLE MailSentAttachment ADD FileNamedId INT NULL;

ALTER TABLE SiteRequest
	ADD COLUMN `ResponseStatus` SMALLINT NULL DEFAULT 500 AFTER `UserAgentId`;
DROP TABLE SiteRequestOutput;

ALTER TABLE SiteRequest
	DROP COLUMN `QueryString`;

ALTER TABLE SiteRequest ADD Referer text NULL AFTER `Resource`;

RENAME TABLE SiteContentPath TO ContentCategoryPath;

ALTER TABLE ContentCategory MODIFY COLUMN Name varchar(30) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL;

UPDATE ContentCategory SET Name='ActivityMon.com' WHERE Id=1;
UPDATE ContentCategory SET Name='Emulatorica.com' WHERE Id=2;
INSERT INTO ContentCategory (Name) VALUES('CMS administration'); -- 3
INSERT INTO ContentCategory (Name) VALUES('hackers'); -- 4
INSERT INTO ContentCategory (Name) VALUES('online shop'); -- 5
INSERT INTO ContentCategory (Name) VALUES('Networica.com'); -- 6
INSERT INTO ContentCategory (Name) VALUES('accounting'); -- 7
INSERT INTO ContentCategory (Name) VALUES('rodicovska-kontrola.cz'); -- 8
INSERT INTO ContentCategory (Name) VALUES('account'); -- 9
INSERT INTO ContentCategory (Name) VALUES('activities'); -- 10

UPDATE ContentCategoryPath SET CategoryId=3, Path='administration/sites-import' WHERE Id=19;
UPDATE ContentCategoryPath SET CategoryId=3 WHERE Id IN (4, 24, 20, 18, 5, 6, 8, 23, 9, 10, 17);
UPDATE ContentCategoryPath SET CategoryId=7 WHERE Id IN (73, 71, 84, 82, 88, 86, 90, 76, 78, 80, 27, 28, 7, 11, 75, 87, 89, 85, 91, 81, 74, 83, 72, 79, 77, 92);
UPDATE ContentCategoryPath SET CategoryId=9 WHERE Id IN (41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52);
UPDATE ContentCategoryPath SET CategoryId=10 WHERE Id IN (1, 2, 3, 12, 13, 14, 25, 26);

ALTER TABLE Site DROP PRIMARY KEY;
ALTER TABLE Site ADD Id INT auto_increment NOT NULL PRIMARY KEY FIRST;

ALTER TABLE SiteFrontend DROP PRIMARY KEY;
ALTER TABLE SiteFrontend ADD SiteId INT NULL FIRST;

UPDATE SiteFrontend SET SiteId=(SELECT Id FROM Site WHERE Hash=SiteHash);

ALTER TABLE SiteFrontend ADD CONSTRAINT SiteFrontend_PK PRIMARY KEY (SiteId);
ALTER TABLE SiteFrontend DROP COLUMN SiteHash;
ALTER TABLE SiteFrontend DROP COLUMN CategoryId;

CREATE TABLE SiteFrontendCategory (
	Id INT auto_increment NOT NULL,
	SiteId INT NOT NULL,
	Priority TINYINT NOT NULL,
	CategoryId INT NOT NULL,
	CONSTRAINT SiteFrontendCategory_PK PRIMARY KEY (Id)
);

-- account.ActivityMon.com
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 10, 1);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 20, 10);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 30, 5);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 40, 7);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 50, 3);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 60, 9);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 70, 4);

-- ActivityMon.com
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId)
    SELECT (SELECT Id FROM Site WHERE Dns='activitymon.com'), Priority, CategoryId FROM SiteFrontendCategory WHERE SiteId=42;

-- dev.ActivityMon.com
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId)
    SELECT (SELECT Id FROM Site WHERE Dns='dev.activitymon.com'), Priority, CategoryId FROM SiteFrontendCategory WHERE SiteId=42;

-- rodicovska-kontrola.cz
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId)
    SELECT (SELECT Id FROM Site WHERE Dns='rodicovska-kontrola.cz'), Priority, CategoryId FROM SiteFrontendCategory WHERE SiteId=42;

-- Emulatorica.com
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (1001, 10, 2);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (1001, 70, 4);

-- Networica.com
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId)
    SELECT (SELECT Id FROM Site WHERE Dns='networica.com'), Priority, CategoryId FROM SiteFrontendCategory WHERE SiteId=42;

DELETE FROM AccountUserSession;
ALTER TABLE AccountUserSession ADD SiteFrontendId INT NOT NULL AFTER AccountUserId;
ALTER TABLE AccountUserSession DROP COLUMN SiteFrontendHash;

CREATE TABLE ContentCategoryPathType (
	Id TINYINT auto_increment NOT NULL,
	Name varchar(100) NOT NULL,
	CONSTRAINT ContentCategoryPathType_PK PRIMARY KEY (Id)
);
INSERT INTO ContentCategoryPathType (Id, Name) VALUES (1, 'Primary content path');
INSERT INTO ContentCategoryPathType (Id, Name) VALUES (2, 'Redirect');

ALTER TABLE ContentCategoryPath ADD PathType TINYINT DEFAULT 1 NOT NULL;
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, Published, PathType) VALUES (1, '', 16, 1, 2);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, Published, PathType) VALUES (2, '', 35, 1, 2);

UPDATE Content SET Name='Accounting' WHERE Id=15;
UPDATE ContentCategoryPath SET `Path`='ucetnictvi' WHERE Id=28;
UPDATE ContentCategoryPath SET `Path`='accounting' WHERE Id=27;

UPDATE Content SET Script='accounting/orders.php', Name='AccountingOrders' WHERE Id=8;
UPDATE ContentCategoryPath SET `Path`='ucetnictvi/objednavky' WHERE Id=7;
UPDATE ContentCategoryPath SET `Path`='accounting/orders' WHERE Id=11;

INSERT INTO Content (Name, Script, Parameters) VALUES ('AccountingBankAccounts', 'accounting/bank-accounts.php', 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'accounting/bank-accounts', 48, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'ucetnictvi/bankovni-ucty', 48, 1, 1, 1);
INSERT INTO Html (Name, LanguageId, Content) VALUES ('BankAccounts', 2, 'Bank Accounts');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('BankAccounts', 1, 'Bankovní účty');

INSERT INTO Content (Name, Script, Parameters) VALUES ('AdminContent', 'admin/content.php', 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administration/content', 49, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administrace/obsah', 49, 1, 1, 1);
INSERT INTO Html (Name, LanguageId, Content) VALUES ('Content', 2, 'Content');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('Content', 1, 'Obsah');

INSERT INTO Content (Name,Script,Parameters) VALUES ('AdminContentTemplate','admin/content-template.php',2);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administration/content/template', 50, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administrace/obsah/sablona', 50, 1, 1, 1);

--UPDATE `Language` SET Name='cs' WHERE Id=1;

CREATE UNIQUE INDEX ContentTemplate_ContentId_IDX USING BTREE ON ContentTemplate (ContentId, LanguageId);

INSERT INTO Content (Name, Script, Parameters) VALUES ('AdminContentCategories', 'admin/content-categories.php', 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administration/content/categories', 51, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administrace/obsah/kategorie', 51, 1, 1, 1);
INSERT INTO Html (Name, LanguageId, Content) VALUES ('Categories', 2, 'Categories');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('Categories', 1, 'Kategorie');

INSERT INTO Content (Name,Script,Parameters) VALUES ('AdminContentNode','admin/content-node.php', 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administration/content/node', 52, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administrace/obsah/uzel', 52, 1, 1, 1);

INSERT INTO Content (Name,Script,Parameters) VALUES ('AccountingHealthReport','accounting/form-health.php', 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'accounting/report/health-insurance', 53, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'ucetnictvi/prehled/zdravotni-pojisteni', 53, 1, 1, 1);

INSERT INTO Content (Name,Script,Parameters) VALUES ('AccountingSocialReport','accounting/form-social.php', 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'accounting/report/social-insurance', 54, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'ucetnictvi/prehled/socialni-pojisteni', 54, 1, 1, 1);

INSERT INTO FormType (Id,Name) VALUES (7,'Roční přehled');
INSERT INTO Content (Name,Script,Parameters) VALUES ('AccountingAnnualReport','accounting/form-annual.php', 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'accounting/report/annual', 55, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'ucetnictvi/prehled/rocni', 55, 1, 1, 1);

DELETE FROM ScriptText WHERE Variable IN ('Footer', 'ActivitiesDesc', 'ShopDesc', 'DownloadDesc', 'SupportDesc', 'Invoices');

INSERT INTO Content (Name,Script,Parameters) VALUES ('AdminMails','admin/mails.php', 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administration/e-mails', 56, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administrace/e-maily', 56, 1, 1, 1);

INSERT INTO Content (Name,Script,Parameters) VALUES ('AdminMailAttachment','admin/mail-attachment.php', 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administration/e-mail/attachment', 57, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (3, 'administrace/e-mail/priloha', 57, 1, 1, 1);

ALTER TABLE RemoteAddr ADD BannedUntil DATETIME DEFAULT NULL NULL;

ALTER TABLE ContentCategoryPath ADD Http BIT DEFAULT 0 NOT NULL;

INSERT INTO Content (Name,Script,Parameters) VALUES ('BanIp','ban-ip.php', 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http) VALUES
(4, 'wp-login.php', 58, NULL, 1, 1, 1),
(4, 'wp-back.php', 58, NULL, 1, 1, 1),
(4, 'wp_wrong_datlib.php', 58, NULL, 1, 1, 1),
(4, 'wp-xmlrpc.php', 58, NULL, 1, 1, 1),
(4, 'wp-admin/admin-ajax.php', 58, NULL, 1, 1, 1),
(4, 'wp-admin/adminer.php', 58, NULL, 1, 1, 1),
(4, 'wp-content/plugins/admin.php', 58, NULL, 1, 1, 1),
(4, 'wp-content/mysql-adminer.php', 58, NULL, 1, 1, 1),
(4, 'wp-content/plugins/superstorefinder-wp/js/docs.js', 58, NULL, 1, 1, 1),
(4, 'wp-content/plugins/superlogoshowcase-wp/js/docs.js', 58, NULL, 1, 1, 1),
(4, 'wp-content/plugins/super-interactive-maps/js/docs.js', 58, NULL, 1, 1, 1),
(4, 'wp2/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, '1/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'v1/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'v2/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, '2019/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'portal/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'website/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'newsite/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'shop/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'www/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'beta/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'staging/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'dev/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'demo/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'new/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'backup/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'blog/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'wp/wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'wp-includes/wlwmanifest.xml', 58, NULL, 1, 1, 1),
(4, 'adminer.php', 58, NULL, 1, 1, 1),
(4, 'mysql-adminer.php', 58, NULL, 1, 1, 1),
(4, 'phpMyAdmin/scripts/setup.php', 58, NULL, 1, 1, 1),
(4, 'phpmyadmin/scripts/setup.php', 58, NULL, 1, 1, 1),
(4, 'phpmyadmin/url.php', 58, NULL, 1, 1, 1),
(4, 'horde/imp/test.php', 58, NULL, 1, 1, 1),
(4, 'cgi-bin/test-cgi.php', 58, NULL, 1, 1, 1),
(4, 'shop/.env', 58, NULL, 1, 1, 1),
(4, 'public/.env', 58, NULL, 1, 1, 1),
(4, 'system/.env', 58, NULL, 1, 1, 1),
(4, 'blog/.env', 58, NULL, 1, 1, 1),
(4, 'sites/.env', 58, NULL, 1, 1, 1),
(4, 'vendor/.env', 58, NULL, 1, 1, 1),
(4, 'admin/.env', 58, NULL, 1, 1, 1),
(4, 'test/.env', 58, NULL, 1, 1, 1),
(4, 'laravel/.env', 58, NULL, 1, 1, 1),
(4, 'api/.env', 58, NULL, 1, 1, 1),
(4, '.env', 58, NULL, 1, 1, 1),
(4, 'root.php', 58, NULL, 1, 1, 1),
(4, 'ClientPage.php', 58, NULL, 1, 1, 1),
(4, 'media-admin.php', 58, NULL, 1, 1, 1),
(4, 'assets/images/accesson.php', 58, NULL, 1, 1, 1),
(4, 'accesson.php', 58, NULL, 1, 1, 1),
(4, '.git/HEAD', 58, NULL, 1, 1, 1),
(4, 'wp-json/wp/v2/users', 58, NULL, 1, 1, 1),
(4, '.listing', 58, NULL, 1, 1, 1),
(4, 'misc/drupal.js', 58, NULL, 1, 1, 1),
(4, 'core/misc/drupal.js', 58, NULL, 1, 1, 1),

-- obsolete scripts
(4, 'download.php', 58, NULL, 1, 1, 1),
(4, 'shop.php', 58, NULL, 1, 1, 1),
(4, 'summary.php', 58, NULL, 1, 1, 1);

UPDATE Content SET Script='account/registration.php' WHERE Id=22;
UPDATE Content SET Script='account/settings.php' WHERE Id=25;
UPDATE Content SET Script='account/password-reset.php' WHERE Id=24;
UPDATE Content SET Script='account/summary.php' WHERE Id=26;

INSERT INTO Content (Name, Script) VALUES ('AccountLogin','account/login.php');
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'account/login', 59, 2, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType) VALUES (7, 'ucet/prihlaseni', 59, 1, 1, 1);

UPDATE Content SET Script=NULL WHERE Id=16;
-- UPDATE Content SET Name='actmonHome', Script=NULL WHERE Id=16;
INSERT INTO ContentTemplate (ContentId, LanguageId, Title, Content)
	VALUES (16, 1, 'Produkty ActivityMon - investice do úspor a bezpečí','<p>Vítáme vás na stránkách rodiny produktů ActivityMon, produktů které si kladou za cíl snížit vaše náklady, informovat vás o provedených činnostech na počítači a zvýšit tak efektivitu zpracování vašich dat, jejich bezpečí, popř. bezpečí osob vám blízkých.</p>
<h2>Rodičovská kontrola</h2>
<center><a href="https://www.activitymon.com/cs/rodicovska-kontrola"><img alt="ActivityMon Parental Control" src="https://static.activitymon.com/img/boxes/parental/300.png" width="200" border="0" />

<h3>ActivityMon Parental&nbsp;Control</h3></a></center>

<table><tr>
<th width="50"><center><a href="https://account.activitymon.com/cs/ke-stazeni/rodicovska-kontrola">Vyzkoušejte si zdarma naši rodičovskou kontrolu</a></center></th>
<th width="50"><center><a href="https://account.activitymon.com/cs/obchod">Zakupte si předplatné nebo aktivační klíč</a></center></th></tr>

<tr><td width="50">Nabízíme našim uživatelům možnost si naši rodičovskou kontrolu po dobu sedmi dnů vyzkoušet, a to zcela zdarma, bez jakýchkoli poplatků a registrace!</td>
<td width="50">Rodičovskou kontrolu si můžete snadno pořídit v našem obchodě, a to již od necelých 110,- Kč včetně DPH měsíčně!</td></tr></table>

<h2>Sledování zaměstnanců</h2>
<center><a href="https://www.activitymon.com/cs/sledovani-zamestnancu"><img alt="ActivityMon Workstation" src="https://static.activitymon.com/img/boxes/workstation/300.png" width="200" border="0" /><img alt="ActivityMon Server" src="https://static.activitymon.com/img/boxes/server/300.png" width="200" border="0" /><img alt="ActivityMon Terminal Server" src="https://static.activitymon.com/img/boxes/terminal/300.png" width="200" border="0" /></a></center>

<table><tr>
<th width="50"><center><a href="https://account.activitymon.com/cs/ke-stazeni/sledovani-zamestnancu">Vyzkoušejte si zdarma naše produkty pro sledování zaměstnanců</a></center></th>
<th width="50"><center><a href="https://account.activitymon.com/cs/obchod">Zakupte si aktivační klíč</a></center></th></tr>

<tr><td width="50">Nabízíme našim uživatelům možnost si naše produkty pro firemní prostředí po dobu sedmi dnů vyzkoušet, a to zcela zdarma, bez jakýchkoli poplatků a registrace!</td>
<td width="50">Pro používání produktů ActivityMon pro firemní prostředí je zapotřebí aktivační klíč, který si můžete snadno zakoupit v našem obchodě. Používat je tak můžete během několika minut!</td></tr></table>

<p>Produkty ActivityMon používají tisíce zákazníků z více než 14ti zemí po celém světě - zjistěte proč a vyzkoušejte je i vy!</p>

<h2>Porovnání produktů</h2>
<table>

<tr>
<th width="300"></th>

<th width="100"><center><a href="https://www.activitymon.com/cs/rodicovska-kontrola"><img alt="ActivityMon Parental Control" src="https://static.activitymon.com/img/boxes/parental/150.png" border="0" /><br />ActivityMon Parental&nbsp;Control</a></center></th>

<th width="100"><center><a href="https://www.activitymon.com/cs/produkty/corporate"><img alt="ActivityMon Workstation" src="https://static.activitymon.com/img/boxes/workstation/150.png" border="0" /><br />ActivityMon Workstation</a></center></th>

<th width="100"><center><a href="https://www.activitymon.com/cs/produkty/server"><img alt="ActivityMon Server" src="https://static.activitymon.com/img/boxes/server/150.png" border="0" /><br />ActivityMon (Terminal)&nbsp;Server</a></center></th>

<th width="100"><center><a href="https://www.activitymon.com/cs/produkty/enterprise"><img alt="ActivityMon Enterprise" src="https://static.activitymon.com/img/boxes/network/150.png" border="0" /><br />ActivityMon Enterprise</a></center></th>

</tr>

<tr>
<td>Microsoft&reg; Windows&reg; 10/8.1/8/7/Vista/XP
(32ti i 64ti bitové verze)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Microsoft&reg; Windows&reg; Server 2016/2012 (R2)/2008 (R2)/2003
(32ti i 64ti bitové verze)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Komerční a vládní použití</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Historie přihlášení uživatelů</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Neviditelné sledování (volitelné)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Sledování klávesnice (volitelné)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Screenshoty (volitelné)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Historie navštívených webových stránek (volitelné)<br />
<img src="https://static.activitymon.com/img/chrome/16.png" width="16" height="16" />Google&nbsp;Chrome <img src="https://static.activitymon.com/img/firefox/116.png" width="16" height="16" />Mozilla&nbsp;Firefox <img src="https://static.activitymon.com/img/edge/74.png" width="16" height="16" />Microsoft&nbsp;Edge<br />
<img src="https://static.activitymon.com/img/opera/128.png" width="16" height="16" />Opera <img src="https://static.activitymon.com/img/ie/289.png" width="16" height="16" />Internet&nbsp;Explorer</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Historie používaných aplikací</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Detekce připojených/odpojených zařízení (volitelná)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<!-- <tr>
<td>Šifrovaná data aplikace (256ti bitový AES)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr> -->

<!-- <tr>
<td>Heslem chráněná odinstalace</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr> -->

<tr>
<td>Uživatelský souhlas s&nbsp;monitorováním (volitelný)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Uživatelský popis činnosti (volitelný)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Detekce nečinnosti uživatele</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Distribuce aktivit (LAN, FTP, SMTP e-mail)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<!-- <tr>
<td>Vzdálený přístup *</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Vzdálená instalace *</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Správa rozsáhlých sítí *</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Platnost aktivačního klíče</td>
<td><center>navždy</center></td>
<td><center>navždy</center></td>
<td><center>navždy</center></td>
<td><center>navždy</center></td>
</tr>

<tr>
<td>Aktualizace produktu</td>
<td><center>12 měsíců</center></td>
<td><center>12 měsíců</center></td>
<td><center>12 měsíců</center></td>
<td><center>12 měsíců</center></td>
</tr> -->

</table>
<p>Kompletní porovnání produktů naleznete <a href="https://www.activitymon.com/cs/porovnani">zde</a>.</p>');

DELETE FROM Html WHERE Id=129;
DELETE FROM Html WHERE Id=130;

UPDATE Content SET Script='account/confirmation.php', Name='AccountConfirmation' WHERE Id=23;

ALTER TABLE SiteRequest ADD SiteId INT NULL AFTER SiteHash;
UPDATE SiteRequest sr SET sr.SiteId=(SELECT s.Id FROM Site s WHERE s.Hash=sr.SiteHash);
ALTER TABLE SiteRequest DROP COLUMN SiteHash;
ALTER TABLE SiteRequest MODIFY COLUMN SiteId int(11) NOT NULL;

DELETE FROM ScriptText WHERE Variable IN('Logs');

CREATE TABLE SiteRequestScheme (
	Id TINYINT NOT NULL,
	Name varchar(10) NOT NULL
)
ENGINE=InnoDB;
INSERT INTO SiteRequestScheme (Id, Name) VALUES(0, 'http');
INSERT INTO SiteRequestScheme (Id, Name) VALUES(1, 'https');

INSERT INTO `ShopCoupon` (`Uuid`, `Coupon`, `AccountId`, `ValidUntil`) VALUES
(0xed05aa7ed50943e9ba6a56dc1d2fd4db, 'SOFECZDISTRIBUTOR30', 22, NULL);
INSERT INTO `ProductShop` (`Guid`, `Enabled`, `ProductId`, `Subscription`, `Months`) VALUES
(0xed05aa7ed50943e9ba6a56dc1d2fd4db, 1, 7, NULL, NULL);

ALTER TABLE ContentTemplate ADD Created DATETIME NULL AFTER LanguageId;
ALTER TABLE ContentTemplate ADD Changed DATETIME NULL AFTER Created;
