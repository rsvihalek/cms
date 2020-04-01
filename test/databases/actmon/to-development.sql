/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

DROP TABLE Script;
DROP TABLE SitePagePath;

RENAME TABLE Log TO Log2;

CREATE TABLE `Log` (
  `Timestamp` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `Script` varchar(40) CHARACTER SET ascii NOT NULL,
  `RemoteAddr` varchar(39) CHARACTER SET ascii NOT NULL,
  `Severity` tinyint(1) NOT NULL,
  `Text` text COLLATE utf8_czech_ci NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;
ALTER TABLE Log
	ADD COLUMN `Id` INT NOT NULL AUTO_INCREMENT FIRST,
	CHANGE COLUMN `Timestamp` `Timestamp` TIMESTAMP NOT NULL DEFAULT current_timestamp() AFTER `Id`,
	ADD PRIMARY KEY (`Id`);

ALTER TABLE ActivationKeyShop
	ALTER `Expiration` DROP DEFAULT;
ALTER TABLE ActivationKeyShop
	CHANGE COLUMN `Expiration` `Expiration` DATE NOT NULL AFTER `Hash`;

UPDATE Html SET Content='(c) Copyright 2009 - 2020 Roman Svihalek, ActivityMon Software' WHERE Id=80;
ALTER TABLE OSRole
	ALTER `Name` DROP DEFAULT;
ALTER TABLE OSRole
	CHANGE COLUMN `Name` `Name` VARCHAR(3) NOT NULL COLLATE 'ascii_general_ci' AFTER `Id`;

ALTER TABLE OSVersion
	ALTER `Label` DROP DEFAULT;
ALTER TABLE OSVersion
	CHANGE COLUMN `Label` `Label` VARCHAR(30) NOT NULL COLLATE 'ascii_general_ci' AFTER `Id`;

RENAME TABLE ScriptRequestMethod TO HttpMethod;

CREATE TABLE SiteRequestOutput (
	Id INT NOT NULL AUTO_INCREMENT,
	Status SMALLINT NOT NULL DEFAULT 200,
	Output MEDIUMTEXT NOT NULL,
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_czech_ci';
ALTER TABLE SiteRequestOutput
	ALTER Id DROP DEFAULT;
ALTER TABLE SiteRequestOutput
	CHANGE COLUMN Id RequestId INT(11) NOT NULL FIRST;
ALTER TABLE SiteRequestOutput
	CHANGE COLUMN `Output` `Output` MEDIUMBLOB NOT NULL DEFAULT '' AFTER `Status`;

UPDATE ScriptText SET Text='<p>Heslo pro nový účet musí být vloženo dvakrát stejné.</p>' WHERE Id=218;

UPDATE PurchaseSource SET Name='ActivityMon.com' WHERE Id=2;
UPDATE PurchaseSource SET Name='ShareIt.de' WHERE Id=1;
ALTER TABLE PurchaseSource
	ADD COLUMN Url VARCHAR(250) NULL DEFAULT NULL AFTER Name;
UPDATE PurchaseSource SET Url='https://Account.ActivityMon.com' WHERE Id=2;

UPDATE MailTemplate SET Subject='Zrušení objednávky v obchodě %SHOPNAME%', Html='<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <p>Vážený zákazníku,</p>\r\n\r\n  <p>vzhledem k tomu, že jsme dosud neobdrželi Vaši platbu za objednávku na našem online obchodě\r\n  <a href="%SHOPURL%">%SHOPNAME%</a>, byla tato objednávka zrušena.</p>\r\n\r\n  <p>Variabilní symbol zrušené objednávky: %SYMBOL%<br />\r\n  Celková částka zrušené objednávky: %PRICE%</p>\r\n  \r\n  <p>V příloze tohoto mailu naleznete proforma fakturu zrušené objednávky.</p>\r\n\r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>S pozdravem a přáním hezkého dne<br />\r\n  ActivityMon Software tým</p>\r\n\r\n</body>\r\n</html>\r\n' WHERE Id=14;

INSERT INTO SitePage (Name, Script) VALUES ('Home', 'scripts/home.php');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('home', '16', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('uvod', '16', '1', '1');

INSERT INTO Html (Name, LanguageId, Content) VALUES ('IntroHeader', '1', '<h1>Produkty ActivityMon - investice do úspor a bezpečí</h1>\r\n<p>Vítáme vás na stránkách rodiny produktů ActivityMon, produktů které si kladou za cíl snížit vaše náklady, informovat vás o provedených činnostech na počítači a zvýšit tak efektivitu zpracování vašich dat, jejich bezpečí, popř. bezpečí osob vám blízkých.</p>\r\n');
DELETE FROM ScriptText WHERE Id=144;
DELETE FROM ScriptText WHERE Id=143;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('Intro', 1, '<h2>Rodičovská kontrola</h2>\r\n<center><a href="https://www.activitymon.com/cs/rodicovska-kontrola"><img alt="ActivityMon Parental Control" src="https://static.activitymon.com/img/boxes/parental/300.png" width="200" border="0" />\r\n<h3>ActivityMon Parental&nbsp;Control<h3></a></center>\r\n\r\n<table><tr>\r\n<th width="50"><center><a href="https://account.activitymon.com/download.php?product=parental">Vyzkoušejte si zdarma naši rodičovskou kontrolu</a></center></th>\r\n<th width="50"><center><a href="https://account.activitymon.com/shop.php">Zakupte si předplatné nebo aktivační klíč</a></center></th></tr>\r\n\r\n<tr><td width="50">Nabízíme našim uživatelům možnost si naši rodičovskou kontrolu po dobu sedmi dnů vyzkoušet, a to zcela zdarma, bez jakýchkoli poplatků a registrace!</td>\r\n<td width="50">Rodičovskou kontrolu si můžete snadno pořídit v našem obchodě, a to již od necelých 110,- Kč včetně DPH měsíčně!</td></tr></table>\r\n\r\n<h2>Sledování zaměstnanců</h2>\r\n<center><a href="https://www.activitymon.com/cs/sledovani-zamestnancu"><img alt="ActivityMon Workstation" src="https://static.activitymon.com/img/boxes/workstation/300.png" width="200" border="0" /><img alt="ActivityMon Server" src="https://static.activitymon.com/img/boxes/server/300.png" width="200" border="0" /><img alt="ActivityMon Terminal Server" src="https://static.activitymon.com/img/boxes/terminal/300.png" width="200" border="0" /></a></center>\r\n\r\n<table><tr>\r\n<th width="50"><center><a href="https://account.activitymon.com/download.php?product=commercial">Vyzkoušejte si zdarma naše produkty pro sledování zaměstnanců</a></center></th>\r\n<th width="50"><center><a href="https://account.activitymon.com/shop.php">Zakupte si aktivační klíč</a></center></th></tr>\r\n\r\n<tr><td width="50">Nabízíme našim uživatelům možnost si naše produkty pro firemní prostředí po dobu sedmi dnů vyzkoušet, a to zcela zdarma, bez jakýchkoli poplatků a registrace!</td>\r\n<td width="50">Pro používání produktů ActivityMon pro firemní prostředí je zapotřebí aktivační klíč, který si můžete snadno zakoupit v našem obchodě. Používat je tak můžete během několika minut!</td></tr></table>\r\n\r\n<p>Produkty ActivityMon používají tisíce zákazníků z více než 14ti zemí po celém světě - zjistěte proč a vyzkoušejte je i vy!</p>\r\n\r\n<h2>Porovnání produktů</h2>\r\n<table>\r\n\r\n<tr>\r\n<th width="300"></th>\r\n\r\n<th width="100"><center><a href="https://www.activitymon.com/cs/rodicovska-kontrola"><img alt="ActivityMon Parental Control" src="https://static.activitymon.com/img/boxes/parental/150.png" border="0"><br/>ActivityMon Parental&nbsp;Control</a></center></th>\r\n\r\n<th width="100"><center><a href="https://www.activitymon.com/cs/produkty/corporate"><img alt="ActivityMon Workstation" src="https://static.activitymon.com/img/boxes/workstation/150.png" border="0"><br/>ActivityMon Workstation</a></center></th>\r\n\r\n<th width="100"><center><a href="https://www.activitymon.com/cs/produkty/server"><img alt="ActivityMon Server" src="https://static.activitymon.com/img/boxes/server/150.png" border="0"><br/>ActivityMon (Terminal)&nbsp;Server</a></center></th>\r\n\r\n<th width="100"><center><a href="https://www.activitymon.com/cs/produkty/enterprise"><img alt="ActivityMon Enterprise" src="https://static.activitymon.com/img/boxes/network/150.png" border="0"><br/>ActivityMon Enterprise</a></center></th>\r\n\r\n</tr>\r\n\r\n<tr>\r\n<td>Microsoft&reg; Windows&reg; 10/8.1/8/7/Vista/XP\r\n(32ti i 64ti bitové verze)</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Microsoft&reg; Windows&reg; Server 2016/2012 (R2)/2008 (R2)/2003\r\n(32ti i 64ti bitové verze)</td>\r\n</td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Komerční a vládní použití</td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Historie přihlášení uživatelů</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Neviditelné sledování (volitelné)</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Sledování klávesnice (volitelné)</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Screenshoty (volitelné)</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Historie navštívených webových stránek (volitelné)<br />\r\n<img src="https://static.activitymon.com/img/chrome/16.png" width="16" height="16" />Google&nbsp;Chrome <img src="https://static.activitymon.com/img/firefox/116.png" width="16" height="16" />Mozilla&nbsp;Firefox <img src="https://static.activitymon.com/img/edge/74.png" width="16" height="16" />Microsoft&nbsp;Edge<br />\r\n<img src="https://static.activitymon.com/img/opera/128.png" width="16" height="16" />Opera <img src="https://static.activitymon.com/img/ie/289.png" width="16" height="16" />Internet&nbsp;Explorer</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Historie používaných aplikací</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Detekce připojených/odpojených zařízení (volitelná)</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<!-- <tr>\r\n<td>Šifrovaná data aplikace (256ti bitový AES)</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr> -->\r\n\r\n<!-- <tr>\r\n<td>Heslem chráněná odinstalace</td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr> -->\r\n\r\n<tr>\r\n<td>Uživatelský souhlas s&nbsp;monitorováním (volitelný)</td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Uživatelský popis činnosti (volitelný)</td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Detekce nečinnosti uživatele</td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Distribuce aktivit (LAN, FTP, SMTP e-mail)</td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<!-- <tr>\r\n<td>Vzdálený přístup *</td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Vzdálená instalace *</td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Správa rozsáhlých sítí *</td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné"></center></td>\r\n<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné"></center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Platnost aktivačního klíče</td>\r\n<td><center>navždy</center></td>\r\n<td><center>navždy</center></td>\r\n<td><center>navždy</center></td>\r\n<td><center>navždy</center></td>\r\n</tr>\r\n\r\n<tr>\r\n<td>Aktualizace produktu</td>\r\n<td><center>12 měsíců</center></td>\r\n<td><center>12 měsíců</center></td>\r\n<td><center>12 měsíců</center></td>\r\n<td><center>12 měsíců</center></td>\r\n</tr> -->\r\n\r\n</table>\r\n<p>Kompletní porovnání produktů naleznete <a href="https://www.activitymon.com/cs/porovnani">zde</a>.</p>');
DELETE FROM ScriptText WHERE Id=99;
DELETE FROM ScriptText WHERE Id=100;

INSERT INTO SitePage (Name, Script) VALUES ('Download', 'scripts/download.php');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ke-stazeni', '17', '1', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('download', '17', '0', '1');

INSERT INTO SitePage (Name, Script) VALUES ('Support', 'scripts/support.php');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('podpora', '18', '1', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('support', '18', '0', '1');

INSERT INTO Html (Name, LanguageId, Content) VALUES ('BeforeContact', '1', '<h1 class="page-title">Než nás budete kontaktovat</h1>\r\n\r\n<p>Před tím než budete kontaktovat technickou podporu podívejte se na <a href="#faq">často kladené otázky</a>, odpověď možná naleznete již tam.</p>\r\n\r\n<p>Zkontrolujte si také zda používáte nejnovější dostupnou verzi aplikace, jak to udělat popisuje odstavec Jak aktualizovat ActivityMon. Případný problém může být již v aktuálních verzích vyřešen, navíc novější verze mohou obsahovat i novou funkcionalitu.</p>\r\n\r\n<p>Technická podpora je poskytována pouze na nejnovější verze produktů ActivityMon. Technická podpora není poskytována na problémy způsobené produkty třetích stran nebo na staré verze produktů ActivityMon.</p>\r\n');
DELETE FROM ScriptText WHERE Id=91;
DELETE FROM ScriptText WHERE Id=92;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('FAQ', 1, '<a name="faq"><h1 class="page-title">Často kladené otázky (FAQ)</h1></a>\r\n\r\n<div><a class="faq-question" onclick="switchElement(\'faq-answer-1\')">\r\n<span class="fieldset-legend">Fungují produkty ActivityMon na Microsoft&reg;&nbsp;Windows&reg;&nbsp;10?</span></a>\r\n<div id="faq-answer-1" class="faq-answer">Ano, fungují. A nejen to: aktuálně jsou produkty ActivityMon přímo na Windows&reg;&nbsp;10 vyvíjeny. Rodina produktů ActivityMon je testována pro 32bitové i 64bitové verze operačních systémů společnosti Microsoft&reg;<img src="https://static.activitymon.com/windows16.png" />&nbsp;<i><b>Windows&reg;&nbsp;10/8.1/8/7/Vista/XP</b></i>. Serverové produkty jsou pak určeny pro serverové operační systémy Microsoft&reg;\r\n<img src="https://static.activitymon.com/windows16.png" />&nbsp;<i><b>Windows&reg;&nbsp;Server&nbsp;2016/2012 (R2)/2008 (R2)/2003</b></i>\r\ntéže firmy.\r\n\r\n<table><tr><td>\r\n<center><img alt="Microsoft Windows" src="https://static.activitymon.com/img/win/400.png" width="60" height="60" align="left" />Windows&reg; 10<br />\r\nWindows&reg; 8.1/8/7<br />\r\nWindows&reg; Vista/XP</center>\r\n</td><td>\r\n<center><img alt="Microsoft Windows" src="https://static.activitymon.com/img/win/400.png" width="60" height="60" align="left" />Windows&reg; Server 2016<br />\r\nWindows&reg; Server 2012 (R2)/2008 (R2)<br />\r\nWindows&reg; Server 2003</center></td></tr></table></div>\r\n</div>\r\n\r\n<div><a class="faq-question" onclick="switchElement(\'faq-answer-7\')">\r\n<span class="fieldset-legend">Před lety jsem si zakoupil(a) licenci navždy. Aktivační klíč mi ale nejde použít s aktuální verzí,\r\nv čem je problém?</span></a>\r\n<div id="faq-answer-7" class="faq-answer">Prodávané aktivační klíče jsou časově neomezené a můžete je používat bez omezení\r\ns verzemi, které spadají do zakoupeného období aktualizací, které ale omezené je (viz informace na Vaší aktivační kartě).\r\nAktualizace jsou u všech stávajících produktů omezeny na 12 měsíců, u starších produktů ActivityMon Home/Family byly omezeny\r\nna 5 měsíců.<br />\r\nNejsme schopni doživotně dodávat bezplatně aktualizace našich produktů.</div>\r\n</div>\r\n        \r\n<div><a class="faq-question" onclick="switchElement(\'faq-answer-2\')">\r\n<span class="fieldset-legend">Kolik licencí je potřeba zakoupit?</span></a>\r\n<div id="faq-answer-2" class="faq-answer">Licenční politika produktů ActivityMon je založena čistě na počtu sledovaných počítačů: počet zakoupených\r\nlicencí musí být alespoň stejný s počtem monitorovaných počítačů. <b>Není potřeba kupovat licence pro instalace aplikace\r\npoužívané pouze pro prohlížení monitorovaných dat.</b> To je výhoda oproti konkurenčním produktům, které většinou vyžadují\r\nzakoupení licencí i pro takovéto instalace.</div>\r\n</div>\r\n\r\n<div><a class="faq-question" onclick="switchElement(\'faq-answer-3\')">\r\n<span class="fieldset-legend">Je možné získat zkušební verze produktů ActivityMon?</span></a>\r\n<div id="faq-answer-3" class="faq-answer">Ano, testovací verze pro všechny produkty ActivityMon je dostupná v sekci\r\n<a href="/cs/ke-stazeni">Ke stažení</a>. Verzi je možné bezplatně používat až po&nbsp;dobu 15ti dnů abyste si mohli vyzkoušet\r\njejí vlastnosti a funkce.</div>\r\n</div>\r\n\r\n<div><a class="faq-question" onclick="switchElement(\'faq-answer-4\')">\r\n<span class="fieldset-legend">Nelze vložit aktivační klíč, ActivityMon hlásí chybu 0x00004E88. V čem je problém?</span></a>\r\n<div id="faq-answer-4" class="faq-answer">Snažíte se aktivovat verzi aplikace, která již nespadá do Vašeho aktualizačního\r\nobdobí. Řešením je instalace verze, která byla vydána ještě v rámci zakoupených aktualizací, nebo zakoupením aktualizací\r\nproduktů ActivityMon.</div>\r\n</div>\r\n\r\n<div><a class="faq-question" onclick="switchElement(\'faq-answer-5\')">\r\n<span class="fieldset-legend">Nelze vložit aktivační klíč pro produkt ActivityMon Parental&nbsp;Control, aplikace píše že jej nelze použít se stávající verzí. V čem je problém?</span></a>\r\n<div id="faq-answer-5" class="faq-answer">S největší pravděpodobností máte nainstalovanou komerční verzi produktů ActivityMon.\r\nStáhněte a nainstalujte si instalační balík označený jako ActivityMon Parental Control - instalaci lze provézt přes stávající\r\nkomerční verzi, jinak řečeno není nutné ji nejprve odinstalovat.</div>\r\n</div>\r\n\r\n<div><a class="faq-question" onclick="switchElement(\'faq-answer-6\')">\r\n<span class="fieldset-legend">Může být ActivityMon používán společně s nainstalovaným antivirovým programem?</span></a>\r\n<div id="faq-answer-6" class="faq-answer">ActivityMon je permanentně testován s dostupnými verzemi antivirů\r\n<a target="_blank" href="https://www.microsoft.com/cs-cz/windows/comprehensive-security">Windows&nbsp;Defender</a>,\r\n<a target="_blank" href="http://www.avg.com">AVG</a> a <a target="_blank" href="http://www.avast.com">Avast Antivirus</a>.\r\nNávody jak nastavit jednotlivé antivirové produkty:<br />\r\n<a target="_blank" href="https://www.activitymon.com/cs/jak/nastavit-avast-antivirus">Avast Antivirus</a><br />\r\n<a target="_blank" href="https://www.activitymon.com/cs/jak/nastavit-avg-antivirus">AVG Antivirus</a><br />\r\n<a target="_blank" href="https://www.activitymon.com/cs/jak/nastavit-norton-antivirus">Norton Antivirus</a></div>\r\n</div>\r\n\r\n<div><a class="faq-question" onclick="switchElement(\'faq-answer-8\')">\r\n<span class="fieldset-legend">Ztratil(a)/zapomněl(a) jsem své přístupové heslo k aplikaci ActivityMon. Je možné je\r\nnějak získat či obnovit?</span></a>\r\n<div id="faq-answer-8" class="faq-answer">ActivityMon zcela záměrně neumožňuje jakýkoli přístup k datům při ztrátě\r\nhesla. V takovéto situaci zbývá jediná možnost a tou je aplikaci odinstalovat a nainstalovat ji znovu. Bohužel, tím\r\nsamozřejmě přijdete o dosud zaznamenaná data.</div>\r\n</div>\r\n\r\n<br />\r\n\r\n<p>E-mail: <a href="mailto:podpora@activitymon.com">podpora@activitymon.com</a></p>\r\n\r\n<table class="invisible">\r\n\r\n        <tr class="invisible"><td class="invisible">Pondělí</td><td class="invisible">8:00 - 16:00</td></tr>\r\n        <tr class="invisible"><td class="invisible">Úterý</td><td class="invisible">8:00 - 16:00</td></tr>\r\n        <tr class="invisible"><td class="invisible">Středa</td><td class="invisible">8:00 - 16:00</td></tr>\r\n        <tr class="invisible"><td class="invisible">Čtvrtek</td><td class="invisible">8:00 - 16:00</td></tr>\r\n        <tr class="invisible"><td class="invisible">Pátek</td><td class="invisible">8:00 - 16:00</td></tr>\r\n        \r\n</table>\r\n<p>Tel.: +420 725 365 757</p>\r\n');
DELETE FROM ScriptText WHERE Id=89;
DELETE FROM ScriptText WHERE Id=90;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProductCategory1', '1', 'Instalační balík rodičovské kontroly');
DELETE FROM ScriptText WHERE Id=145;
DELETE FROM ScriptText WHERE Id=146;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProductCategory2', '1', 'Instalační balík sledování zaměstnanců');
DELETE FROM ScriptText WHERE Id=147;
DELETE FROM ScriptText WHERE Id=148;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProductCategory3', '1', 'Instalační balík síťového úložiště sledování zaměstnanců');
DELETE FROM ScriptText WHERE Id=263;
DELETE FROM ScriptText WHERE Id=264;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('DownloadTrial', '0', '<p>ActivityMon works without activation for 7 days from the first installation so you can freely test if it meets your requirements and needs. After 7 days of the trial period you have to activate product with the activation key which can be obtained simply through our <a href="/en/shop">online shop</a>.</p>\r\n');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('DownloadTrial', '1', '<p>ActivityMon lze bezplatně používat po dobu sedmi dnů od první instalace, máte tak dostatek času na jeho otestování před vlastní koupí. Po zkušebních sedmi dnech musíte program aktivovat aktivačním klíčem, který můžete snadno zakoupit v <a href="/shop.php">našem obchodě</a>.</p>\r\n');
DELETE FROM ScriptText WHERE Id=159;
DELETE FROM ScriptText WHERE Id=160;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('BuildReleased', '0', 'Build %1, released on %2');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('BuildReleased', '1', 'Build %1, uvolněn %2');
DELETE FROM ScriptText WHERE Id=149;
DELETE FROM ScriptText WHERE Id=150;

INSERT INTO SitePage (Name, Script) VALUES ('DownloadParental', 'scripts/download-parental.php');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ke-stazeni/rodicovska-kontrola', '19', '1', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('download/parental-control', '19', '0', '1');

INSERT INTO Html (Name, Content) VALUES ('avast-label', 'Avast Antivirus');
INSERT INTO Html (Name, Content) VALUES ('avg-label', 'AVG Antivirus');
INSERT INTO Html (Name, Content) VALUES ('cis-label', 'Comodo Internet Security');
INSERT INTO Html (Name, Content) VALUES ('nav-label', 'Norton Antivirus');
DELETE FROM ScriptText WHERE Id=155;
DELETE FROM ScriptText WHERE Id=156;
DELETE FROM ScriptText WHERE Id=261;
DELETE FROM ScriptText WHERE Id=262;
DELETE FROM ScriptText WHERE Id=151;
DELETE FROM ScriptText WHERE Id=152;
DELETE FROM ScriptText WHERE Id=153;
DELETE FROM ScriptText WHERE Id=154;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProblemAv', '0', 'Do you use any of the following problematic antivirus? Click on the name you use to show guide how to set-up it...');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProblemAv', '1', 'Používáte některý z následujících problémových antivirů? Pokud ano klepněte na jméno příslušného výtvoru pro zobrazení návodu jak jej nastavit...');
DELETE FROM ScriptText WHERE Id=157;
DELETE FROM ScriptText WHERE Id=158;

ALTER TABLE SitePage
	CHANGE COLUMN Script Script VARCHAR(50) NULL DEFAULT NULL COLLATE 'ascii_general_ci' AFTER Name;
INSERT INTO SitePage (Name, Script) VALUES ('DownloadCommercial', 'scripts/download-commercial.php');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ke-stazeni/sledovani-zamestnancu', '20', '1', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('download/employee-monitoring', '20', '0', '1');

INSERT INTO SitePage (Name, Script) VALUES ('DownloadNetwork', 'scripts/download-network.php');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ke-stazeni/sledovani-site', '21', '1', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('download/network-monitoring.php', '21', '0', '1');

INSERT INTO SitePage (Name, Script) VALUES ('AccountRegistration', 'scripts/registration.php');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ucet/registrace', '22', '1', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('account/registration', '22', '0', '1');

INSERT INTO Html (Name, LanguageId, Content) VALUES ('DiffPasswords', '0', 'You have entered different account passwords.');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('DiffPasswords', '1', 'Heslo pro nový účet musí být vloženo dvakrát stejné.');
DELETE FROM ScriptText WHERE Id=217;
DELETE FROM ScriptText WHERE Id=218;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('EmailRegistered', '0', 'Entered e-mail is already registered');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('EmailRegistered', '1', 'Zadaná e-mailová adresa je již registrována.');
DELETE FROM ScriptText WHERE Id=215;
DELETE FROM ScriptText WHERE Id=216;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('AccountMail', '1', '<p>Na e-mailovou adresu %EMAIL% byl zaslán potvrzovací e-mail. Po klepnutí na odkaz v něm obsažený Vám bude vytvořen uživatelský účet se zadaným heslem.</p>\r\n\r\n<p>Doručení potvrzovacího mailu může trvat několik minut. Pokud potvrzovací e-mail nedostanete po delší dobu zkuste si také zkontrolovat složku nevyžádané pošty.</p>');
DELETE FROM ScriptText WHERE Id=214;
DELETE FROM ScriptText WHERE Id=213;

INSERT INTO SitePage (Name, Script) VALUES ('Confirmation', 'scripts/confirmation.php');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('potvrzeni', '23', '1', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('confirmation', '23', '0', '1');

UPDATE SitePage SET Name='PageNotFound' WHERE Id=1;

ALTER TABLE SitePage
	ADD COLUMN Parameters TINYINT NOT NULL DEFAULT 0 AFTER Script;
UPDATE SitePage SET Parameters=1 WHERE Id=23;

UPDATE MailTemplate SET Html='<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <p>Vážený uživateli,</p>\r\n\r\n  <p>obdrželi jsme žádost o vytvoření uživatelského účtu na portálu\r\n  <a href="https://%SITE%">%SITE%</a> pro tuto mailovou adresu.\r\n  Pokud jste tuto žádost zaslal(a) Vy klepněte pro potvrzení na tento odkaz:</p>\r\n\r\n  <p><a href="https://%SITE%/cs/potvrzeni/%CONFIRMATIONGUID%">https://%SITE%/cs/potvrzeni/%CONFIRMATIONGUID%</a></p>\r\n\r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>V případě, že jste o vytvoření uživatelského účtu nezažádali, se omlouváme za nevyžádanou poštu. Tento\r\n  e-mail prostě ignorujte a smažte jej, žádná další akce z Vaší strany není potřeba - účet nebude vytvořen.</p>\r\n\r\n  <p>S pozdravem a přáním hezkého dne<br />\r\n  ActivityMon Software tým</p>\r\n\r\n</body>\r\n</html>\r\n' WHERE Id=2;

INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'AccountCreated', '<p>Your account has been successfully created, you will be redirected in a few seconds.</p>');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'AccountCreated', '<p>Uživatelský účet byl úspěšně vytvořen, během několika sekund budete přesměrováni.</p>');
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'PasswordReset', '<p>Account password has been successfully reset.</p>');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'PasswordReset', '<p>Heslo k účtu bylo úspěšně změněno.</p>\r\n\r\n<p>Po chvíli budete přesměrováni na úvodní stránku.</p>\r\n');
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'InvalidConfirmation', '<p>The link you clicked on is invalid, it has probably expire.</p>');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'InvalidConfirmation', '<p>Odkaz, na který jste klepnuli, je neplatný, pravděpodobně již vypršel nebo jste jej už použili.</p>');
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'TitleConfirmation', 'Confirmation');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'TitleConfirmation', 'Potvrzení');
DELETE FROM ScriptText WHERE ScriptId=13;

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('AccountPasswordReset', 'scripts/password-reset.php', '0');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('account/password-reset', '24', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ucet/obnova-hesla', '24', '1', '1');

INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'AccountPasswordReset', 'Account Password Reset');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'AccountPasswordReset', 'Resetování hesla účtu');
DELETE FROM ScriptText WHERE ScriptId=5;

