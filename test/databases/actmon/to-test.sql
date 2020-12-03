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
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 1, '2019-10-01', 2, 'Pane english announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 1, '2019-10-01', 1, 'Česká událost ve sloupci');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 2, '2019-01-01', 2, 'Older english announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 2, '2019-01-01', 1, 'Starší česká událost');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 0, '2019-10-20', 2, 'Unpublished english announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (1, 0, '2019-10-20', 1, 'Nepublikovaná česká událost');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 1, '2019-10-01', 2, 'Emulatorica english announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 1, '2019-10-01', 1, 'Emulatorica událost ve sloupci');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 2, '2019-01-01', 2, 'Older Emulatorica announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 2, '2019-01-01', 1, 'Starší Emulatorica událost');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 0, '2019-10-20', 2, 'Unpublished Emulatorica announcement');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 0, '2019-10-20', 1, 'Nepublikovaná Emulatorica událost');

UPDATE ActivityDatabase SET Name='testcloud', Password='actmontest' WHERE Id=1;

DELETE FROM Invoice2Item WHERE InvoiceUuid IN
	(SELECT Uuid FROM Invoice2 WHERE IssueDate > '2020-05-21' GROUP BY Uuid);
DELETE FROM Invoice2File WHERE InvoiceUuid IN
	(SELECT Uuid FROM Invoice2 WHERE IssueDate > '2020-05-21' GROUP BY Uuid);
DELETE FROM Purchase WHERE Timestamp > '2020-05-21';
DELETE FROM Invoice2 WHERE IssueDate > '2020-05-21';

-- DELETE FROM `File`;
-- DELETE FROM FileNamed;
-- DELETE FROM Invoice2;
-- DELETE FROM Invoice2Item;
-- DELETE FROM Invoice2File;

INSERT INTO ShopCoupon(Uuid, Coupon) VALUES (0x87a5b7a4700b417394a78c32eb73b90a, 'RTSOFTDISTRIBUTOR30')
	ON DUPLICATE KEY UPDATE AccountId=NULL;

UPDATE Sequence SET Counter=10024 WHERE Uuid=0x3b04f845b6c1415588cf25055c0c340c;
