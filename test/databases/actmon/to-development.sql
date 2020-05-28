/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

ALTER TABLE Form
	ADD COLUMN `Freezed` DATETIME NULL DEFAULT NULL AFTER `Month`;

UPDATE Form SET Freezed='2020-05-28 18:52:00' WHERE Uuid=0x672619df754a42858dd0537df6139e3b;

INSERT INTO Content (Name, Script, Parameters) VALUES ('AccountingForm', 'accounting/form-uuid.php', 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'accounting/form', 45, 0);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'ucetnictvi/formular', 45, 1);

ALTER TABLE UpdateRequest
	CHANGE COLUMN `Source` `Source` VARCHAR(15) NULL COLLATE 'ascii_general_ci' AFTER `AppVersionId`;