UPDATE MailTemplate SET Html='<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <p>Vážený uživateli,</p>\r\n\r\n  <p>obdrželi jsme žádost o resetování hesla pro uživatelský účet <a href="mailto:%EMAIL%">%EMAIL%</a>\r\n    na portálu <a href="https://%SITE%">%SITE%</a>. Pokud jste tuto žádost zaslal(a)\r\n    Vy klepněte pro potvrzení změny hesla na tento odkaz:</p>\r\n\r\n  <p><a href="https://%SITE%/cs/potvrzeni/%CONFIRMATIONGUID%">https://%SITE%/cs/potvrzeni/%CONFIRMATIONGUID%</a></p>\r\n\r\n  <p>V případě, že jste o vytvoření uživatelského účtu nezažádali, se omlouváme za nevyžádanou poštu. Tento\r\n    e-mail prostě ignorujte a smažte jej, žádná další akce z Vaší strany není potřeba - heslo k Vašemu účtu zůstane nezměněno.</p>\r\n    \r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>S pozdravem a přáním hezkého dne<br />\r\n  ActivityMon Software tým</p>\r\n\r\n</body>\r\n</html>\r\n' WHERE Id=8;

DELETE FROM ScriptText WHERE ScriptId=2;

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('AccountSettings', 'scripts/settings.php', '0');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('account/settings', '25', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ucet/nastaveni', '25', '1', '1');

INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'SettingsTitle', 'Settings');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'SettingsTitle', 'Nastavení');
DELETE FROM ScriptText WHERE Id=29;
DELETE FROM ScriptText WHERE Id=30;

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('Account', 'scripts/user.php', '0');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('account', '26', '1', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ucet', '26', '1', '1');

UPDATE SitePage SET Script='user.php' WHERE Id=26;
UPDATE SitePage SET Script='password-reset.php' WHERE Id=24;
UPDATE SitePage SET Script='registration.php' WHERE Id=22;
UPDATE SitePage SET Script='settings.php' WHERE Id=25;
UPDATE SitePage SET Script='confirmation.php' WHERE Id=23;
UPDATE SitePage SET Script='download.php' WHERE Id=17;
UPDATE SitePage SET Script='download-commercial.php' WHERE Id=20;
UPDATE SitePage SET Script='download-network.php' WHERE Id=21;
UPDATE SitePage SET Script='download-parental.php' WHERE Id=19;
UPDATE SitePage SET Script='home.php' WHERE Id=16;
UPDATE SitePage SET Script='older-events.php' WHERE Id=12;
UPDATE SitePage SET Name='PageHome' WHERE Id=16;
UPDATE SitePage SET Script='support.php' WHERE Id=18;

INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'LoginTitle', 'Login');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'LoginTitle', 'Přihlášení');
-- INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'CreateAccount', 'Do not have an account? <a href="/registration.php">Create it</a>, it is free.<br />\r\nForgot your password? <a href="/password-reset.php">Try to reset it</a>.<br />\r\n');
-- INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'CreateAccount', 'Nemáte dosud účet? <a href="/registration.php">Vytvořte si jej</a>, je to zdarma.<br />\r\nZapomněli jste své heslo? Zažádejte o <a href="/password-reset.php">resetování hesla</a>.<br />\r\n');
DELETE FROM ScriptText WHERE ScriptId=3;

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('AccountLogout', 'account/logout.php', '0');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('account/logout', '27', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ucet/odhlasit', '27', '1', '1');

DELETE FROM ScriptText WHERE Id=72;
DELETE FROM ScriptText WHERE Id=71;
DELETE FROM ScriptText WHERE Id=53;
DELETE FROM ScriptText WHERE Id=54;
DELETE FROM ScriptText WHERE Id=73;
DELETE FROM ScriptText WHERE Id=74;

INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'DifferentOldPswd', 'Current password is not valid');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'DifferentOldPswd', 'Zadané stávající heslo není platné');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'DifferentPswd', 'Nové heslo musí být vloženo dvakrát stejně');
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'DifferentPswd', 'Provided new passwords have to be the same');
DELETE FROM ScriptText WHERE Id=211;
DELETE FROM ScriptText WHERE Id=212;
DELETE FROM ScriptText WHERE Id=210;
DELETE FROM ScriptText WHERE Id=209;

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('DownloadInvoice', 'download/invoice.php', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('download/invoice', '28', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ke-stazeni/faktura', '28', '1', '1');

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('DownloadActKey', 'download/actkey.php', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('download/activation-key', '29', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('ke-stazeni/aktivacni-klic', '29', '1', '1');

DELETE FROM ScriptText WHERE Id=21;
DELETE FROM ScriptText WHERE Id=22;

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('Shop', 'shop.php', '0');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('shop', '30', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('obchod', '30', '1', '1');

ALTER TABLE ActivationKey
	ALTER `Guid` DROP DEFAULT;
ALTER TABLE ActivationKey
	CHANGE COLUMN `Guid` `Guid` BINARY(16) NOT NULL FIRST;

UPDATE SitePage SET Name='DownloadCategory1' WHERE Id=19;
UPDATE SitePage SET Name='DownloadCategory2' WHERE Id=20;
UPDATE SitePage SET Name='DownloadCategory3' WHERE Id=21;

INSERT INTO AccountCustomer (Guid, AccountId, Email, Phone, FirstName, LastName, Company, Street, City, Zip, State, Country, RegistrationId, VatId) VALUES
(0xeb725d85c3fb4ff7b87ff82bdf4e9a2b, 1, 'tatiana.kralovic@coolpeople.cz', '731 889 295', '', '', 'CoolPeople a.s.', 'Na Strži 2102/61a', 'Praha 4 – Krč', '140 00', NULL, 'Česká Republika', '29034400', 'CZ29034400');

RENAME TABLE ActivationKeyShop TO ShopActivationKey;

UPDATE SitePage SET Script='shop/main.php' WHERE Id=30;

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('ShopCart', 'shop/1-cart.php', '0');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('shop/1-of-3-cart', '31', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('obchod/1-ze-3-nakupni-kosik', '31', '1', '1');

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('ShopContact', 'shop/2-contact.php', '0');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('shop/2-of-3-invoicing-information', '32', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('obchod/2-ze-3-fakturacni-udaje', '32', '1', '1');

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('ShopOrder', 'shop/3-order.php', '0');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('shop/3-of-3-order', '33', '0', '1');
INSERT INTO SitePath (Path, PageId, LanguageId, Published) VALUES ('obchod/3-ze-3-objednavka', '33', '1', '1');

INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'Subscription12', '12 months subscription');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'Subscription12', 'roční předplatné');
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'Subscription6', '6 months subscription');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'Subscription6', 'půlroční předplatné');
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'Subscription3', '3 months subscription');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'Subscription3', 'čtvrtletní předplatné');
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'Subscription1', '1 month subscription');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'Subscription1', 'měsíční předplatné');
DELETE FROM ScriptText WHERE Id=101;
DELETE FROM ScriptText WHERE Id=102;
DELETE FROM ScriptText WHERE Id=103;
DELETE FROM ScriptText WHERE Id=104;
DELETE FROM ScriptText WHERE Id=105;
DELETE FROM ScriptText WHERE Id=106;
DELETE FROM ScriptText WHERE Id=107;
DELETE FROM ScriptText WHERE Id=108;

INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'Validity', 'License validity: %VALIDITY%');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'Validity', 'Platnost licence: %VALIDITY%');
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'Updates', 'Updates: %UPDATES%');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'Updates', 'Aktualizace: %UPDATES%');
DELETE FROM ScriptText WHERE Id=49;
DELETE FROM ScriptText WHERE Id=50;
DELETE FROM ScriptText WHERE Id=51;
DELETE FROM ScriptText WHERE Id=52;
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'Months', '%MONTHS% months');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'Months', '%MONTHS% měsíců');
DELETE FROM ScriptText WHERE Id=165;
DELETE FROM ScriptText WHERE Id=166;
INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'ActivationKey', 'activation key');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'ActivationKey', 'aktivační klíč');
DELETE FROM ScriptText WHERE Id=109;
DELETE FROM ScriptText WHERE Id=110;
DELETE FROM ScriptText WHERE Id=161;
DELETE FROM ScriptText WHERE Id=162;
DELETE FROM ScriptText WHERE Id=65;
DELETE FROM ScriptText WHERE Id=66;
DELETE FROM ScriptText WHERE Id=179;
DELETE FROM ScriptText WHERE Id=180;
DELETE FROM ScriptText WHERE Id=267;
DELETE FROM ScriptText WHERE Id=268;
DELETE FROM ScriptText WHERE Id=3;
DELETE FROM ScriptText WHERE Id=4;
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'ShareIt', '<p>Po přidání zboží do košíku a zadání fakturačních údajů obdržíte na svůj e-mail proforma fakturu s platebními údaji. Po uhrazení proforma faktury a připsání částky na náš bankovní účet bude vygenerována výsledná faktura (daňový doklad) a zakoupené předplatné, popř. aktivační klíč.</p>\r\n<p>Chcete-li pro platbu použít platební kartu, PayPal, atd. použijte prosím online obchod provozovaný společností Digital River: <a href="http://www.shareit.com/product.html?cart=1&productid=300337380">zakoupit ActivityMon online</a>.</p>\r\n<p><center><a href="http://www.shareit.com/product.html?cart=1&productid=300337380"><img src="https://static.activitymon.com/img/creditcards.png" /></center></p></a>');
DELETE FROM ScriptText WHERE Id=181;
DELETE FROM ScriptText WHERE Id=182;
DELETE FROM Html WHERE Id=127;
DELETE FROM Html WHERE Id=128;

