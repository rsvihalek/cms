/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

ALTER TABLE UserAgent ADD HashSha1 binary(20) NULL AFTER `Id`;
ALTER TABLE UserAgent MODIFY COLUMN Name varchar(500) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL;

ALTER TABLE FormType MODIFY COLUMN Name varchar(30) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL;
INSERT INTO FormType (Id, Name) VALUES (4, 'Přehled VZP');
INSERT INTO FormType (Id, Name) VALUES (5, 'Přehled ČSSZ');
INSERT INTO FormType (Id, Name) VALUES (6, 'Daň z příjmu fyzických osob');

ALTER TABLE FileNamed MODIFY COLUMN Name varchar(100) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL;

CREATE TABLE `FormFile` (
  `Uuid` binary(16) NOT NULL,
  `FormUuid` binary(16) NOT NULL,
  `Generated` bit(1) NOT NULL DEFAULT b'1',
  `Created` timestamp NOT NULL,
  `FileNamedId` int(11) NOT NULL,
  PRIMARY KEY (`Uuid`)
);

ALTER TABLE MailSentAttachment MODIFY COLUMN Name varchar(30) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL;

INSERT INTO FileType (Id, Name, Mime, Extension) VALUES (3, 'XML document', 'application/xml', 'xml');
INSERT INTO FileType (Id, Name, Mime, Extension) VALUES (4, 'Text file', 'text/plain', 'txt');
INSERT INTO FileType (Id, Name, Mime, Extension) VALUES (5, 'E-mail', 'application/vnd.ms-outlook', 'msg');
INSERT INTO FileType (Id, Name, Mime, Extension) VALUES (6, 'ZIP archive', 'application/zip', 'zip');

DELETE FROM Html WHERE Id=198;
DELETE FROM Html WHERE Id=199;

UPDATE SiteContentPath SET Path='accounting/form/pdf' WHERE Id=85;
UPDATE SiteContentPath SET Path='ucetnictvi/formular/pdf' WHERE Id=86;

INSERT INTO Content (Name, Script, Parameters) VALUES ('AccountingFormFile', 'accounting/form-file.php', 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'accounting/form/file', 46, 0);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'ucetnictvi/formular/soubor', 46, 1);
