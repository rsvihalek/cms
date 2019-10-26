/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- place database changes after this line
ALTER TABLE `AccountUserSession`
	CHANGE COLUMN `CartItems` `CartItems` TINYINT(4) NOT NULL DEFAULT 0 AFTER `LanguageId`;

-- /download.php script needs it
INSERT INTO `ScriptText` (`ScriptId`, `LanguageId`, `Variable`, `Text`) VALUES (19, 0, 'ProductCategory3', 'Employee Monitoring Network Central Management');
INSERT INTO `ScriptText` (`ScriptId`, `LanguageId`, `Variable`, `Text`) VALUES (19, 1, 'ProductCategory3', 'Instalační balík síťového úložiště sledování zaměstnanců');

-- delete obsolete logging tables
DROP TABLE `ScriptRequest`;
DROP TABLE `ScriptRequestLog`;

UPDATE SitePage SET Name='AdminCoi' WHERE Id=13;

INSERT INTO Html (`LanguageId`, Name, Content) VALUES (0, 'OperatingSystems', 'Operating systems reported by installations');
INSERT INTO Html (`LanguageId`, Name, Content) VALUES (1, 'OperatingSystems', 'Operační systémy instalací');
DELETE FROM ScriptText WHERE Id=75;
DELETE FROM ScriptText WHERE Id=76;

INSERT INTO Html (`LanguageId`, Name, Content) VALUES (0, 'Statistics', 'Basic Statistics');
INSERT INTO Html (`LanguageId`, Name, Content) VALUES (1, 'Statistics', 'Základní statistiky');
DELETE FROM ScriptText WHERE Id=79;
DELETE FROM ScriptText WHERE Id=80;

ALTER TABLE `purchase`
	ALTER `Timestamp` DROP DEFAULT;
ALTER TABLE `purchase`
	CHANGE COLUMN `Timestamp` `Timestamp` TIMESTAMP NULL AFTER `Guid`;

INSERT INTO `test`.`html` (`Name`, `LanguageId`, `Content`) VALUES ('OlderEvents', '0', 'Older Events');
INSERT INTO `test`.`html` (`Name`, `Content`) VALUES ('OlderEvents', 'Starší události');

INSERT INTO `test`.`html` (`Name`, `Content`) VALUES ('OlderEventsLink', 'Starší události...');
INSERT INTO `test`.`html` (`Name`, `Content`) VALUES ('OlderEventsLink', 'Older events...');

UPDATE `test`.`scripttext` SET `Text`='<p>Na e-mailovou adresu %EMAIL% byl zaslán potvrzovací e-mail. Po klepnutí na odkaz v něm obsažený Vám bude vytvořen uživatelský účet se zadaným heslem.</p>\r\n\r\n<p>Doručení potvrzovacího mailu může trvat několik minut. Pokud potvrzovací e-mail nedostanete po delší dobu zkuste si také zkontrolovat složku nevyžádané pošty.</p>' WHERE  `Id`=214;

INSERT INTO `test`.`scripttext` (`ScriptId`, `LanguageId`, `Variable`, `Text`) VALUES ('13', '0', 'PageTitle', 'Confirmation');
INSERT INTO `test`.`scripttext` (`ScriptId`, `LanguageId`, `Variable`, `Text`) VALUES ('13', '1', 'PageTitle', 'Potvrzení');

UPDATE `test`.`html` SET `Name`='DeleteTests', `Content`='Delete test(s)' WHERE  `Id`=87;
UPDATE `test`.`html` SET `Name`='DeleteTests', `Content`='Smazat test(y)' WHERE  `Id`=88;

-- some scripts were removed
DELETE FROM `test`.`script` WHERE  `Id`=1;
DELETE FROM `test`.`script` WHERE  `Id`=7;
DELETE FROM `test`.`script` WHERE  `Id`=14;

ALTER TABLE ActivationKey
	DROP COLUMN Id;

INSERT INTO `test`.`html` (`Name`, `LanguageId`, `Content`) VALUES ('OrderCancel', '0', 'Cancel');
INSERT INTO `test`.`html` (`Name`, `LanguageId`, `Content`) VALUES ('OrderCancel', '1', 'Zrušit');
