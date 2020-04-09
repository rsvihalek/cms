/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

INSERT INTO Content (Name, Script) VALUES ('AdminReceived', 'admin/received.php');
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'administrace/prijate-faktury', 37, 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'administration/received-invoices', 37, 0);
INSERT INTO Html (Name, LanguageId, Content) VALUES ('AdminReceived', '0', 'Received Invoices');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('AdminReceived', '1', 'Přijaté faktury');

INSERT INTO Content (Name, Script) VALUES ('AdminReceivedNew', 'admin/received-new.php');
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'administrace/prijate-faktury/nova', 38, 1);
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'administration/received-invoices/new', 38, 0);

CREATE TABLE File (
	Id INT NOT NULL AUTO_INCREMENT,
	HashSha1 BINARY(20) NOT NULL,
	Size INT NULL,
--	Content MEDIUMBLOB NOT NULL,
	PRIMARY KEY (Id)
)
COLLATE='utf8_general_ci';
ALTER TABLE File
	ADD COLUMN Type TINYINT NOT NULL AFTER Size;

CREATE TABLE FileNamed (
	Uuid BINARY(16) NOT NULL,
	Name VARCHAR(30) NOT NULL COLLATE 'utf8_general_ci',
	FileId INT NOT NULL,
	PRIMARY KEY (Uuid)
)
COLLATE='utf8_general_ci';

CREATE TABLE FileType (
	Id TINYINT NOT NULL,
	Name VARCHAR(30) NOT NULL COLLATE 'utf8_general_ci',
	Mime VARCHAR(30) NOT NULL COLLATE 'ascii_general_ci',
	Extension VARCHAR(4) NOT NULL COLLATE 'ascii_general_ci',
	PRIMARY KEY (Id)
)
COLLATE='utf8_general_ci';
INSERT INTO FileType (Id, Name, Mime, Extension) VALUES (1, 'Acrobat PDF', 'application/pdf', 'pdf');
INSERT INTO FileType (Id, Name, Mime, Extension) VALUES (2, 'JPEG picture', 'image/jpeg', 'jpeg');

CREATE TABLE Subject (
	Uuid BINARY(16) NOT NULL,
	Name VARCHAR(50) NOT NULL COLLATE 'utf8_general_ci',
	Comment TINYTEXT NULL DEFAULT NULL,
	PRIMARY KEY (`Uuid`)
)
COLLATE='utf8_general_ci';
ALTER TABLE Subject
	ADD COLUMN AccountId INT NULL DEFAULT NULL AFTER Uuid;
ALTER TABLE Subject
	ADD COLUMN Type TINYINT NULL DEFAULT NULL AFTER AccountId;
ALTER TABLE Subject
	ADD COLUMN Deleted BIT NOT NULL DEFAULT 0 AFTER Comment;
INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0xb6d7bc6fcead4b4b8d0780c1b2200dc6, 1, 0, 0, 'Roman Švihálek, ActivityMon Software');
INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0xba48cc22687c43dba65fbc9ff61363e8, 1, 1, 1, 'Altersis');
INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0xeb725d85c3fb4ff7b87ff82bdf4e9a2b, 1, 1, 0, 'CoolPeople.cz');

CREATE TABLE SubjectType (
	Id TINYINT NOT NULL,
	Name VARCHAR(10) NOT NULL COLLATE 'ascii_general_ci',
	Comment VARCHAR(100) NULL COLLATE 'utf8_general_ci',
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_general_ci';
INSERT INTO SubjectType (Id, Name, Comment) VALUES (0, 'Account', 'User account billing data');
INSERT INTO SubjectType (Id, Name, Comment) VALUES (1, 'Customer', 'Customer subject');
INSERT INTO SubjectType (Id, Name, Comment) VALUES (2, 'Supplier', 'Supplier subject');

ALTER TABLE AccountCustomer
	CHANGE COLUMN Guid Uuid BINARY(16) NOT NULL FIRST,
	CHANGE COLUMN AccountId SubjectUuid BINARY(16) NOT NULL AFTER Uuid,
	DROP PRIMARY KEY,
	ADD PRIMARY KEY (`Uuid`) USING BTREE,
	DROP INDEX `Guid`,
	ADD UNIQUE INDEX `Guid` (`Uuid`) USING BTREE;
RENAME TABLE AccountCustomer TO SubjectBilling;
ALTER TABLE SubjectBilling
	ADD COLUMN Invalidated TIMESTAMP NULL AFTER SubjectUuid;
ALTER TABLE SubjectBilling
	CHANGE COLUMN Invalidated Invalidated TIMESTAMP NULL DEFAULT NULL COMMENT 'Current billing has NULL here' AFTER SubjectUuid;
UPDATE SubjectBilling SET SubjectUuid=Uuid;
UPDATE SubjectBilling SET FirstName=NULL, LastName=NULL WHERE Uuid=0xBA48CC22687C43DBA65FBC9FF61363E8;
UPDATE SubjectBilling SET FirstName=NULL, LastName=NULL WHERE Uuid=0xEB725D85C3FB4FF7B87FF82BDF4E9A2B;
INSERT INTO SubjectBilling (Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
    Country, RegistrationId, VatId)
    VALUES (0xb6d7bc6fcead4b4b8d0780c1b2200dc6, 0xb6d7bc6fcead4b4b8d0780c1b2200dc6, 'svihalek@activitymon.com', '+420 602 686 074',
    'Roman', 'Švihálek', 'ActivityMon Software', 'Táborská 831/8', 'Praha 4', '140 00', 'Hlavní město Praha', 'Česká Republika', '686 63 455', 'CZ7610184538');

INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0x7d2c50463e8348b0b65fb8910a58c80d, 1, 2, 0, 'alza.cz');
INSERT INTO SubjectBilling (Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
    Country, RegistrationId, VatId)
    VALUES (0x7d2c50463e8348b0b65fb8910a58c80d, 0x7d2c50463e8348b0b65fb8910a58c80d, 'info@alza.cz', '+420 225 340 111',
    NULL, NULL, 'Alza.cz a.s.', 'Jankovcova 1522/53', 'Praha 7', '17000', NULL, 'Česká Republika', '27082440', 'CZ27082440');

INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0xaf34ac86d6f34eddb0371028aa27b108, 1, 2, 0, 'UPC');
INSERT INTO SubjectBilling (Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
    Country, RegistrationId, VatId)
    VALUES (0xaf34ac86d6f34eddb0371028aa27b108, 0xaf34ac86d6f34eddb0371028aa27b108, 'info@upc.cz', NULL,
    NULL, NULL, 'UPC Česká republika, s.r.o.', 'Závišova 5', 'Praha 4 - Nusle', '140 00', NULL, 'Česká Republika',
    '00562262', 'CZ00562262');

INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0x3be655488c7f4a89948497bf78630d67, 1, 2, 0, 'savana.cz');
INSERT INTO SubjectBilling (Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
    Country, RegistrationId, VatId)
    VALUES (0x3be655488c7f4a89948497bf78630d67, 0x3be655488c7f4a89948497bf78630d67, 'info@savana.cz', '+420 478 472 100',
    NULL, NULL, 'savana.cz s.r.o.', 'Lounská 983/43', 'Děčín', '405 01', NULL, 'Česká Republika',
    '28750659', 'CZ28750659');

ALTER TABLE InvoiceType
	CHANGE COLUMN Name Name VARCHAR(15) NOT NULL COLLATE 'ascii_general_ci' AFTER `Id`;
INSERT INTO InvoiceType (Id, Name) VALUES (3, 'received');
INSERT INTO InvoiceType (Id, Name) VALUES (4, 'credit note');

CREATE TABLE Invoice2 (
	Uuid BINARY(16) NOT NULL,
	Type INT NOT NULL,
	IssuerUuid BINARY(16) NULL DEFAULT NULL,
	ReceiverUuid BINARY(16) NULL DEFAULT NULL,
	PRIMARY KEY (Uuid)
)
COLLATE='utf8_general_ci';
ALTER TABLE Invoice2
	ADD COLUMN IssueDate DATE NULL AFTER ReceiverUuid,
	ADD COLUMN VatDate DATE NULL AFTER IssueDate,
	ADD COLUMN DueDate DATE NULL AFTER VatDate;
ALTER TABLE Invoice2
	ADD COLUMN Id VARCHAR(30) NOT NULL AFTER Type,
	ADD COLUMN VariableSymbol VARCHAR(30) NULL AFTER Id;
ALTER TABLE Invoice2
	CHANGE COLUMN Id Id VARCHAR(30) NULL COLLATE 'utf8_general_ci' AFTER `Type`;
ALTER TABLE Invoice2
	CHANGE COLUMN IssuerUuid SubjectAccountUuid BINARY(16) NOT NULL AFTER VariableSymbol,
	CHANGE COLUMN ReceiverUuid CounterpartyUuid BINARY(16) NULL DEFAULT NULL AFTER SubjectAccountUuid;

CREATE TABLE Invoice2Item (
  Id int(11) NOT NULL,
  InvoiceUuid binary(16) NOT NULL,
  Label varchar(100) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL,
  Quantity decimal(5,2) NOT NULL DEFAULT '0.00',
  Price decimal(10,3) NOT NULL DEFAULT '0.000',
  Vat decimal(10,3) NOT NULL DEFAULT '0.210'
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;
ALTER TABLE Invoice2Item
  ADD PRIMARY KEY (Id);
ALTER TABLE Invoice2Item
  MODIFY Id int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1;

CREATE TABLE Invoice2File (
	FileNamedUuid BINARY(16) NOT NULL,
	InvoiceUuid BINARY(16) NOT NULL,
	`Order` TINYINT NOT NULL DEFAULT 0,
	PRIMARY KEY (FileNamedUuid)
)
COLLATE='utf8_general_ci';
ALTER TABLE Invoice2File
	ADD COLUMN Uuid BINARY(16) NOT NULL FIRST,
	CHANGE COLUMN InvoiceUuid InvoiceUuid BINARY(16) NOT NULL AFTER Uuid,
	DROP PRIMARY KEY,
	ADD PRIMARY KEY (Uuid);

-- INSERT INTO Content (Name, Script, Parameters) VALUES ('AdminReceivedDownload', 'admin/received-download.php', 1);
-- INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'administrace/prijate-faktury/soubor', 39, 1);
-- INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'administration/received-invoiced/file', 39, 0);

DELETE FROM Html WHERE Id=108;
DELETE FROM Html WHERE Id=109;
