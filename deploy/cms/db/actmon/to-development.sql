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
