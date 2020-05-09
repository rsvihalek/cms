/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

DROP TABLE InvoiceItem;
DROP TABLE Invoice;

ALTER TABLE Invoice2
	ADD COLUMN `Accounted` DATE NULL AFTER `CounterpartyUuid`;
UPDATE Invoice2 SET Accounted=VatDate WHERE NOT VatDate IS NULL;
UPDATE Invoice2 SET Accounted=IssueDate WHERE VatDate IS NULL;
ALTER TABLE Invoice2
	CHANGE COLUMN `Accounted` `Accounted` DATE NOT NULL AFTER `CounterpartyUuid`;

UPDATE HttpMethod SET `Id`=3 WHERE  `Id`=2;
INSERT INTO HttpMethod (Id, Method) VALUES (2, 'HEAD');

CREATE TABLE Form (
	`Uuid` BINARY(16) NOT NULL,
	`Type` TINYINT NOT NULL,
	`Year` SMALLINT NOT NULL,
	`Portion` TINYINT NULL DEFAULT NULL,
	PRIMARY KEY (`Uuid`)
)
COLLATE='utf8_general_ci';
ALTER TABLE Form
	ADD COLUMN `AccountId` INT NOT NULL AFTER `Uuid`;
ALTER TABLE Form
	CHANGE COLUMN `Portion` `Quarter` TINYINT(4) NULL DEFAULT NULL AFTER `Year`,
	ADD COLUMN `Month` TINYINT(4) NULL DEFAULT NULL AFTER `Quarter`,
	ADD COLUMN `MinDate` DATE NOT NULL AFTER `Month`,
	ADD COLUMN `MaxDate` DATE NOT NULL AFTER `MinDate`;
ALTER TABLE Form
	ADD COLUMN `Dirty` BIT NOT NULL AFTER `MaxDate`;

CREATE TABLE FormType (
	`Id` TINYINT NOT NULL,
	`Name` VARCHAR(20) NOT NULL,
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_general_ci';
INSERT INTO FormType (Id, Name) VALUES (1, 'Souhrnné hlášení');
INSERT INTO FormType (Id, Name) VALUES (2, 'Kontrolní hlášení');
INSERT INTO FormType (Id, Name) VALUES (3, 'Přiznání DPH');

CREATE TABLE FormRow (
	`Id` INT NOT NULL,
	`FormUuid` BINARY(16) NOT NULL,
	`Name` VARCHAR(10) NOT NULL,
	`Value` DECIMAL(10,3) NOT NULL,
	`Generated` BIT NOT NULL,
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_general_ci';
ALTER TABLE FormRow
	ADD COLUMN `Label` VARCHAR(300) NOT NULL AFTER `Name`;
ALTER TABLE FormRow
	CHANGE COLUMN `Id` `Id` INT(11) NOT NULL AUTO_INCREMENT FIRST;

CREATE TABLE FormList (
	`Id` INT NOT NULL,
	`FormUuid` BINARY(16) NOT NULL,
	`Name` VARCHAR(10) NOT NULL,
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_general_ci';
ALTER TABLE FormList
	ADD COLUMN `Label` VARCHAR(300) NOT NULL COLLATE 'utf8_czech_ci' AFTER `Name`;
ALTER TABLE FormList
	CHANGE COLUMN `Id` `Id` INT(11) NOT NULL AUTO_INCREMENT FIRST;

CREATE TABLE FormListInvoice (
	`Id` INT NOT NULL,
	`ListId` INT(16) NOT NULL DEFAULT 0,
	`InvoiceUuid` BINARY(16) NOT NULL,
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_general_ci';
ALTER TABLE FormListInvoice
	CHANGE COLUMN `Id` `Id` INT(11) NOT NULL AUTO_INCREMENT FIRST;

CREATE TABLE FormSubject (
	`Id` INT NOT NULL AUTO_INCREMENT,
	`VatId` VARCHAR(15) NOT NULL,
	`Count` INT NOT NULL,
	`Amount` DECIMAL(10,3) NOT NULL,
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_general_ci';
ALTER TABLE FormSubject
	ADD COLUMN `FormUuid` BINARY(16) NOT NULL AFTER `Id`;

ALTER TABLE Content
	CHANGE COLUMN `Name` `Name` VARCHAR(30) NOT NULL COLLATE 'ascii_general_ci' AFTER `Id`;
UPDATE Content SET Script='accounting/accounting.php' WHERE Id=15;
UPDATE Content SET Name='AccountingInvoicesReceived', Script='accounting/invoices-received.php', Parameters=1 WHERE Id=37;
UPDATE Content SET Name='AccountingInvoicesNew', Script='accounting/invoices-new.php' WHERE Id=38;

UPDATE SiteContentPath SET Path='ucetnictvi/faktury/prijate' WHERE Id=71;
UPDATE SiteContentPath SET Path='accounting/invoices/received' WHERE Id=72;

UPDATE SiteContentPath SET Path='ucetnictvi/faktury/nova' WHERE Id=73;
UPDATE SiteContentPath SET Path='accounting/invoices/new' WHERE Id=74;

INSERT INTO Content (Name, Script, Parameters) VALUES ('AccountingControlReport', 'accounting/form-control.php', 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'accounting/control-report', 39, 0);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'ucetnictvi/kontrolni-hlaseni', 39, 1);

INSERT INTO Content (Name, Script, Parameters) VALUES ('AccountingVatReport', 'accounting/form-vat.php', 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'accounting/vat-report', 40, 0);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'ucetnictvi/priznani-k-dph', 40, 1);

INSERT INTO Content (Name, Script, Parameters) VALUES ('AccountingSummaryReport', 'accounting/form-summary.php', 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'accounting/summary-report', 41, 0);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'ucetnictvi/souhrnne-hlaseni', 41, 1);

INSERT INTO Content (Name, Script, Parameters) VALUES ('AccountingInvoicesIssued', 'accounting/invoices-issued.php', 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'accounting/invoices/issued', 42, 0);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'ucetnictvi/faktury/vydane', 42, 1);

INSERT INTO Content (Name, Script, Parameters) VALUES ('AccountingInvoicesProforma', 'accounting/invoices-proforma.php', 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'accounting/invoices/proforma', 43, 0);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'ucetnictvi/faktury/proforma', 43, 1);

