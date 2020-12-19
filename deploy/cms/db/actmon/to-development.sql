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
INSERT INTO SurveyUninstall(Timestamp, Product, SetupResultId, Reason, Email, Comment)
  SELECT Timestamp, Product, Id, UninstallReason, UninstallEmail, UninstallComment FROM SetupResult WHERE NOT UninstallReason IS NULL;
ALTER TABLE SetupResult
	DROP COLUMN `UninstallReason`,
	DROP COLUMN `UninstallEmail`,
	DROP COLUMN `UninstallComment`;

INSERT INTO ContentCategoryPath (`CategoryId`, `Path`, `ContentId`, `LanguageId`, `Http`) VALUES (1, 'unknown-page', 1, '2', b'0');
INSERT INTO ContentCategoryPath (`CategoryId`, `Path`, `ContentId`, `LanguageId`, `Http`) VALUES (1, 'neznama-stranka', 1, 1, b'0');

DELETE FROM ScriptText WHERE Variable IN ('Activities', 'Download', 'Support', 'SupportDesc', 'Administration');
DELETE FROM Html WHERE Name IN ('Statistics', 'AccountMail', 'Accounting', 'DeleteTests', 'SettingsTitle', 'ResetPwd');

UPDATE ContentTemplate SET LanguageId=0 WHERE LanguageId IS NULL;
ALTER TABLE ContentTemplate MODIFY COLUMN LanguageId tinyint(4) NOT NULL;
