/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

-- set accounts' passwords
UPDATE AccountUser SET PasswordMd5=UNHEX('dcd9e8f9a88f48220b1eea4773890537') WHERE Login='info@activitymon.com';
UPDATE AccountUser SET PasswordMd5=UNHEX('dcd9e8f9a88f48220b1eea4773890537') WHERE Login='obchod@sofe.cz';

-- remove all user sessions
DELETE FROM AccountUserSession;
DELETE FROM ShopList;
DELETE FROM ShopListItem;

-- remove all pending confirmations
DELETE FROM Confirmation;
DELETE FROM ConfirmationAccount;
DELETE FROM ConfirmationUserMonitoring;

-- empty log tables
DELETE FROM Log;
DELETE FROM SiteRequest;
ALTER TABLE SiteRequest
	AUTO_INCREMENT=1;
DELETE FROM SiteRequestLog;
ALTER TABLE SiteRequestLog
	AUTO_INCREMENT=1;

-- prepare news
DELETE FROM Announcement;
ALTER TABLE Announcement
	AUTO_INCREMENT=1;
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 1, '2020-12-26', 2, 'Pane english announcement: <a href=''{{ path(''PageHome'') }}''>home</a>');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 1, '2020-12-26', 1, 'Česká událost ve sloupci: <a href=''{{ path(''PageHome'') }}''>domů</a>');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 2, '2020-12-26', 2, 'Older english announcement: <a href=''{{ path(''Support'') }}''>support</a>');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 2, '2020-12-26', 1, 'Starší česká událost: <a href=''{{ path(''Support'') }}''>podpora</a>');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 0, '2019-10-20', 2, 'Unpublished english announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 0, '2019-10-20', 1, 'Nepublikovaná česká událost');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 1, '2019-10-01', 2, 'Emulatorica english announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 1, '2019-10-01', 1, 'Emulatorica událost ve sloupci');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 2, '2019-01-01', 2, 'Older Emulatorica announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 2, '2019-01-01', 1, 'Starší Emulatorica událost');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 0, '2019-10-20', 2, 'Unpublished Emulatorica announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 0, '2019-10-20', 1, 'Nepublikovaná Emulatorica událost');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (8, 1, '2021-04-25', 2, 'English announcement of rodicovska-kontrola.cz: <a href=''{{ path(''parHome'') }}''>home</a>');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (8, 1, '2021-04-25', 1, 'Česká událost na rodicovska-kontrola.cz: <a href=''{{ path(''parHome'') }}''>domů</a>');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (8, 2, '2021-04-26', 2, 'Older english announcement of rodicovska-kontrola.cz');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (8, 2, '2021-04-26', 1, 'Starší česká událost na rodicovska-kontrola.cz');

UPDATE ActivityDatabase SET Name='testcloud', Password='actmontest' WHERE Id=1;

DELETE FROM InvoiceItem WHERE InvoiceUuid IN
	(SELECT Uuid FROM Invoice WHERE IssueDate > '2021-02-01' GROUP BY Uuid);
DELETE FROM InvoiceFile WHERE InvoiceUuid IN
	(SELECT Uuid FROM Invoice WHERE IssueDate > '2021-02-01' GROUP BY Uuid);
DELETE FROM Purchase WHERE Timestamp > '2021-02-01';
DELETE FROM Invoice WHERE IssueDate > '2021-02-01';

-- DELETE FROM `File`;
-- DELETE FROM FileNamed;
-- DELETE FROM Invoice;
-- DELETE FROM InvoiceItem;
-- DELETE FROM InvoiceFile;

INSERT INTO ShopCoupon(Uuid, Coupon) VALUES (0x87a5b7a4700b417394a78c32eb73b90a, 'RTSOFTDISTRIBUTOR30')
	ON DUPLICATE KEY UPDATE AccountId=NULL;

UPDATE Sequence SET Counter=10035 WHERE Uuid=0x3b04f845b6c1415588cf25055c0c340c;
UPDATE Sequence SET Counter=2000002 WHERE Uuid=0x09752a88a23a41e29781848cd0746997;

UPDATE Purchase SET Canceled=NULL WHERE Guid=0x0A9A2754B5F711E992D6E353F5D54CFA;
UPDATE Purchase SET Canceled=NULL WHERE Guid=0x5B36F666B84111E992D6E353F5D54CFA;

DELETE FROM ShopActivationKey;
INSERT INTO `ShopActivationKey` (`Id`, `Full`, `Type`, `CustomerNo`, `Licenses`, `ValidUntil`, `UpdateUntil`, `Hash`, `Expiration`) VALUES
(6, 'ATSF5-3LY1D-5SX4Y-YDYZ7-JNMA8', 'T', 10005, 5, NULL, '2022-04-01', 19971489585, '2021-04-01'),
(68, 'ACSFU-DLY1D-5SXNY-YDY2E-JEJMT', 'C', 10055, 6, NULL, '2022-04-01', 14065794803, '2021-04-01'),
(154, 'WHSFK-7LY1D-5SXZY-YDYMF-WRVUV', 'H', 10131, 1, NULL, '2022-04-01', 21529209867, '2021-04-01'),
(160, 'ASSFK-LLY1D-5SXZY-YDY5U-L92GH', 'S', 10134, 1, NULL, '2022-04-01', 1928059812, '2021-04-01'),
(162, 'ATSFK-6LY1D-5SXSY-YDYF1-YWN5T', 'T', 10136, 4, NULL, '2022-04-01', 29306042451, '2021-04-01'),
(213, 'ATSFK-ULY1D-5S55Y-YDY1X-4UH7F', 'T', 10137, 50, NULL, '2022-04-01', 21295501632, '2021-04-01');

-- sofe.cz coupon is invalid
UPDATE ShopCoupon SET ValidUntil='2021-01-01' WHERE Uuid=0xed05aa7ed50943e9ba6a56dc1d2fd4db;

UPDATE Config SET Value='86.49.249.35' WHERE Property='BackEndAddr';
