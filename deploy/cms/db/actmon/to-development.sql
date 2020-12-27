/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

ALTER TABLE ContentTemplate
	CHANGE COLUMN `Title` `Title` VARCHAR(200) NULL COLLATE 'utf8_unicode_ci' AFTER `Changed`;
UPDATE ContentTemplate SET `LanguageId`=NULL WHERE `Id`=51;
UPDATE ContentTemplate SET Title=NULL, Content='{% if session.lang == \'en\' %}\r\n{%   set PageTitle = \'ActivityMon Workstation/Server/Terminal Server Uninstall Survey\' %}\r\n{%   set Reason = \'Uninstall reason\' %}\r\n{%   set Expired = \'Trial period has expired\' %}\r\n{%   set Features = \'I need features I have not found in the product (please, specify which one)\' %}\r\n{%   set Problem = \'I have got troubles with the product (please, specify the problem)\' %}\r\n{%   set Other = \'Other (please, specify the reason)\' %}\r\n{%   set Submit = \'Submit\' %}\r\n{%   set Email = \'E-mail address\' %}\r\n{%   set Additional =\'Additional information\' %}\r\n{% else %}\r\n{%   set PageTitle = \'Odinstalační dotazník ActivityMon Workstation/Server/Terminal Server\' %}\r\n{%   set Reason = \'Důvod odinstalace\' %}\r\n{%   set Expired = \'Vypršelo zkušební období\' %}\r\n{%   set Features = \'Potřebuji funkcionalitu, kterou jsem v produktu nenašel (napište nám jakou)\' %}\r\n{%   set Problem = \'Měl(a) jsem problém s produktem (napište nám jaký)\' %}\r\n{%   set Other = \'Jiný důvod (napište nám jaký)\' %}\r\n{%   set Submit = \'Odeslat\' %}\r\n{%   set Email = \'E-mailová adresa\' %}\r\n{%   set Additional = \'Dodatečné informace\' %}\r\n{% endif %}\r\n{{ page_title(PageTitle) }}<form action=\'{{ path(\'SurveyUninstallSubmit\') }}\' method=\'post\'>\r\n  <input type=\'hidden\' id=\'action\' name=\'action\' value=\'submit\' />\r\n  <input type=\'hidden\' id=\'product\' name=\'product\' value=\'commercial\' />\r\n\r\n  <input type=\'radio\' id=\'reason1\' name=\'reason\' value=\'expired\' />\r\n  <label for=\'reason1\'>{{ Expired }}</label><br />\r\n\r\n  <input type=\'radio\' id=\'reason2\' name=\'reason\' value=\'features\' />\r\n  <label for=\'reason1\'>{{ Features }}</label><br />\r\n\r\n  <input type=\'radio\' id=\'reason3\' name=\'reason\' value=\'problem\' />\r\n  <label for=\'reason1\'>{{ Problem }}</label><br />\r\n\r\n  <input type=\'radio\' id=\'reason4\' name=\'reason\' value=\'other\' />\r\n  <label for=\'reason1\'>{{ Other }}</label><br />\r\n\r\n  <label for=\'email\'>{{ Email }}:</label><br />\r\n  <input type=\'text\' id=\'email\' name=\'email\' /><br />\r\n\r\n  <label for=\'additional\'>{{ Additional }}:</label><br />\r\n  <textarea id=\'additional\' name=\'additional\' cols=\'60\' rows=\'5\'></textarea><br />\r\n\r\n  <input type=\'submit\' value=\'{{ Submit }}\' />\r\n</form>'
  WHERE Id=51;

INSERT INTO ContentCategoryPath (`CategoryId`, `Path`, `ContentId`, `LanguageId`, `Http`) VALUES (1, 'form/uninstall/submit', '86', '2', b'0');
INSERT INTO ContentCategoryPath (`CategoryId`, `Path`, `ContentId`, `LanguageId`, `Http`) VALUES (1, 'formular/odinstalace/odeslat', '86', 1, b'0');
UPDATE Content SET `Script`='uninstall-submit.php' WHERE `Id`=86;

