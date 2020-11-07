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
	ADD COLUMN `ResponseStatus` SMALLINT NULL DEFAULT NULL AFTER `UserAgentId`;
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

UPDATE ContentCategoryPath SET CategoryId=3, Path='administration/sites-import' WHERE Id=19;
UPDATE ContentCategoryPath SET CategoryId=3 WHERE Id IN (4, 24, 20, 18, 5, 6, 8, 23, 9, 10, 17);
UPDATE ContentCategoryPath SET CategoryId=7 WHERE Id IN (73, 71, 84, 82, 88, 86, 90, 76, 78, 80, 27, 28, 7, 11, 75, 87, 89, 85, 91, 81, 74, 83, 72, 79, 77, 92);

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
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 0, 1);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 1, 5);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 2, 7);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 3, 3);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (42, 4, 4);

-- dev.ActivityMon.com
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId)
    SELECT (SELECT Id FROM Site WHERE Dns='dev.activitymon.com'), Priority, CategoryId FROM SiteFrontendCategory WHERE SiteId=42;

-- rodicovska-kontrola.cz
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId)
    SELECT (SELECT Id FROM Site WHERE Dns='rodicovska-kontrola.cz'), Priority, CategoryId FROM SiteFrontendCategory WHERE SiteId=42;

-- Emulatorica.com
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (1001, 0, 2);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (1001, 4, 4);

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

-- Networica.com
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (1109, 0, 1);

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

DELETE FROM ScriptText WHERE Variable IN ('Footer');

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

-- obsolete scripts
(4, 'download.php', 58, NULL, 1, 1, 1),
(4, 'shop.php', 58, NULL, 1, 1, 1);
