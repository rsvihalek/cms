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
UPDATE SiteRequestOutput sro LEFT OUTER JOIN SiteRequest sr ON sro.RequestId=sr.Id
	SET sr.ResponseStatus=sro.Status;
ALTER TABLE SiteRequestOutput
	DROP COLUMN `Status`;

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
UPDATE ContentCategoryPath SET CategoryId=3 WHERE Id IN (4, 24, 20, 18, 5, 6, 7, 28, 8, 27, 23, 9, 10, 11, 17);
UPDATE ContentCategoryPath SET CategoryId=7 WHERE Id IN (73, 71, 84, 82, 88, 86, 90, 76, 78, 80);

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
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (1000, 0, 2);
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (1000, 4, 4);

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

-- Networica.com
INSERT INTO SiteFrontendCategory (SiteId, Priority, CategoryId) VALUES (1108, 0, 1);