CREATE TABLE `SurveyUninstall` (
	`Id` INT NOT NULL AUTO_INCREMENT,
	`SetupResultId` INT NULL DEFAULT NULL,
	`Reason` VARCHAR(10) NOT NULL,
	`Email` VARCHAR(50) NULL,
	`Comment` TEXT NULL,
	PRIMARY KEY (`Id`)
) COLLATE='utf8_general_ci';
ALTER TABLE SurveyUninstall ADD COLUMN `Timestamp` DATETIME NOT NULL AFTER `Id`;
ALTER TABLE SurveyUninstall
	ADD COLUMN `Product` VARCHAR(10) NOT NULL COLLATE 'ascii_general_ci' AFTER `SetupResultId`,
	CHANGE COLUMN `Reason` `Reason` VARCHAR(10) NOT NULL COLLATE 'ascii_general_ci' AFTER `Product`,
	CHANGE COLUMN `Email` `Email` VARCHAR(50) NULL DEFAULT NULL COLLATE 'ascii_general_ci' AFTER `Reason`;
ALTER TABLE SurveyUninstall ADD RemoteAddrId INT NOT NULL AFTER Timestamp;
INSERT INTO SurveyUninstall(Timestamp, RemoteAddrId, Product, SetupResultId, Reason, Email, Comment)
  SELECT Timestamp, RemoteAddrId, Product, Id, UninstallReason, UninstallEmail, UninstallComment FROM SetupResult WHERE NOT UninstallReason IS NULL;
ALTER TABLE SetupResult
	DROP COLUMN `UninstallReason`,
	DROP COLUMN `UninstallEmail`,
	DROP COLUMN `UninstallComment`;

INSERT INTO ContentCategoryPath (`CategoryId`, `Path`, `ContentId`, `LanguageId`, `Http`) VALUES (1, 'unknown-page', 1, '2', b'0');
INSERT INTO ContentCategoryPath (`CategoryId`, `Path`, `ContentId`, `LanguageId`, `Http`) VALUES (1, 'neznama-stranka', 1, 1, b'0');

DELETE FROM ScriptText WHERE Variable IN ('Activities', 'Download', 'Support', 'SupportDesc', 'Administration');
DELETE FROM Html WHERE Name IN ('OrderOperations', 'CreatePurchase', 'OrderCreated', 'OrderCanceled', 'OrderNotPayed', 'Statistics', 'AccountMail', 'Accounting', 'DeleteTests', 'SettingsTitle', 'ResetPwd');

UPDATE ContentTemplate SET LanguageId=0 WHERE LanguageId IS NULL;
ALTER TABLE ContentTemplate MODIFY COLUMN LanguageId tinyint(4) NOT NULL;
DELETE FROM Html WHERE Name IN ('AccountMail', 'Accounting', 'DeleteTests');

CREATE TABLE ContentType (
	Id TINYINT auto_increment NOT NULL,
	Name varchar(20) NOT NULL,
	CONSTRAINT ContentType_PK PRIMARY KEY (Id)
)
ENGINE=InnoDB
DEFAULT CHARSET=utf8
COLLATE=utf8_general_ci;
INSERT INTO ContentType (Id, Name) VALUES (1, 'content template');
INSERT INTO ContentType (Id, Name) VALUES (2, 'block template');
INSERT INTO ContentType (Id, Name) VALUES (3, 'redirect');

ALTER TABLE Content ADD `Type` TINYINT DEFAULT 1 NOT NULL AFTER Script;

UPDATE Content SET Type=2 WHERE Id IN (110, 111, 112, 113, 114);

INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Content)
	VALUES (112, 0, '2020-12-20 00:03:04.986','2020-12-20 00:03:12.227','{% if session.lang == ''en'' %}
{%   set Support = ''Support'' %}
{% else %}
{%   set Support = ''Podpora'' %}
{% endif %}
{% set Heading = Support %}
<h2>{{ Heading }}</h2>
<div class=''content''>
  <a href=''{{ path(''Support'') }}''>{{ Support }}</a><br />
</div>');
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (1, 'support', 112, 2, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (1, 'podpora', 112, 1, 1, 1, 0);

INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Content)
	VALUES (113, 0, '2020-12-20 00:03:04.986','2020-12-20 00:03:12.227','{% if session.lang == ''en'' %}
{%   set Heading = ''Online Shop'' %}
{%   set Products = ''Products'' %}
{%   set Billing = ''Billing Information'' %}
{%   set TermsConditions = ''Terms and Conditions'' %}
{% else %}
{%   set Heading = ''Online Obchod'' %}
{%   set Products = ''Produkty'' %}
{%   set Billing = ''Fakturační údaje'' %}
{%   set TermsConditions = ''Obchodní podmínky'' %}
{% endif %}
<h2>{{ Heading }}</h2>
<div class=''content''>
  <a href=''{{ path(''Shop'') }}''>{{ Products }}</a><br />
  <a href=''{{ path(''ShopBilling'') }}''>{{ Billing }}</a><br />
  <a href=''{{ path(''TermsConditions'') }}''>{{ TermsConditions }}</a><br />
</div>');
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (1, 'shop', 113, 2, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (1, 'obchod', 113, 1, 1, 1, 0);

INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Content)
	VALUES (111, 0, '2020-12-20 00:03:04.986','2020-12-20 00:03:12.227','{% if session.lang == ''en'' %}
{%   set Heading = ''Download'' %}
{%   set Products = ''Products'' %}
{%   set Boxes = ''Boxes of Products'' %}
{% else %}
{%   set Heading = ''Ke stažení'' %}
{%   set Products = ''Produkty'' %}
{%   set Boxes = ''Krabice produktů'' %}
{% endif %}
<h2>{{ Heading }}</h2>
<div class=''content''>
  <a href=''{{ path(''Download'') }}''>{{ Products }}</a><br />
  <a href=''{{ path(''DownloadBoxes'') }}''>{{ Boxes }}</a><br />
</div>');
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (1, 'download', 111, 2, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (1, 'ke-stazeni', 111, 1, 1, 1, 0);

ALTER TABLE SiteFrontend MODIFY COLUMN PageTemplate varchar(50) CHARACTER SET ascii COLLATE ascii_general_ci DEFAULT NULL NULL;
UPDATE SiteFrontend SET PageTemplate='sites/activitymon-com/page.html.twig' WHERE SiteId IN (42, 45, 157, 1109);
UPDATE SiteFrontend SET PageTemplate='rodicovska-kontrola-cz.html.twig' WHERE SiteId IN (406);
	
CREATE TABLE ContentRedirect (
	Id INT auto_increment NOT NULL,
	ContentId INT NOT NULL,
	LanguageId INT NOT NULL,
	Site varchar(50) NOT NULL,
	Resource varchar(100) NOT NULL,
	CONSTRAINT ContentRedirect_PK PRIMARY KEY (Id)
)
ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
ALTER TABLE ContentRedirect ADD ContentName BIT DEFAULT 1 NOT NULL AFTER Site;

INSERT INTO ContentRedirect (ContentId, LanguageId, Site, ContentName, Resource) VALUES

	-- redirectIssueAvast
	(102, 0, 'www.activitymon.com', 1, 'GuideAvast'),

	-- redirectIssueAvg
	(103, 0, 'www.activitymon.com', 1, 'GuideAvg'),

	-- redirectIssueNav
	(104, 0, 'www.activitymon.com', 1, 'GuideNav'),

	-- redirectIssueN360
	(124, 1, 'www.activitymon.com', 1, 'GuideN360'),
	(124, 2, 'www.activitymon.com', 1, 'GuideNav'),

	-- redirectIssueCis
	(105, 0, 'www.activitymon.com', 1, 'GuideCis'),

	-- redirectDownload
	(91, 0, 'www.activitymon.com', 1, 'Download'),

	-- redirectDownloadParental
	(93, 0, 'www.activitymon.com', 1, 'DownloadCategory1'),

	-- redirectDownloadCommercial
	(92, 0, 'www.activitymon.com', 1, 'DownloadCategory2'),

	-- redirectActivation
	(94, 0, 'www.activitymon.com', 1, 'actActivation'),

	-- redirectComparison
	(97, 0, 'www.activitymon.com', 1, 'actProductComparison'),

	-- redirectSupport
	(98, 0, 'www.activitymon.com', 1, 'Support'),

	-- redirectInstallParental
	(100, 0, 'www.activitymon.com', 1, 'actInstallParental'),

	-- redirectInstallCommercial
	(99, 0, 'www.activitymon.com', 1, 'actInstallCommercial'),

	-- redirectUninstallCommercial
	(106, 0, 'www.activitymon.com', 1, 'SurveyUninstallCommercial'),

	-- redirectUninstallParental
	(107, 0, 'www.activitymon.com', 1, 'SurveyUninstallParental'),

	-- redirectUninstallNetwork
	(108, 0, 'www.activitymon.com', 1, 'SurveyUninstallNetwork'),

	-- redirectShop
	(95, 1, 'www.activitymon.com', 1, 'Shop'),
	(95, 2, 'www.shareit.com', 0, 'product.html?cart=1&productid=300337380'),

	-- redirectShopCloud
	(109, 0, 'www.rodicovska-kontrola.cz', 1, 'Shop'),

	-- redirectShopParental
	(126, 1, 'www.activitymon.com', 1, 'Shop'),
	(126, 2, 'www.shareit.com', 0, 'product.html?productid=300323950');

UPDATE ContentCategoryPath SET LanguageId=NULL WHERE LanguageId=0;

UPDATE SiteFrontend SET DefaultLanguageId=2 WHERE SiteId=1107;
UPDATE SiteFrontend SET DefaultLanguageId=2 WHERE SiteId=1108;

UPDATE Content SET Type=3 WHERE Id IN (91, 92, 93, 94, 95, 96, 97, 98, 99, 100, 102, 103, 104, 105, 106, 107, 108, 109, 123, 124, 125, 126);

DROP TABLE Redirect;
DROP TABLE RedirectDestination;

INSERT INTO Html (Name, Content)
	VALUES ('ErrorLoginFailed','{% if request.lang == ''en'' %}
Unable to login, specified e-mail address is unknown or the password is wrong
{% else %}
Přihlášení selhalo, uvedená e-mailová adresa je neznámá nebo zadané heslo je neplatné
{% endif %}');

INSERT INTO Html (Name, Content)
	VALUES ('InfoPasswordChanged','{% if request.lang == ''en'' %}
Password has been successsfully changed{% else %}
Heslo bylo úspěšně změněno{% endif %}');

INSERT INTO Html (Name, Content)
	VALUES ('InfoContactChanged','{% if request.lang == ''en'' %}
Billing information has been successsfully changed{% else %}
Kontaktní informace byly úspěšně změněny{% endif %}');

INSERT INTO Html (Name, Content)
	VALUES ('ErrorUnknownCoupon','{% if request.lang == ''en'' %}
The coupon passed is unknown and cannot be applied{% else %}
Zadaný kupón je neznámý a nemůže být aplikován{% endif %}');

INSERT INTO Html (Name, Content)
	VALUES ('ErrorContentAlreadyExists','{% if request.lang == ''en'' %}
Content node ''{{ content }}'' already exists and cannot be created again{% else %}
Obsahový uzel ''{{ content }}'' již existuje a nemůže být znovu vytvořen{% endif %}');