ALTER TABLE SitePage
	ADD UNIQUE INDEX `Name` (`Name`);

INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'ConfirmationSent', '<p>Confirmation email sent to your e-mail address.</p>');
INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'ConfirmationSent', '<p>Na Vámi zadanou e-mailovou adresu byl odeslán e-mail s odkazem. Pro potvrzení zadané e-mailové adresy, a dokončení objednávky, klepněte na odkaz uvedený v zaslaném mailu.</p>\r\n\r\n<p>Jenom upozorňujeme, že doručení odeslaného e-mailu může trvat několik minut.</p>\r\n');
DELETE FROM ScriptText WHERE Id=193;
DELETE FROM ScriptText WHERE Id=194;

-- INSERT INTO Html (LanguageId, Name, Content) VALUES (0, 'EnterContacts', '<p>Enter your contact information for the invoice to be generated. This contact information will be also associated with your account.</p>');
-- INSERT INTO Html (LanguageId, Name, Content) VALUES (1, 'EnterContacts', '<p>Zadejte kontaktní informace, které chcete aby byly použity pro vytvoření faktury. Zadané údaje budou také uloženy u Vašeho účtu pro další použití, např. pro další nákupy.</p>');
DELETE FROM ScriptText WHERE Id=201;
DELETE FROM ScriptText WHERE Id=202;
DELETE FROM ScriptText WHERE Id=111;
DELETE FROM ScriptText WHERE Id=112;
DELETE FROM ScriptText WHERE Id=185;
DELETE FROM ScriptText WHERE Id=186;
DELETE FROM ScriptText WHERE Id=197;
DELETE FROM ScriptText WHERE Id=198;
DELETE FROM ScriptText WHERE Id=205;
DELETE FROM ScriptText WHERE Id=206;
DELETE FROM ScriptText WHERE Id=190;
DELETE FROM ScriptText WHERE Id=189;
DELETE FROM ScriptText WHERE Id=195;
DELETE FROM ScriptText WHERE Id=196;

