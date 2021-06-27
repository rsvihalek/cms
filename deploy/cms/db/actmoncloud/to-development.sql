/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

ALTER TABLE `User` ADD Uuid binary(16) NOT NULL;
ALTER TABLE `User` ADD SidSha1Hash binary(20) NOT NULL;
ALTER TABLE `User` ADD DisplayName varchar(100) NULL;
ALTER TABLE `User` ADD AccountId int NOT NULL;
ALTER TABLE `User` CHANGE DomainId `Domain` varchar(50) DEFAULT NULL NULL;
ALTER TABLE `User` MODIFY COLUMN `Domain` varchar(50) DEFAULT NULL NULL;

DELETE FROM `User`;
ALTER TABLE `User` ADD CONSTRAINT User_UN UNIQUE KEY (Uuid);

--ALTER TABLE `Session` CHANGE UserId UserUuid binary(16) DEFAULT NULL NULL;
--ALTER TABLE `Session` MODIFY COLUMN UserUuid binary(16) DEFAULT NULL NULL;
ALTER TABLE `Session` DROP COLUMN SessionId;

CREATE TABLE UserMonitored (
	Uuid binary(16) NOT NULL,
	Name varchar(100) NOT NULL,
	CONSTRAINT UserMonitored_PK PRIMARY KEY (Uuid)
)
ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

ALTER TABLE `User` ADD UserMonitoredUuid binary(16) NULL;
ALTER TABLE `User` ADD Ignored BIT DEFAULT 0 NOT NULL;

ALTER TABLE AccountUser CHANGE UserId UserUuid BINARY(16) NOT NULL;
ALTER TABLE AccountUser MODIFY COLUMN UserUuid BINARY(16) NOT NULL;

--ALTER TABLE ApplicationUsage ADD Status TINYINT NOT NULL;
-- 0 - duration recalculation needed
-- 1 - duration valid

RENAME TABLE ApplicationUsage TO UsageApplication;
DROP TABLE WebSiteUsage;

CREATE TABLE UsageSite (
  `UserId` int(11) NOT NULL,
  `EnvironmentId` int(11) NOT NULL,
  `SiteId` INTEGER NOT NULL,
  `Date` date NOT NULL,
  `Duration` int(11) NOT NULL COMMENT 'in seconds'
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;
ALTER TABLE UsageSite
  ADD PRIMARY KEY (`UserId`,`EnvironmentId`,`SiteId`,`Date`) USING BTREE;

DROP TABLE Site;
CREATE TABLE `Site` (
  Id INTEGER NOT NULL,
  `Hash` binary(20) NOT NULL,
  `Dns` varchar(100) CHARACTER SET ascii NOT NULL,
  `CategoryId` int(11) DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;
ALTER TABLE `Site`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY (`Hash`);
