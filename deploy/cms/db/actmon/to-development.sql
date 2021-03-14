/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

CREATE UNIQUE INDEX FormRow_FormUuid_IDX USING BTREE ON FormRow (FormUuid,Name);

UPDATE ContentCategoryPath SET LanguageId=0 WHERE LanguageId IS NULL;
UPDATE ContentCategoryPath SET Http=1 WHERE Id IN(265);
UPDATE ContentCategoryPath SET Http=1 WHERE Id IN(226, 250, 267, 227, 228, 229, 230, 223, 224, 249, 225, 303, 264, 233, 234, 236, 235, 237, 239, 245, 277, 244, 238, 278, 241, 242, 266, 243, 231, 232, 246, 247, 248);

DELETE FROM Html WHERE Name IN ('OlderEventsLink', 'Validity', 'Updates', 'Months');
DROP TABLE ScriptText;
--DELETE FROM ScriptText WHERE Variable IN ('Computer1', 'Computer2', 'Computer5', 'User1', 'User2', 'User5', 'NeverExpires', 'WithoutVat', 'WithVat');

UPDATE SiteFrontendCategory SET Priority=100 WHERE Id=28;
UPDATE SiteFrontendCategory SET Priority=90 WHERE Id=27;
UPDATE SiteFrontendCategory SET Priority=80 WHERE Id=26;
--DELETE FROM SiteFrontendCategory WHERE Id=22;

--INSERT INTO Announcement(CategoryId, Visible, Created, LanguageId, Text)
--VALUES(8, 1, '2021-02-01', 1, 'Stránky Rodicovska-kontrola.cz byly zprovozněny');
--INSERT INTO test.Announcement(CategoryId, Visible, Created, LanguageId, Text)
--VALUES(8, 1, '2021-02-01', 2, 'Site Rodicovska-kontrola.cz has been created');

--INSERT INTO SiteFrontend (SiteId, Label, DefaultLanguageId, PageTemplate, GoogleAnalyticsId)
--VALUES(157, 'dev.ActivityMon.com', 1, 'sites/activitymon-com/page.html.twig', 'UA-10531605-1');