CREATE TABLE Sequence (
	Uuid BINARY(16) NOT NULL,
	Counter INT UNSIGNED NOT NULL DEFAULT 0,
	PRIMARY KEY (Uuid)
)
COLLATE='utf8_general_ci';
INSERT INTO Sequence (Uuid, Counter) VALUES (0x3b04f845b6c1415588cf25055c0c340c, 10023);
INSERT INTO Sequence (Uuid, Counter) VALUES (0x09752a88a23a41e29781848cd0746997, 2000000);

ALTER TABLE Invoice
	CHANGE COLUMN Id Id VARCHAR(30) NOT NULL DEFAULT '' AFTER PurchaseGuid;
ALTER TABLE Invoice
	ADD COLUMN VariableSymbol VARCHAR(30) NULL DEFAULT NULL AFTER LanguageId;
UPDATE Invoice SET VariableSymbol=Id;
DELETE FROM ScriptText WHERE NOT ScriptId IS NULL;
ALTER TABLE ScriptText
	DROP COLUMN ScriptId;

INSERT INTO SitePage (Name, Script, Parameters) VALUES ('ShopCartRemove', 'shop/1-cart-remove.php', 1);
INSERT INTO SitePath (Path, PageId, LanguageId) VALUES ('shop/1-of-3-cart/remove', 34, 0);
INSERT INTO SitePath (Path, PageId, LanguageId) VALUES ('obchod/1-ze-3-nakupni-kosik/odstranit', 34, 1);

