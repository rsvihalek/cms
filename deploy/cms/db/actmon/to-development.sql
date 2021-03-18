/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--INSERT INTO Announcement(CategoryId, Visible, Created, LanguageId, Text)
--VALUES(8, 1, '2021-02-01', 1, 'Stránky Rodicovska-kontrola.cz byly zprovozněny');
--INSERT INTO test.Announcement(CategoryId, Visible, Created, LanguageId, Text)
--VALUES(8, 1, '2021-02-01', 2, 'Site Rodicovska-kontrola.cz has been created');

UPDATE ContentCategoryPath SET `Path`='administration/content/categories-list'
	WHERE Id=101;
UPDATE ContentCategoryPath SET `Path`='administrace/obsah/seznam-kategorii'
	WHERE Id=102;

INSERT INTO Content (Name,Script,Parameters)
	VALUES ('AdminContentCategory', 'admin/content-category.php', 1);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (3, 'administration/content/category', 155, 2, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (3, 'administrace/obsah/kategorie', 155, 1, 1, 1, 0);