CREATE TABLE CurrencyRate (
	`Id` INT NOT NULL AUTO_INCREMENT,
	`CurrencyId` TINYINT NOT NULL,
	`Date` DATE NOT NULL,
	`Rate` DECIMAL(10,3) NOT NULL,
	`BaseCurrencyId` TINYINT NOT NULL,
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_general_ci';
INSERT INTO CurrencyRate (CurrencyId, Date, Rate, BaseCurrencyId) VALUES (2, '2019-12-31', 25.410, 1);
INSERT INTO CurrencyRate (CurrencyId, Date, Rate, BaseCurrencyId) VALUES (2, '2020-01-31', 25.210, 1);
INSERT INTO CurrencyRate (CurrencyId, Date, Rate, BaseCurrencyId) VALUES (2, '2020-04-30', 27.095, 1);

DELETE FROM Invoice2Item WHERE Id=92;

INSERT INTO Content (Name, Script, Parameters) VALUES ('AccountingFormPdf', 'accounting/form-pdf.php', 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'accounting/pdf', 44, 0);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'ucetnictvi/pdf', 44, 1);

ALTER TABLE Mail
	CHANGE COLUMN `Name` `Name` VARCHAR(20) NOT NULL COLLATE 'ascii_general_ci' AFTER `Id`;
INSERT INTO Mail (`Name`) VALUES ('accounting-forms');
INSERT INTO MailTemplate (`MailId`, `LanguageId`, `Subject`, `Html`) VALUES (8, 1, 'Formuláře pro účetnictví', '<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n  <p>Je potřeba podat formuláře v příloze.</p>\r\n</body>\r\n</html>\r\n');

ALTER TABLE MailSentAttachment
	CHANGE COLUMN `Name` `Name` VARCHAR(30) NOT NULL COLLATE 'ascii_general_ci' AFTER `MailSentId`;

INSERT INTO SiteFrontend (`SiteHash`, `Label`, `CategoryId`, `DefaultLanguageId`, `PageTemplate`, `GoogleAnalyticsId`) VALUES
(0xe94f737b85e7682fddc066f2a5cb9c94b1440822, 'redirect.ActivityMon.com', NULL, NULL, NULL, NULL);

INSERT INTO Html (Name, LanguageId, Content) VALUES ('DownloadPdf', 0, 'Download PDF');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('DownloadPdf', 1, 'Stáhnout PDF');
