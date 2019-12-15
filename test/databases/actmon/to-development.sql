/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- place database changes after this line
ALTER TABLE AccountUserSession
	CHANGE COLUMN `CartItems` `CartItems` TINYINT(4) NOT NULL DEFAULT 0 AFTER `LanguageId`;

-- /download.php script needs it
INSERT INTO `ScriptText` (`ScriptId`, `LanguageId`, `Variable`, `Text`) VALUES (19, 0, 'ProductCategory3', 'Employee Monitoring Network Central Management');
INSERT INTO `ScriptText` (`ScriptId`, `LanguageId`, `Variable`, `Text`) VALUES (19, 1, 'ProductCategory3', 'Instalační balík síťového úložiště sledování zaměstnanců');

UPDATE SitePage SET Name='AdminCoi' WHERE Id=13;

INSERT INTO Html (`LanguageId`, Name, Content) VALUES (0, 'OperatingSystems', 'Operating systems reported by installations');
INSERT INTO Html (`LanguageId`, Name, Content) VALUES (1, 'OperatingSystems', 'Operační systémy instalací');
DELETE FROM ScriptText WHERE Id=75;
DELETE FROM ScriptText WHERE Id=76;

INSERT INTO Html (`LanguageId`, Name, Content) VALUES (0, 'Statistics', 'Basic Statistics');
INSERT INTO Html (`LanguageId`, Name, Content) VALUES (1, 'Statistics', 'Základní statistiky');
DELETE FROM ScriptText WHERE Id=79;
DELETE FROM ScriptText WHERE Id=80;

ALTER TABLE Purchase
	ALTER `Timestamp` DROP DEFAULT;
ALTER TABLE Purchase
	CHANGE COLUMN `Timestamp` `Timestamp` TIMESTAMP NULL AFTER `Guid`;

INSERT INTO Html (`Name`, LanguageId, `Content`) VALUES ('OlderEvents', 0, 'Older Events');
INSERT INTO Html (`Name`, LanguageId, `Content`) VALUES ('OlderEvents', 1, 'Starší události');

INSERT INTO Html (`Name`, LanguageId, `Content`) VALUES ('OlderEventsLink', 0, 'Older events...');
INSERT INTO Html (`Name`, LanguageId, `Content`) VALUES ('OlderEventsLink', 1, 'Starší události...');

UPDATE ScriptText SET `Text`='<p>Na e-mailovou adresu %EMAIL% byl zaslán potvrzovací e-mail. Po klepnutí na odkaz v něm obsažený Vám bude vytvořen uživatelský účet se zadaným heslem.</p>\r\n\r\n<p>Doručení potvrzovacího mailu může trvat několik minut. Pokud potvrzovací e-mail nedostanete po delší dobu zkuste si také zkontrolovat složku nevyžádané pošty.</p>' WHERE  `Id`=214;

INSERT INTO ScriptText (`ScriptId`, `LanguageId`, `Variable`, `Text`) VALUES ('13', '0', 'PageTitle', 'Confirmation');
INSERT INTO ScriptText (`ScriptId`, `LanguageId`, `Variable`, `Text`) VALUES ('13', '1', 'PageTitle', 'Potvrzení');

UPDATE Html SET `Name`='DeleteTests', `Content`='Delete test(s)' WHERE  `Id`=87;
UPDATE Html SET `Name`='DeleteTests', `Content`='Smazat test(y)' WHERE  `Id`=88;

-- some scripts were removed
DELETE FROM Script WHERE Id=1;
DELETE FROM Script WHERE Id=7;
DELETE FROM Script WHERE Id=14;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('OrderCancel', '0', 'Cancel');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('OrderCancel', '1', 'Zrušit');

INSERT INTO Mail (Name) VALUES ('order-cancel');
INSERT INTO MailTemplate (MailId, LanguageId, Subject, Html) VALUES (7, 0, 'Zrušení objednávky v obchodě %SITE%', '<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <p>Vážený zákazníku,</p>\r\n\r\n  <p>vzhledem k tomu, že jsme dosud neobdrželi Vaši platbu za objednávku na našem online obchodě\r\n  <a href="https://%SITE%">%SITE%</a>, byla tato objednávka zrušena.</p>\r\n\r\n  <p>Variabilní symbol zrušené objednávky: %SYMBOL%<br />\r\n  Celková částka zrušené objednávky: %PRICE%</p>\r\n  \r\n  <p>V příloze tohoto mailu naleznete proforma fakturu zrušené objednávky.</p>\r\n\r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>S pozdravem a přáním hezkého dne<br />\r\n  ActivityMon Software tým</p>\r\n\r\n</body>\r\n</html>\r\n');
INSERT INTO MailTemplate (MailId, LanguageId, Subject, Html) VALUES (7, 1, 'Zrušení objednávky v obchodě %SITE%', '<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <p>Vážený zákazníku,</p>\r\n\r\n  <p>vzhledem k tomu, že jsme dosud neobdrželi Vaši platbu za objednávku na našem online obchodě\r\n  <a href="https://%SITE%">%SITE%</a>, byla tato objednávka zrušena.</p>\r\n\r\n  <p>Variabilní symbol zrušené objednávky: %SYMBOL%<br />\r\n  Celková částka zrušené objednávky: %PRICE%</p>\r\n  \r\n  <p>V příloze tohoto mailu naleznete proforma fakturu zrušené objednávky.</p>\r\n\r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>S pozdravem a přáním hezkého dne<br />\r\n  ActivityMon Software tým</p>\r\n\r\n</body>\r\n</html>\r\n');

