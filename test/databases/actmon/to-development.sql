/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

UPDATE Invoice2 SET CurrencyId=1;
ALTER TABLE Invoice2
	CHANGE COLUMN CurrencyId CurrencyId TINYINT(4) NOT NULL DEFAULT 1 AFTER DueDate;

ALTER TABLE Invoice2Item
	ADD COLUMN `Order` TINYINT NOT NULL DEFAULT 1 AFTER `Vat`;

UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=3;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=4;
UPDATE Invoice2Item SET `Order`='4' WHERE  `Id`=5;
UPDATE Invoice2Item SET `Order`='5' WHERE  `Id`=6;
UPDATE Invoice2Item SET `Order`='6' WHERE  `Id`=7;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=9;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=10;
UPDATE Invoice2Item SET `Order`='4' WHERE  `Id`=11;
UPDATE Invoice2Item SET `Order`='5' WHERE  `Id`=12;
UPDATE Invoice2Item SET `Order`='6' WHERE  `Id`=13;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=18;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=19;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=21;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=22;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=24;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=25;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=28;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=36;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=37;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=39;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=40;
UPDATE Invoice2Item SET `Order`='4' WHERE  `Id`=41;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=43;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=44;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=46;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=47;
UPDATE Invoice2Item SET `Order`='4' WHERE  `Id`=48;

ALTER TABLE SiteRequest
	CHANGE COLUMN `MethodId` `MethodId` TINYINT(4) NULL AFTER `RemoteAddrId`;
UPDATE SubjectBilling SET Phone=NULL WHERE Uuid=0x0FF2FEAADCDA43E49D169D91562625C9;

UPDATE Account SET DatabaseId=1;
ALTER TABLE Account
	CHANGE COLUMN DatabaseId DatabaseId INT(11) NOT NULL AFTER Administrator;

ALTER TABLE Subject
	CHANGE COLUMN Name Name VARCHAR(50) NULL COLLATE 'utf8_general_ci' AFTER Type;
ALTER TABLE Subject
	CHANGE COLUMN Type Type TINYINT(4) NOT NULL DEFAULT 0 AFTER AccountId;
UPDATE Subject SET Type=1 WHERE Uuid=0xC0A99746C65E48F1BAB525FFD19CBB9F;

ALTER TABLE SubjectBilling
	CHANGE COLUMN RegistrationId TaxId VARCHAR(15) NULL DEFAULT NULL COLLATE 'ascii_general_ci' AFTER Country;

UPDATE SubjectBilling SET Phone=NULL WHERE Uuid=0x0FF2FEAADCDA43E49D169D91562625C9;

-- 3
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0x8bc03b2a9720474bbcec491a932205f7, 3);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0x8bc03b2a9720474bbcec491a932205f7, 0x8bc03b2a9720474bbcec491a932205f7, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=3;

-- 6
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0xcc5393323e82448092520acb3bffe4b8, 6);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0xcc5393323e82448092520acb3bffe4b8, 0xcc5393323e82448092520acb3bffe4b8, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=6;

-- 7
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0x041486235a09421b826336d8dcb206a0, 7);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0x041486235a09421b826336d8dcb206a0, 0x041486235a09421b826336d8dcb206a0, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=7;

-- 8
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0xed0fe7c247ea40a9ae1536ec96a68134, 8);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0xed0fe7c247ea40a9ae1536ec96a68134, 0xed0fe7c247ea40a9ae1536ec96a68134, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=8;

-- 10
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0x9b80f27200134a1f8cdf32d27f433141, 10);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0x9b80f27200134a1f8cdf32d27f433141, 0x9b80f27200134a1f8cdf32d27f433141, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=10;

-- 11
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0x7a8568f2fe9b4d25b6ce3d508651eb7e, 11);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0x7a8568f2fe9b4d25b6ce3d508651eb7e, 0x7a8568f2fe9b4d25b6ce3d508651eb7e, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=11;

-- 12
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0x7588a9435635450584d060e37d0c08df, 12);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0x7588a9435635450584d060e37d0c08df, 0x7588a9435635450584d060e37d0c08df, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=12;

-- 14
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0x66f9bae4f3bc41cebb207b1ac7ecf95e, 14);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0x66f9bae4f3bc41cebb207b1ac7ecf95e, 0x66f9bae4f3bc41cebb207b1ac7ecf95e, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=14;

