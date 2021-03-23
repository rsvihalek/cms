/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

DELETE FROM Site WHERE Dns='test.activitymon.com';

DELETE FROM UpdateRequest WHERE DATE(Timestamp)>'2021-02-01';

-- help.eset.com site from XML test
DELETE FROM Site WHERE Hash=0x780F6FBA852B4502699D7515C6515706AFAE8565;

UPDATE Site SET CategoryId=NULL WHERE Hash=0x7FF9A33E4807FB22656EF536A46399635958302D;

UPDATE ContentCategoryPath SET LanguageId=1, CategoryId=1, Path='obchod/fakturacni-udaje', ContentId=36, Published=1, PathType=1
  WHERE Id=69;
UPDATE ContentTemplate SET ContentId=36, Title='Fakturační údaje', Content='<p>Roman Švihálek, <a href=\"{{ url(\'go.ActivityMon.com\', \'redirectCompany\') }}\" target=\"_blank\">ActivityMon Software</a><br />\r\nTáborská 831/8<br />\r\n140 00 Praha 4 - Nusle<br />\r\nČeská republika</p>\r\n\r\n<p><b>Jsme plátci DPH</b></p>\r\n\r\n<p><b>IČ:</b> 686 63 455<br />\r\n<b>DIČ:</b> CZ7610184538</p>\r\n\r\n<p>Evidován u živnostenského odboru Městské části Praha 15, č. j. 03/03365/ŽO/Ká</p>\r\n\r\n<p><b>Bankovní spojení v rámci České republiky:</b><br />\r\nČíslo účtu: 2300390425/2010 (Fio banka, a.s.)</p>\r\n\r\n<!-- <p><b>Bankovní spojení na Slovensku:</b>\r\nČíslo účtu: 2300390425/8330 (Fio banka, a.s.)</p> -->\r\n\r\n<p><b>Mezinárodní bankovní spojení:</b><br />\r\nIBAN: CZ20 2010 0000 0023 0039 0425<br />\r\nBIC: FIOBCZPPXXX</p>'
  WHERE Id=6;

DELETE FROM ContentTemplate WHERE ContentId=(SELECT Id FROM Content WHERE Name='TestNew');
DELETE FROM Content WHERE Name='TestNew';
DELETE FROM ContentCategory WHERE Name='new category';

ALTER TABLE Content
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1000;
ALTER TABLE ContentCategory
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1000;
ALTER TABLE ContentTemplate
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1000;
ALTER TABLE ContentCategoryPath
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1000;
ALTER TABLE SiteFrontendCategory
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1000;

UPDATE Content SET Name='ShopBilling', Script=NULL, Parameters=0
  WHERE Id=36;

DELETE FROM MailSent WHERE Id>106;
DELETE FROM MailSentTo WHERE MailSentId>106;
DELETE FROM MailSentAttachment WHERE MailSentId>106;

DELETE FROM Resource WHERE Name='new-resource';
DELETE FROM ResourceFile WHERE NOT ResourceId IN (SELECT Id FROM Resource);
ALTER TABLE Resource
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=100;
ALTER TABLE ResourceFile
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1000;
