/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--INSERT INTO Announcement(CategoryId, Visible, Created, LanguageId, Text)
--VALUES(8, 1, '2021-02-01', 1, 'Stránky Rodicovska-kontrola.cz byly zprovozněny');
--INSERT INTO Announcement(CategoryId, Visible, Created, LanguageId, Text)
--VALUES(8, 1, '2021-02-01', 2, 'Site Rodicovska-kontrola.cz has been created');

DELETE FROM Html WHERE Id IN (185, 215);

DELETE FROM ContentRedirect WHERE Id=19;
UPDATE ContentRedirect SET LanguageId=0 WHERE Id=18;

DELETE FROM ContentRedirect WHERE Id=22;
UPDATE ContentRedirect SET LanguageId=0 WHERE Id=21;

INSERT INTO Product (Name, SetupProductId, ProductCategoryId, ProductUnitId, Enabled, BoxUrl)
	VALUES ('Rodicovska-Kontrola.cz', 4, 1, 1, 1, 'https://static.activitymon.com/img/boxes/subscription.png');

UPDATE SetupProduct SET Name='cloud-parental' WHERE Id=4;
UPDATE Product SET BoxUrl=NULL WHERE Id=6;

ALTER TABLE Activation MODIFY COLUMN Product varchar(30) CHARACTER SET ascii COLLATE ascii_general_ci NOT NULL;
ALTER TABLE Activation ADD Aes256UserKey BINARY(32) DEFAULT NULL NULL AFTER ActivationKeyGuid;
ALTER TABLE Subscription ADD ProductId INT DEFAULT 1 NOT NULL AFTER PurchaseGuid;

INSERT INTO Subscription (Guid, ProductId, AccountId, Licenses, DatabaseId, ValidUntil)
	VALUES (0x8b1f07569f334c9f96c30a6329afdaa4, 8, 1, 3, 1, '2021-06-01');

UPDATE Resource SET Id=8 WHERE Id=4;
UPDATE ResourceFile SET ResourceId=8 WHERE Id=2;

UPDATE Resource SET Id=4 WHERE Id=1;
UPDATE ResourceFile SET ResourceId=4 WHERE Id=6;

INSERT INTO Resource (Id,Name) VALUES (1,'parental');

UPDATE Resource SET Id=9 WHERE Id=2;
UPDATE ResourceFile SET ResourceId=9 WHERE Id=7;

INSERT INTO Resource (Id,Name) VALUES (2,'commercial');

UPDATE Resource SET Id=10 WHERE Id=3;
UPDATE ResourceFile SET ResourceId=10 WHERE Id=1;

INSERT INTO Resource (Id,Name) VALUES (3,'network');

ALTER TABLE `Resource` MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;