DELETE FROM Site WHERE Hash=0x2D14AB97CC3DC294C51C0D6814F4EA45F4B4E312;
DELETE FROM Site WHERE Hash=0x86F7E437FAA5A7FCE15D1DDCB9EAEAEA377667B8;

ALTER TABLE SiteFrontend
	ADD COLUMN CategoryId INT NULL AFTER Label;
ALTER TABLE SiteFrontend
	ADD COLUMN DefaultLanguageId TINYINT NULL AFTER CategoryId;
ALTER TABLE SiteFrontend
	ADD COLUMN PageTemplate VARCHAR(30) NULL DEFAULT NULL COLLATE 'ascii_general_ci' AFTER DefaultLanguageId;
INSERT INTO Site (Hash, Dns, CategoryId) VALUES (0x4575a3009c3d44a5811097120d358623b57cd57d, 'emulatorica.com', NULL);
INSERT INTO SiteFrontend (SiteHash, Label, CategoryId, DefaultLanguageId, PageTemplate)	VALUES (0x4575a3009c3d44a5811097120d358623b57cd57d, 'Emulatorica.com', 2, 0, 'emulatorica.html.twig');
UPDATE SiteFrontend SET CategoryId=1, DefaultLanguageId=1, PageTemplate='activitymon.html.twig' WHERE SiteHash=0xBE058D58089E0529ACAE1549F12A48343AAEA971;
UPDATE SiteFrontend SET CategoryId=1, DefaultLanguageId=1, PageTemplate='activitymon.html.twig' WHERE SiteHash=0xAB64F1E6E57FA1C39DB22503D35E0024FAB34AAF;
UPDATE SiteFrontend SET CategoryId=1, DefaultLanguageId=1, PageTemplate='activitymon.html.twig' WHERE SiteHash=0x149DE592FD57B66CB29B1C769F4A34EF2BDF2192;