-- replace ActivationKeyId with ActivationGuid
ALTER TABLE Activation
	ADD COLUMN ActivationKeyGuid BINARY(16) NULL DEFAULT NULL AFTER ActivationKeyId;
UPDATE Activation a SET ActivationKeyGuid=(SELECT Guid FROM ActivationKey ak WHERE ak.Id=a.ActivationKeyId) WHERE NOT ActivationKeyId IS NULL;
ALTER TABLE Activation
	DROP COLUMN ActivationKeyId;

ALTER TABLE ActivationKey
	DROP COLUMN Id;
	
-- DECIMAL(10,3) for money
ALTER TABLE AccountUserSession
	CHANGE COLUMN CartTotal CartTotal DECIMAL(10,3) NOT NULL DEFAULT 0 AFTER CartItems;
ALTER TABLE InvoiceItem
	CHANGE COLUMN Quantity Quantity DECIMAL(5,2) NOT NULL DEFAULT 0 AFTER Label;
ALTER TABLE InvoiceItem
	CHANGE COLUMN Price Price DECIMAL(10,3) NOT NULL DEFAULT 0 AFTER Quantity,
	CHANGE COLUMN Vat Vat DECIMAL(10,3) NOT NULL DEFAULT 0.21 AFTER Price;
ALTER TABLE ProductPrice
	CHANGE COLUMN Price Price DECIMAL(10,3) NOT NULL DEFAULT 0 COMMENT 'Price without the VAT' AFTER MaxLicenses;
ALTER TABLE BankAccountStatus
	CHANGE COLUMN Status Status DECIMAL(10,3) NOT NULL DEFAULT 0.00 AFTER Month;

ALTER TABLE UrlUnknown
	ADD COLUMN Processed BIT NOT NULL DEFAULT 0 AFTER String,
	ADD COLUMN SiteHash BINARY(20) NOT NULL AFTER Processed;

INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('0', 'SummaryDesc', 'Shows the home page of www.ActivityMon.com...');
INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('1', 'SummaryDesc', 'Zobrazí domovskou stránku www.AcivityMon.com...');
INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('0', 'ActivitiesDesc', 'Shows recorded activities...');
INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('1', 'ActivitiesDesc', 'Zobrazí zaznamenané aktivity...');
INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('0', 'ShopDesc', 'Shows online shop and allows to purchase our products...');
INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('1', 'ShopDesc', 'Zobrazí online obchod a umožní nákup našich produktů...');
INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('0', 'DownloadDesc', 'Allows to download installation packages of our products...');
INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('1', 'DownloadDesc', 'Umožní stáhnout instalační balíky našich produktů...');
INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('0', 'SupportDesc', 'Shows support contact information...');
INSERT INTO ScriptText (`LanguageId`, `Variable`, `Text`) VALUES ('1', 'SupportDesc', 'Zobrazí informace o kontaktování naší podpory...');

UPDATE RedirectDestination SET Name='install-parental' WHERE Id=11;
INSERT INTO RedirectDestination (Name, AliasId) VALUES ('install-home', '11');

UPDATE Redirect SET Url='https://account.activitymon.com/download.php?product=commercial' WHERE Id=28;
UPDATE Redirect SET Url='https://account.activitymon.com/support.php' WHERE Id=18;
UPDATE Redirect SET Url='https://www.activitymon.com/cs/rodicovska-kontrola/instalace' WHERE Id=32;

-- delete obsolete logging tables
DROP TABLE `ScriptRequest`;
DROP TABLE `ScriptRequestLog`;

-- delete obsolete records without valid RemoteAddrId
DELETE FROM UpdateRequest WHERE RemoteAddrId IS NULL;
ALTER TABLE UpdateRequest
	DROP COLUMN ScriptRequestId;
