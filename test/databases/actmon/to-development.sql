/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

DROP TABLE SitePagePath;

RENAME TABLE Log TO Log2;

CREATE TABLE `Log` (
  `Timestamp` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `Script` varchar(40) CHARACTER SET ascii NOT NULL,
  `RemoteAddr` varchar(39) CHARACTER SET ascii NOT NULL,
  `Severity` tinyint(1) NOT NULL,
  `Text` text COLLATE utf8_czech_ci NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;
ALTER TABLE Log
	ADD COLUMN `Id` INT NOT NULL AUTO_INCREMENT FIRST,
	CHANGE COLUMN `Timestamp` `Timestamp` TIMESTAMP NOT NULL DEFAULT current_timestamp() AFTER `Id`,
	ADD PRIMARY KEY (`Id`);

ALTER TABLE ActivationKeyShop
	ALTER `Expiration` DROP DEFAULT;
ALTER TABLE ActivationKeyShop
	CHANGE COLUMN `Expiration` `Expiration` DATE NOT NULL AFTER `Hash`;

UPDATE Html SET Content='(c) Copyright 2009 - 2020 Roman Svihalek, ActivityMon Software' WHERE Id=80;
ALTER TABLE OSRole
	ALTER `Name` DROP DEFAULT;
ALTER TABLE OSRole
	CHANGE COLUMN `Name` `Name` VARCHAR(3) NOT NULL COLLATE 'ascii_general_ci' AFTER `Id`;

ALTER TABLE OSVersion
	ALTER `Label` DROP DEFAULT;
ALTER TABLE OSVersion
	CHANGE COLUMN `Label` `Label` VARCHAR(30) NOT NULL COLLATE 'ascii_general_ci' AFTER `Id`;

RENAME TABLE ScriptRequestMethod TO HttpMethod;

CREATE TABLE SiteRequestOutput (
	Id INT NOT NULL AUTO_INCREMENT,
	Status SMALLINT NOT NULL DEFAULT 200,
	Output MEDIUMTEXT NOT NULL,
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_czech_ci';
ALTER TABLE SiteRequestOutput
	ALTER Id DROP DEFAULT;
ALTER TABLE SiteRequestOutput
	CHANGE COLUMN Id RequestId INT(11) NOT NULL FIRST;
ALTER TABLE SiteRequestOutput
	CHANGE COLUMN `Output` `Output` MEDIUMBLOB NOT NULL DEFAULT '' AFTER `Status`;

DROP TABLE Script;

UPDATE ScriptText SET Text='<p>Heslo pro nový účet musí být vloženo dvakrát stejné.</p>' WHERE Id=218;

INSERT INTO `AccountCustomer` (`Guid`, `AccountId`, `Email`, `Phone`, `FirstName`, `LastName`, `Company`, `Street`, `City`, `Zip`, `State`, `Country`, `RegistrationId`, `VatId`) VALUES
(0xeb725d85c3fb4ff7b87ff82bdf4e9a2b, 1, 'tatiana.kralovic@coolpeople.cz', '731 889 295', '', '', 'CoolPeople a.s.', 'Na Strži 2102/61a', 'Praha 4 – Krč', '140 00', NULL, 'Česká Republika', '29034400', 'CZ29034400');

RENAME TABLE ActivationKeyShop TO ShopActivationKey;
