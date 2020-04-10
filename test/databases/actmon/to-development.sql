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

INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0x3050848154dc440cb0543d97f0fbe2f1, 1, 2, 0, 'czc.cz');
INSERT INTO SubjectBilling (Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
    Country, RegistrationId, VatId)
    VALUES (0x3050848154dc440cb0543d97f0fbe2f1, 0x3050848154dc440cb0543d97f0fbe2f1, 'obchod@czc.cz', '313110000',
    NULL, NULL, 'CZC.cz s.r.o.', 'U Garáží 1611/1', 'Praha 7', '17000', NULL, 'Česká Republika',
    '25655701', 'CZ25655701');

INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0x327f0b4073e144c296cd34643b0e1c29, 1, 2, 0, 'O2');
INSERT INTO SubjectBilling (Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
    Country, RegistrationId, VatId)
    VALUES (0x327f0b4073e144c296cd34643b0e1c29, 0x327f0b4073e144c296cd34643b0e1c29, NULL, NULL,
    NULL, NULL, 'O2 Czech Republic a.s.', 'Za Brumlovkou 266/2', 'Praha 4 - Michle', '140 22', NULL, 'Česká Republika',
    '60193336', 'CZ60193336');

INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0xc0a99746c65e48f1bab525ffd19cbb9f, 1, 2, 0, 'ShareIt.de');
INSERT INTO SubjectBilling (Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
    Country, RegistrationId, VatId)
    VALUES (0xc0a99746c65e48f1bab525ffd19cbb9f, 0xc0a99746c65e48f1bab525ffd19cbb9f, NULL, NULL,
    NULL, NULL, 'Digital River GmbH', 'Scheidtweilerstr. 4', 'Cologne', '50933', NULL, 'Germany',
    '223/5804/6905', 'DE194149069');

INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0x950029495b8b4c2baa6c857a9408117d, 1, 2, 0, 'Zebra Systems');
INSERT INTO SubjectBilling (Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
    Country, RegistrationId, VatId)
    VALUES (0x950029495b8b4c2baa6c857a9408117d, 0x950029495b8b4c2baa6c857a9408117d, NULL, '+420596912961',
    NULL, NULL, 'ZEBRA SYSTEMS, s.r.o.', 'Opavská 6230/29a', 'Poruba', '70800', NULL, 'Česká Republika',
    '47675462', 'CZ47675462');

INSERT INTO Subject(Uuid, AccountId, Type, Deleted, Name) VALUES (0x0ff2feaadcda43e49d169d91562625c9, 1, 2, 0, 'kancelar24h.cz');
INSERT INTO SubjectBilling (Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
    Country, RegistrationId, VatId)
    VALUES (0x0ff2feaadcda43e49d169d91562625c9, 0x0ff2feaadcda43e49d169d91562625c9, NULL, '+420596912961',
    NULL, NULL, 'EKOSTYREN s.r.o.', 'U Řeky 804', 'Ostrava-Hrabová', '720 00', NULL, 'Česká Republika',
    '25850512', 'CZ25850512');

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

UPDATE Html SET Content='<p>Aplikace <i>Norton AntiVirus</i> hlásí produkty ActivityMon pokud je nalezne v počítači a brání v jejich činnosti. K tomu abyste mohli používat ActivityMon a <i>Norton Antivirus</i> souběžně, je potřeba provézt v aplikaci <i>Norton AntiVirus</i> změny nastavení.</p>\r\n\r\n<center><img src="http://images.activitymon.com/cz/norton/menu.png" /></center>\r\n\r\n<p>Nejprve spusťte aplikaci <i>Norton AntiVirus</i>: klepněte pravým tlačítkem myši na ikoně umístěné na liště úloh a vyberte příkaz <i>Otevřít Norton AntiVirus</i>.</p>\r\n\r\n<center><img src="http://images.activitymon.com/cz/norton/app.png" /></center>\r\n\r\n<p>V okně aplikace klepněte na odkaz <b>Nastavení</b>, viz obrázek.</p>\r\n\r\n<center><img width="550" src="http://images.activitymon.com/cz/norton/settings1.png" /></center>\r\n\r\n<p>V dialogu <i>Nastavení</i> v kategorii <i>Nastavení počítače</i> najděte položku <i>Vyloučení</i>/<i>Vyloučení z&nbsp;prověřování</i> a klepněte na odkaz <b>Konfigurovat</b> (vpravo od jména položky).</p>\r\n<p>Otevře se dialog <i>Vyloučení z prověřování</i>, v něm klepněte na obě tlačítka <b>Přidat</b>.</p>\r\n\r\n<center><img src="http://images.activitymon.com/cz/norton/add.png" /></center>\r\n\r\n<p>Zadejte cestu, do které jste nainstalovali ActivityMon, implicitně je tato cesta <i>C:\\Program Files\\ActivityMon Software\\ActivityMon</i>. Pokud byl ActivityMon nainstalován jako skrytý, <a href="/cs/podpora/kontakt">kontaktujte nás</a> - poradíme Vám jakou cestu zadat. Po zadání cesty klepněte na tlačítko <b>OK</b>.</p>\r\n\r\n<center><img width="550" src="http://images.activitymon.com/cz/norton/paths.png" /></center>\r\n\r\n<p>Po nastavení cest, které mají být vyloučeny z testování (viz obrázek), klepněte na tlačítko <b>OK</b>.</p>\r\n\r\n<center><img width="550" src="http://images.activitymon.com/cz/norton/settings2.png" /></center>\r\n\r\n<p>Dále je potřeba vyjmout signaturu aplikace ActivityMon z testování: v dialogu <i>Nastavení</i> nalezněte položku <i>Vyloučení</i>/<i>Vyloučení signatur</i> a klepněte na odkaz <b>Konfigurovat</b> (vpravo od jména položky).</p>\r\n\r\n<center><img src="http://images.activitymon.com/cz/norton/risk.png" /></center>\r\n\r\n<p>V dialogu <i>Vyloučení signatur</i> nalezněte položku <i>Spyware.ActivityLog</i>, označte ji a klepněte na tlačítko <b>Přidat</b>.</p>\r\n\r\n<center><img width="550" src="http://images.activitymon.com/cz/norton/signature.png" /></center>\r\n\r\n<p>Po nastavení signatur na vyloučení z testování klepněte na tlačítko <b>OK</b> a dialog <i>Nastavení</i> ukončete také klepnutím na tlačítko <b>OK</b>.</p>\r\n'
	WHERE Id=6;

