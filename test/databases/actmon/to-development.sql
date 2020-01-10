/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

UPDATE SitePage SET Script='activities/summary.php' WHERE Id=3;
UPDATE SitePage SET Script='admin/summary.php' WHERE Id=4;
UPDATE SitePage SET Script='admin/news.php' WHERE Id=5;
UPDATE SitePage SET Script='activities/websites.php' WHERE Id=6;
UPDATE SitePage SET Script='admin/logs.php' WHERE Id=7;
UPDATE SitePage SET Script='admin/orders.php' WHERE Id=8;
UPDATE SitePage SET Script='activities/applications.php' WHERE Id=9;
UPDATE SitePage SET Script='admin/websites.php' WHERE Id=10;
UPDATE SitePage SET Script='admin/importsites.php' WHERE Id=11;
UPDATE SitePage SET Script='scripts/older-events.php' WHERE Id=12;
UPDATE SitePage SET Script='admin/coi.php' WHERE Id=13;
UPDATE SitePage SET Script='activities/settings.php' WHERE Id=14;
UPDATE SitePage SET Script='admin/accounting.php' WHERE Id=15;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('AdminImportSites', '0', 'Import Websites');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('AdminImportSites', '1', 'Import webů');

ALTER TABLE UserAgent
	ALTER `Name` DROP DEFAULT;
ALTER TABLE UserAgent
	CHANGE COLUMN `Name` `Name` VARCHAR(300) NOT NULL COLLATE 'ascii_general_ci' AFTER `Id`;