CREATE TABLE ContentCategory (
	Id INT NOT NULL AUTO_INCREMENT,
	Name VARCHAR(20) NOT NULL,
	PRIMARY KEY (`Id`)
)
COLLATE='utf8_general_ci';
INSERT INTO ContentCategory (Name) VALUES ('ActivityMon');
INSERT INTO ContentCategory (Name) VALUES ('Emulatorica');

RENAME TABLE SitePage TO Content;
RENAME TABLE SitePageHtml TO ContentTemplate;
ALTER TABLE ContentTemplate
	CHANGE COLUMN `PageId` `ContentId` INT(11) NOT NULL AFTER `Id`,
	CHANGE COLUMN `Html` `Content` TEXT(65535) NOT NULL COLLATE 'utf8_unicode_ci' AFTER `Title`;

CREATE TABLE SiteContentPath (
  Path varchar(50) CHARACTER SET ascii NOT NULL,
  ContentId int(11) NOT NULL,
  LanguageId tinyint(4) DEFAULT NULL,
  Published tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;
ALTER TABLE SiteContentPath
	ADD COLUMN `Id` INT NOT NULL AUTO_INCREMENT FIRST,
	ADD PRIMARY KEY (`Id`);
ALTER TABLE SiteContentPath
	ADD COLUMN `CategoryId` INT NOT NULL AFTER `Id`;
INSERT INTO SiteContentPath(CategoryId, Path, ContentId, LanguageId, Published)
	SELECT 1, Path, PageId, LanguageId, Published FROM SitePath;
DROP TABLE SitePath;
ALTER TABLE ContentTemplate
	CHANGE COLUMN LanguageId LanguageId TINYINT(4) NULL AFTER ContentId;

INSERT INTO Content (Name) VALUES ('emulHome');
INSERT INTO ContentTemplate (ContentId, Title, Content) VALUES (35, 'Home', '<p>Under construction</p>');
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES
(2, 'home', 35, 0),
(2, 'older-events', 12, 0);

ALTER TABLE Announcement
	ADD COLUMN CategoryId INT NULL AFTER Id;
UPDATE Announcement SET CategoryId=1;
ALTER TABLE Announcement
	CHANGE COLUMN CategoryId CategoryId INT(11) NOT NULL AFTER Id;
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 1, '2020-04-01', 0, 'Emulatorica.com site created');
INSERT INTO Announcement (CategoryId, Visible, Created, LanguageId, Text) VALUES (2, 1, '2020-04-01', 1, 'Stránky Emulatorica.com vytvořeny');

INSERT INTO Html (LanguageId, Name, Content) VALUES
(0, 'MustAgree', '<p>You have to agree with Terms and Conditions of our online shop to make order.</p>'),
(1, 'MustAgree', '<p>Pro zadání objednávky musíte souhlasit s obchodními podmínkami našeho obchodu.</p>'),
(0, 'EmptyField', 'All fields marked with * must be properly filled'),
(1, 'EmptyField', 'Veškeré položky označené hvězdičkou musí být vyplněny platnou hodnotou.'),
(0, 'InvalidVatId', '<p>Specified VAT payer ID is invalid.</p>'),
(1, 'InvalidVatId', '<p>Zadané DIČ je neplatné a nemůže být použito pro vytvoření objednávky a proforma faktury.</p>'),
(0, 'ErrorEmptyCart', '<p>Unable to create order and proforma invoice, the shopping cart is empty.</p>'),
(1, 'ErrorEmptyCart', '<p>Nelze vytvořit objednávku a proforma fakturu, košík je prázdný.</p>');

INSERT INTO Content (Name) VALUES ('ShopBilling');
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'obchod/fakturacni-udaje', 36, 1);
INSERT INTO ContentTemplate (ContentId, LanguageId, Title, Content) VALUES (36, 1, 'Fakturační údaje', '<p>Roman Švihálek, <a href="https://go.ActivityMon.com/?to=company&lang=cz" target="_blank">ActivityMon Software</a><br />\r\nTáborská 831/8<br />\r\n140 00 Praha 4 - Nusle<br />\r\nČeská republika</p>\r\n\r\n<p><b>Jsme plátci DPH</b></p>\r\n\r\n<p><b>IČ:</b> 686 63 455<br />\r\n<b>DIČ:</b> CZ7610184538</p>\r\n\r\n<p>Evidován u živnostenského odboru Městské části Praha 15, č. j. 03/03365/ŽO/Ká</p>\r\n\r\n<p><b>Bankovní spojení v rámci České republiky:</b><br />\r\nČíslo účtu: 2300390425/2010 (Fio banka, a.s.)</p>\r\n\r\n<!-- <p><b>Bankovní spojení na Slovensku:</b>\r\nČíslo účtu: 2300390425/8330 (Fio banka, a.s.)</p> -->\r\n\r\n<p><b>Mezinárodní bankovní spojení:</b><br />\r\nIBAN: CZ20 2010 0000 0023 0039 0425<br />\r\nBIC: FIOBCZPPXXX</p>');
INSERT INTO SiteContentPath (CategoryId, Path, ContentId, LanguageId) VALUES (1, 'shop/billing-information', 36, 0);
INSERT INTO ContentTemplate (ContentId, LanguageId, Title, Content) VALUES (36, 0, 'Billing Information', '<p>Roman Svihalek, <a href="https://go.ActivityMon.com/?to=company&lang=en" target="_blank">ActivityMon Software</a><br />\r\nTaborska 831/8<br />\r\n140 00 Praha 4 - Nusle<br />\r\nCzech Republic<br /></p>\r\n\r\n<p><b>We are VAT payers</b></p>\r\n\r\n<p><b>Registration Id:</b> 686 63 455<br />\r\n<b>VAT Registration Number:</b> CZ7610184538</p>\r\n\r\n<p><b>Bank contact from the Czech republic:</b>\r\nBank Account: 2300390425/2010 (held at Fio banka, a.s.)</p>\r\n\r\n<!-- <p><b>Bank contact from the Slovak republic:</b>\r\nBank Account: 2300390425/8330 (held at Fio banka, a.s.)</p> -->\r\n\r\n<p><b>International bank contact:</b><br />\r\nIBAN: CZ20 2010 0000 0023 0039 0425<br />\r\nBIC: FIOBCZPPXXX</p>');