-- 15
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0x5c61f09fd4ae4bc9995182085936dbda, 15);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0x5c61f09fd4ae4bc9995182085936dbda, 0x5c61f09fd4ae4bc9995182085936dbda, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=15;

-- 16
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0xb90a2b931ff943f1800b34555ce4c531, 16);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0xb90a2b931ff943f1800b34555ce4c531, 0xb90a2b931ff943f1800b34555ce4c531, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=16;

-- 17
INSERT INTO Subject(Uuid, AccountId)
    VALUES(0xf91f933db2a44d88b6fb9c7829e297b2, 17);
INSERT INTO SubjectBilling(Uuid, SubjectUuid, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State,
	Country, TaxId, VatId)
	SELECT 0xf91f933db2a44d88b6fb9c7829e297b2, 0xf91f933db2a44d88b6fb9c7829e297b2, InvoiceEmail, InvoicePhone, InvoiceFirstName,
		InvoiceLastName, InvoiceCompany, InvoiceStreet, InvoiceCity, InvoiceZip, InvoiceState, InvoiceCountry, InvoiceRegistrationId,
		InvoiceVatId
	FROM Account WHERE Id=17;

ALTER TABLE Account
	CHANGE COLUMN InvoiceEmail Email VARCHAR(30) NOT NULL COLLATE 'ascii_general_ci' AFTER DatabaseId,
	DROP COLUMN InvoicePhone,
	DROP COLUMN InvoiceFirstName,
	DROP COLUMN InvoiceLastName,
	DROP COLUMN InvoiceCompany,
	DROP COLUMN InvoiceStreet,
	DROP COLUMN InvoiceCity,
	DROP COLUMN InvoiceZip,
	DROP COLUMN InvoiceState,
	DROP COLUMN InvoiceCountry,
	DROP COLUMN InvoiceRegistrationId,
	DROP COLUMN InvoiceVatId;

ALTER TABLE Invoice2
	ADD COLUMN `OrderUuid` BINARY(16) NULL DEFAULT NULL AFTER `Uuid`;
ALTER TABLE Invoice2
	CHANGE COLUMN `CurrencyId` `CurrencyId` TINYINT(4) NOT NULL DEFAULT 1 AFTER `DueDate`,
	ADD COLUMN `LanguageId` TINYINT NOT NULL DEFAULT 1 AFTER `CurrencyId`;
ALTER TABLE Invoice2
	ADD COLUMN `Payed` BIT NOT NULL DEFAULT 0 AFTER `DueDate`;

ALTER TABLE Invoice2File
	ADD COLUMN `Generated` BIT NOT NULL DEFAULT 0 AFTER `Order`;

-- FileNamed: Uuid => Id
ALTER TABLE FileNamed
	ADD COLUMN `Id` INT NOT NULL AUTO_INCREMENT FIRST,
	DROP PRIMARY KEY,
	ADD PRIMARY KEY (`Id`);
ALTER TABLE Invoice2File
	ADD COLUMN `FileNamedId` INT NULL AFTER `InvoiceUuid`;
UPDATE Invoice2File SET FileNamedId=(SELECT Id FROM FileNamed fn WHERE fn.Uuid=FileNamedUuid);
ALTER TABLE Invoice2File
	CHANGE COLUMN `FileNamedId` `FileNamedId` INT(11) NOT NULL AFTER `InvoiceUuid`,
	DROP COLUMN `FileNamedUuid`;
ALTER TABLE FileNamed
	DROP COLUMN `Uuid`;

UPDATE SubjectBilling SET `FirstName`='Jana', `LastName`='Příhodová' WHERE  `Uuid`=0xBA48CC22687C43DBA65FBC9FF61363E8;
UPDATE SubjectBilling SET `Phone`='+420 725 365 757' WHERE  `Uuid`=0xB6D7BC6FCEAD4B4B8D0780C1B2200DC6;
UPDATE SubjectBilling SET `Email`='info@activitymon.com', `TaxId`='68663455' WHERE  `Uuid`=0xB6D7BC6FCEAD4B4B8D0780C1B2200DC6;
UPDATE SubjectBilling SET `City`='Praha 4 - Nusle', `Country`='Czech Republic' WHERE  `Uuid`=0xB6D7BC6FCEAD4B4B8D0780C1B2200DC6;