UPDATE ContentTemplate SET Content='<p>Roman Švihálek, <a href="https://go.ActivityMon.com/?to=company&amp;lang=cz" target="_blank">ActivityMon Software</a><br />\r\nTáborská 831/8<br />\r\n140 00 Praha 4 - Nusle<br />\r\nČeská republika</p>\r\n\r\n<p><b>Jsme plátci DPH</b></p>\r\n\r\n<p><b>IČ:</b> 686 63 455<br />\r\n<b>DIČ:</b> CZ7610184538</p>\r\n\r\n<p>Evidován u živnostenského odboru Městské části Praha 15, č. j. 03/03365/ŽO/Ká</p>\r\n\r\n<p><b>Bankovní spojení v rámci České republiky:</b><br />\r\nČíslo účtu: 2300390425/2010 (Fio banka, a.s.)</p>\r\n\r\n<!-- <p><b>Bankovní spojení na Slovensku:</b>\r\nČíslo účtu: 2300390425/8330 (Fio banka, a.s.)</p> -->\r\n\r\n<p><b>Mezinárodní bankovní spojení:</b><br />\r\nIBAN: CZ20 2010 0000 0023 0039 0425<br />\r\nBIC: FIOBCZPPXXX</p>' WHERE Id=6;
UPDATE ContentTemplate SET Content='<p>Roman Svihalek, <a href="https://go.ActivityMon.com/?to=company&amp;lang=en" target="_blank">ActivityMon Software</a><br />\r\nTaborska 831/8<br />\r\n140 00 Praha 4 - Nusle<br />\r\nCzech Republic<br /></p>\r\n\r\n<p><b>We are VAT payers</b></p>\r\n\r\n<p><b>Registration Id:</b> 686 63 455<br />\r\n<b>VAT Registration Number:</b> CZ7610184538</p>\r\n\r\n<p><b>Bank contact from the Czech republic:</b>\r\nBank Account: 2300390425/2010 (held at Fio banka, a.s.)</p>\r\n\r\n<!-- <p><b>Bank contact from the Slovak republic:</b>\r\nBank Account: 2300390425/8330 (held at Fio banka, a.s.)</p> -->\r\n\r\n<p><b>International bank contact:</b><br />\r\nIBAN: CZ20 2010 0000 0023 0039 0425<br />\r\nBIC: FIOBCZPPXXX</p>' WHERE Id=7;

UPDATE Html SET Content='<p>Po přidání zboží do košíku a zadání fakturačních údajů obdržíte na svůj e-mail proforma fakturu s platebními údaji. Po uhrazení proforma faktury a připsání částky na náš bankovní účet bude vygenerována výsledná faktura (daňový doklad) a zakoupené předplatné, popř. aktivační klíč.</p>\r\n<p>Chcete-li pro platbu použít platební kartu, PayPal, atd. použijte prosím online obchod provozovaný společností Digital River: <a href="http://www.shareit.com/product.html?cart=1&amp;productid=300337380">zakoupit ActivityMon online</a>.</p>\r\n<p><center><a href="http://www.shareit.com/product.html?cart=1&amp;productid=300337380"><img src="https://static.activitymon.com/img/creditcards.png" /></a></center></p>' WHERE Id=185;

ALTER TABLE Log
	CHANGE COLUMN Script Resource VARCHAR(200) NOT NULL COLLATE 'ascii_general_ci' AFTER Timestamp;

ALTER TABLE Invoice2
	CHANGE COLUMN Type Type TINYINT NOT NULL AFTER Uuid;
ALTER TABLE Invoice2
	ADD COLUMN CurrencyId TINYINT NOT NULL DEFAULT 2 AFTER DueDate;