UPDATE SiteContentPath SET Path='download/network-monitoring' WHERE Id=40;
UPDATE MailTemplate SET Html='<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <p>Vážený uživateli,</p>\r\n\r\n  <p>obdrželi jsme žádost o vytvoření uživatelského účtu na našem online obchodě\r\n  <a href="https://Account.ActivityMon.com/shop.php?session=%2">Account.ActivityMon.com</a> pro tuto mailovou adresu.\r\n  Pokud jste tuto žádost zaslal(a) Vy klepněte pro potvrzení na tento odkaz:</p>\r\n\r\n  <p><a href="https://%SITE%/cs/potvrzeni/%CONFIRMATIONGUID%">https://%SITE%/cs/potvrzeni/%CONFIRMATIONGUID%</a></p>\r\n\r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>V případě, že jste o vytvoření uživatelského účtu nezažádali, se omlouváme za nevyžádanou poštu. Tento\r\n  e-mail prostě ignorujte a smažte jej, žádná další akce z Vaší strany není potřeba - účet nebude vytvořen.</p>\r\n\r\n  <p>S pozdravem a přáním hezkého dne<br />\r\n  ActivityMon Software tým</p>\r\n\r\n</body>\r\n</html>\r\n' WHERE Id=4;
UPDATE MailTemplate SET Html='<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <h1>Account.ActivityMon.com User Account Confirmation</h1>\r\n\r\n  <p>Dear user,</p>\r\n\r\n  <p>we have received request to create an user account for this e-mail address on the portal\r\n  <a href="https://Account.ActivityMon.com">Account.ActivityMon.com</a>.\r\n  If the request has been made by you confirm it by click on the following link, please:</p>\r\n\r\n  <p><a href="https://%SITE%/en/confirmation/%CONFIRMATIONGUID%">https://%SITE%/en/confirmation/%CONFIRMATIONGUID%</a></p>\r\n\r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>In case you have not requested the user account we apologize for this e-mail. Please, ignore and delete it, no further\r\n  actions are needed - no user account will be created.</p>\r\n\r\n  <p>Best Regards<br />\r\n  ActivityMon Software team</p>\r\n\r\n</body>\r\n</html>\r\n' WHERE Id=1;
UPDATE MailTemplate SET Html='<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <h1>Account.ActivityMon.com User Account Confirmation</h1>\r\n\r\n  <p>Dear user,</p>\r\n\r\n  <p>we have received request to create an user account for this e-mail address on our online\r\n  shop <a href="https://Account.ActivityMon.com/shop.php?session=%2">Account.ActivityMon.com</a>.\r\n  If the request has been made by you confirm it by click on the following link, please:</p>\r\n\r\n  <p><a href="https://%SITE%/en/confirmation/%CONFIRMATIONGUID%">https://%SITE%/en/confirmation/%CONFIRMATIONGUID%</a></p>\r\n\r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>In case you have not requested the user account we apologize for this e-mail. Please, ignore and delete it, no further\r\n  actions are needed - no user account will be created.</p>\r\n\r\n  <p>Best Regards<br />\r\n  ActivityMon Software team</p>\r\n\r\n</body>\r\n</html>\r\n' WHERE Id=3;
UPDATE MailTemplate SET Html='<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <p>Vážený uživateli,</p>\r\n\r\n  <p>obdrželi jsme žádost o resetování hesla pro uživatelský účet <a href="mailto:%EMAIL%">%EMAIL%</a>\r\n    na portálu <a href="https://Account.ActivityMon.com">Account.ActivityMon.com</a>. Pokud jste tuto žádost zaslal(a)\r\n    Vy klepněte pro potvrzení změny hesla na tento odkaz:</p>\r\n\r\n  <p><a href="https://%SITE%/cs/potvrzeni/%CONFIRMATIONGUID%">https://%SITE%/cs/potvrzeni/%CONFIRMATIONGUID%</a></p>\r\n\r\n  <p>V případě, že jste o vytvoření uživatelského účtu nezažádali, se omlouváme za nevyžádanou poštu. Tento\r\n    e-mail prostě ignorujte a smažte jej, žádná další akce z Vaší strany není potřeba - heslo k Vašemu účtu zůstane nezměněno.</p>\r\n    \r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>S pozdravem a přáním hezkého dne<br />\r\n  ActivityMon Software tým</p>\r\n\r\n</body>\r\n</html>\r\n' WHERE Id=7;
UPDATE MailTemplate SET Html='<!doctype html>\r\n<html>\r\n<head>\r\n  <meta charset="UTF-8" />\r\n  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">\r\n</head>\r\n\r\n<body>\r\n\r\n  <p>Vážený uživateli,</p>\r\n\r\n  <p>obdrželi jsme žádost o resetování hesla pro uživatelský účet <a href="mailto:%EMAIL%">%EMAIL%</a>\r\n    na portálu <a href="https://Account.ActivityMon.com">Account.ActivityMon.com</a>. Pokud jste tuto žádost zaslal(a)\r\n    Vy klepněte pro potvrzení změny hesla na tento odkaz:</p>\r\n\r\n  <p><a href="https://%SITE%/en/confirmation/%CONFIRMATIONGUID%">https://%SITE%/en/confirmation/%CONFIRMATIONGUID%</a></p>\r\n\r\n  <p>V případě, že jste o vytvoření uživatelského účtu nezažádali, se omlouváme za nevyžádanou poštu. Tento\r\n    e-mail prostě ignorujte a smažte jej, žádná další akce z Vaší strany není potřeba - heslo k Vašemu účtu zůstane nezměněno.</p>\r\n    \r\n  <table><tr>\r\n    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>\r\n    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>\r\n  </tr></table>\r\n\r\n  <p>S pozdravem a přáním hezkého dne<br />\r\n  ActivityMon Software tým</p>\r\n\r\n</body>\r\n</html>\r\n' WHERE Id=7;

CREATE TABLE ShopList (
	Uuid BINARY(16) NOT NULL,
	PRIMARY KEY (Uuid)
)
COLLATE='utf8_general_ci';
ALTER TABLE ShopList
	ADD COLUMN Items TINYINT UNSIGNED NOT NULL DEFAULT 0 AFTER Uuid,
	ADD COLUMN Total DECIMAL(10,3) UNSIGNED NOT NULL DEFAULT 0 AFTER Items;
ALTER TABLE AccountUserSession
	ADD COLUMN CartUuid BINARY(16) NULL DEFAULT NULL AFTER LanguageId,
	DROP COLUMN CartItems,
	DROP COLUMN CartTotal;
ALTER TABLE CartItem
	CHANGE COLUMN `Guid` `Uuid` BINARY(16) NOT NULL FIRST,
	CHANGE COLUMN `UserSessionGuid` `ShopListUuid` BINARY(16) NOT NULL AFTER `Uuid`,
	DROP PRIMARY KEY,
	ADD PRIMARY KEY (`Uuid`) USING BTREE;
RENAME TABLE CartItem TO ShopListItem;

ALTER TABLE ShopList
	ADD COLUMN TotalVat DECIMAL(10,3) UNSIGNED NOT NULL DEFAULT 0.0 AFTER Total;

ALTER TABLE ConfirmationAccount
	ADD COLUMN CartUuid BINARY(16) NULL AFTER PasswordMd5;
