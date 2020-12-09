/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

RENAME TABLE Invoice2 TO Invoice;
RENAME TABLE Invoice2Item TO InvoiceItem;
RENAME TABLE Invoice2File TO InvoiceFile;

DELETE FROM ScriptText WHERE Variable IN ('Registration', 'Shop');

UPDATE ContentCategoryPath SET LanguageId=2 WHERE Id=49;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProductCategory1', 2, 'Parental Control Setup Package');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProductCategory2', 2, 'Employee Surveillance Setup Packge');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProductCategory3', 2, 'Network Surveillance Setup Package');

-- 'BeforeContact', 'FAQ'
DELETE FROM Html WHERE Name IN ('ConfirmationSent', 'CopyrightHeader');
UPDATE Html SET Content='(c) Copyright 2008 - 2021 Roman Svihalek, ActivityMon Software' WHERE Id=80;

UPDATE Content SET Script=NULL WHERE Id=18;
UPDATE Content SET Script='download/summary.php' WHERE Id=17;
UPDATE Content SET Script='download/parental.php' WHERE Id=19;
UPDATE Content SET Script='download/commercial.php' WHERE Id=20;
UPDATE Content SET Script='download/network.php' WHERE Id=21;
