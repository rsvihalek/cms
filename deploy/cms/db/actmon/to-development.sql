/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

INSERT INTO Announcement(CategoryId, Visible, Created, LanguageId, Text)
VALUES(8, 1, '2021-06-20', 1, 'Stránky Rodicovska-kontrola.cz byly zprovozněny');
INSERT INTO Announcement(CategoryId, Visible, Created, LanguageId, Text)
VALUES(8, 1, '2021-06-20', 2, 'Site Rodicovska-kontrola.cz has been created');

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

INSERT INTO Subscription (Guid, ProductId, AccountId, Licenses, ValidUntil)
	VALUES (0x8b1f07569f334c9f96c30a6329afdaa4, 8, 1, 3, '2021-06-01');

UPDATE Resource SET Id=8 WHERE Id=4;
UPDATE ResourceFile SET ResourceId=8 WHERE ResourceId=4;

UPDATE Resource SET Id=4 WHERE Id=1;
UPDATE ResourceFile SET ResourceId=4 WHERE ResourceId=1;

INSERT INTO Resource (Id,Name) VALUES (1,'parental');

UPDATE Resource SET Id=9 WHERE Id=2;
UPDATE ResourceFile SET ResourceId=9 WHERE ResourceId=2;

INSERT INTO Resource (Id,Name) VALUES (2,'commercial');

UPDATE Resource SET Id=10 WHERE Id=3;
UPDATE ResourceFile SET ResourceId=10 WHERE ResourceId=3;

INSERT INTO Resource (Id,Name) VALUES (3,'network');

ALTER TABLE `Resource` MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

DELETE FROM SiteFrontendCategory WHERE Id=22;
UPDATE Content SET Name='RobotsTxtAllAllow' WHERE Id=162;
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (8, 'robots.txt', 162, 0, 1, 1, 1);
INSERT INTO Content (Name, `Type`, Parameters) VALUES ('parBlockMain', 2, 0);
INSERT INTO ContentTemplate (ContentId,LanguageId,Created,Changed,Content)
	VALUES (174,0,'2021-04-14 22:21:00.000','2021-04-14 22:21:00.000','{% if session.lang == ''en'' %}
<h2>Parental Control</h2>
<div class=''content''>
  <li><a href=''{{ path(''DownloadResource'') }}''>Download</a></li>
{% else %}
<h2>Rodičovská kontrola</h2>
<div class=''content''>
  <li><a href=''{{ path(''DownloadResource'') }}''>Ke stažení</a></li>
{% endif %}
</div>');
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (8, 'home', 174, 2, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (8, 'uvod', 174, 1, 1, 1, 0);
UPDATE ContentCategoryPath SET CategoryId=5 WHERE Id IN (59, 60, 65, 66, 57, 58);

INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'starsi-udalosti',12,1,1,1,0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'older-events',12,2,1,1,0);

--  Auto-generated SQL script #202104252348
UPDATE ContentTemplate SET Content='<center><a href=''{{ path(''parHome'') }}''><img alt="ActivityMon Parental Control" src="https://static.activitymon.com/img/boxes/parental/300.png" width="200" border="0" />

<h3>Rodičovská kontrola</h3></a></center>

<table><tr>
<th width="50"><center><a href=''{{ path(''DownloadResource'') }}''>Vyzkoušejte si zdarma naši rodičovskou kontrolu</a></center></th>
<th width="50"><center><a href=''{{ path(''Shop'') }}''>Zakupte si předplatné nebo aktivační klíč</a></center></th></tr>

<tr><td width="50">Nabízíme našim uživatelům možnost si naši rodičovskou kontrolu po dobu sedmi dnů vyzkoušet, a to zcela zdarma, bez jakýchkoli poplatků a registrace!</td>
<td width="50">Rodičovskou kontrolu si můžete snadno pořídit v našem obchodě, a to již od necelých 110,- Kč včetně DPH měsíčně!</td></tr></table>

<p>Produkty ActivityMon používají tisíce zákazníků z více než 14ti zemí po celém světě - zjistěte proč a vyzkoušejte je i vy!</p>

<h2>Porovnání produktů</h2>
<table>

<tr>
<th width="300"></th>

<th width="100"><center><img alt="ActivityMon Parental Control" src="https://static.activitymon.com/img/boxes/parental/150.png" border="0" /><br />ActivityMon Parental&nbsp;Control</center></th>

<th width="100"><center><img alt="ActivityMon Workstation" src="https://static.activitymon.com/img/boxes/workstation/150.png" border="0" /><br />ActivityMon Workstation</center></th>

<th width="100"><center><img alt="ActivityMon Server" src="https://static.activitymon.com/img/boxes/server/150.png" border="0" /><br />ActivityMon Server</center></th>

<th width="100"><center><img alt="ActivityMon Terminal Server" src="https://static.activitymon.com/img/boxes/terminal/150.png" border="0" /><br />ActivityMon Terminal&nbsp;Server</center></th>

</tr>

<tr>
<td>Microsoft&reg; Windows&reg; 10/8.1/8/7/Vista/XP
(32ti i 64ti bitové verze)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Microsoft&reg; Windows&reg; Server 2019/2016/2012 (R2)/2008 (R2)/2003
(32ti i 64ti bitové verze)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Komerční a vládní použití</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Historie přihlášení uživatelů</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Neviditelné sledování (volitelné)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Sledování klávesnice (volitelné)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Screenshoty (volitelné)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Historie navštívených webových stránek (volitelné)<br />
<img src="https://static.activitymon.com/img/chrome/16.png" width="16" height="16" />Google&nbsp;Chrome <img src="https://static.activitymon.com/img/firefox/116.png" width="16" height="16" />Mozilla&nbsp;Firefox <img src="https://static.activitymon.com/img/edge/74.png" width="16" height="16" />Microsoft&nbsp;Edge<br />
<img src="https://static.activitymon.com/img/opera/128.png" width="16" height="16" />Opera <img src="https://static.activitymon.com/img/ie/289.png" width="16" height="16" />Internet&nbsp;Explorer</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Historie používaných aplikací</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Detekce připojených/odpojených zařízení (volitelná)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Šifrovaná data aplikace (256ti bitový AES)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Uživatelský souhlas s&nbsp;monitorováním (volitelný)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Uživatelský popis činnosti (volitelný)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Detekce nečinnosti uživatele</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>Distribuce aktivit (LAN, FTP, SMTP e-mail)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="nedostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

</table>'
	WHERE Id=83;

UPDATE ContentTemplate SET Content='<table><tr>
<th width="50"><center><a href=''{{ path(''DownloadResource'') }}''>Try our parental control for free</a></center></th>
<th width="50"><center><a href=''{{ path(''Shop'') }}''>Buy subscription or the activation key</a></center></th></tr>

<tr><td width="50">The users can try our parental control for seven days without any registration nor fee!</td>
<td width="50">Our parental control can be purchased in our online shop, starting at 110,- CZK including VAT!</td></tr></table>

<p>ActivityMon products are used by thousands of satisfied users - try them and become satisfied user too!</p>

<h2>Products Comparison</h2>
<table>

<tr>
<th width="300"></th>

<th width="100"><center><a href=''{{ url(''www.activitymon.com'', ''actParentalControl'') }}''><img alt="ActivityMon Parental Control" src="https://static.activitymon.com/img/boxes/parental/150.png" border="0" /><br />ActivityMon Parental&nbsp;Control</a></center></th>

<th width="100"><center><img alt="ActivityMon Workstation" src="https://static.activitymon.com/img/boxes/workstation/150.png" border="0" /><br />ActivityMon Workstation</center></th>

<th width="100"><center><img alt="ActivityMon Server" src="https://static.activitymon.com/img/boxes/server/150.png" border="0" /><br />ActivityMon Server</center></th>

<th width="100"><center><img alt="ActivityMon Terminal Server" src="https://static.activitymon.com/img/boxes/terminal/150.png" border="0" /><br />ActivityMon Terminal&nbsp;Server</center></th>
<!-- <th width="100"><center><a href="https://www.activitymon.com/cs/produkty/enterprise"><img alt="ActivityMon Enterprise" src="https://static.activitymon.com/img/boxes/network/150.png" border="0" /><br />ActivityMon Enterprise</a></center></th> -->

</tr>

<tr>
<td>Microsoft&reg; Windows&reg; 10/8.1/8/7/Vista/XP
(both 32/64 bit versions)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Microsoft&reg; Windows&reg; Server 2019/2016/2012 (R2)/2008 (R2)/2003
(both 32/64 bit versions)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="not available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="not available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Commercial and government usage</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="not available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Users logon history</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Invisible monitoring (optional)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Keystrokes monitoring (optional)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Screenshots (optional)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Visited web pages history (optional)<br />
<img src="https://static.activitymon.com/img/chrome/16.png" width="16" height="16" />Google&nbsp;Chrome <img src="https://static.activitymon.com/img/firefox/116.png" width="16" height="16" />Mozilla&nbsp;Firefox <img src="https://static.activitymon.com/img/edge/74.png" width="16" height="16" />Microsoft&nbsp;Edge<br />
<img src="https://static.activitymon.com/img/opera/128.png" width="16" height="16" />Opera <img src="https://static.activitymon.com/img/ie/289.png" width="16" height="16" />Internet&nbsp;Explorer</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Applications usage history</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Connected/removed devices detection (optional)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Encrypted application data (AES 256 bit)</td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="dostupné" /></center></td>
</tr>

<tr>
<td>User monitoring confirmation (optional)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="not available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>User activity comments (optional)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="not available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Idle time detection</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="not available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

<tr>
<td>Activities distribution (LAN, FTP, SMTP e-mail)</td>
<td><center><img src="https://static.activitymon.com/img/na/32.png" alt="not available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
<td><center><img src="https://static.activitymon.com/img/check/32.png" alt="available" /></center></td>
</tr>

</table>'
	WHERE Id=84;

INSERT INTO Content (Name,Script,`Type`,Parameters) VALUES ('parSupport','support.php',1,0);
INSERT INTO ContentTemplate (ContentId,LanguageId,Created,Changed,Title,Content)
	VALUES (175,2,'2021-04-26 17:41:22.000','2021-04-26 15:39:52.000','Before You Contact Us','<p>Before you contact our technical support see the <a href="#faq">Frequently Asked Question</a>, please.</p>

<p>Check also if you are using the latest available version of your ActivityMon product.</p><!-- For more information on it see <a href="/en/howto/update">How To Update ActivityMon</a> chapter.</p> -->

<p>Technical support is available only to the latest versions of ActivityMon products. We do not ale provide any technical support to the third party software or hardware and/or to any issues caused by them.</p>

<a name="faq"><h1 class="page-title">Frequently Asked Questions</h1></a>

<div><a class="faq-question" onclick="switchElement(''faq-answer-1'')">
<span class="fieldset-legend">Do ActivityMon products support Microsoft&reg;&nbsp;Windows&reg;&nbsp;10?</span></a>
<div id="faq-answer-1" class="faq-answer">Yes, they do. And even more: ActivityMon products are develop on and for Windows&reg;&nbsp;10. ActivityMon products family is tested for both 32 and 64 bit versions of Microsoft&reg;<img src="https://static.activitymon.com/windows16.png" />&nbsp;<i><b>Windows&reg;&nbsp;10/8.1/8/7/Vista/XP</b></i> operating systems. Server products target the Microsoft&reg;
<img src="https://static.activitymon.com/windows16.png" />&nbsp;<i><b>Windows&reg;&nbsp;Server&nbsp;2019/2016/2012 (R2)/2008 (R2)/2003</b></i>
operating systems.

<table><tr><td>
<center><img alt="Microsoft Windows" src="https://static.activitymon.com/img/win/400.png" width="60" height="60" align="left" />Windows&reg; 10<br />
Windows&reg; 8.1/8<br />
Windows&reg; 7/Vista/XP</center>
</td><td>
<center><img alt="Microsoft Windows" src="https://static.activitymon.com/img/win/400.png" width="60" height="60" align="left" />Windows&reg; Server 2019/2016<br />
Windows&reg; Server 2012 (R2)<br />
Windows&reg; Server 2008 (R2)/2003</center></td></tr></table></div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-7'')">
<span class="fieldset-legend">I have bought the ActivityMon license several years ago. The activation key I have cannot be used with the current version. What is the problem?</span></a>
<div id="faq-answer-7" class="faq-answer">The activation keys are not time limited and can be used without any limitation with our products released within the update period. But the update period itself is limited, typically to 12 months, older ActivityMon Home/Family products update period was limited to 5 months.<br />
We are sorry but are not able to provide our users with lifetime updates.</div>
</div>
        
<div><a class="faq-question" onclick="switchElement(''faq-answer-2'')">
<span class="fieldset-legend">How many licenses do I have to buy?</span></a>
<div id="faq-answer-2" class="faq-answer">ActivityMon licensing is based on the number of monitored computers: you have to buy number of licenses equal to the number of monitored computers. <b>You do not have to buy licenses for installations used for activities viewing only.</b> That''s the difference to competitive products. <b>There is no need to purchase licensing for ActivityMon Network, the viewer of gathered data.</b> It is a strong advantage of our products.</div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-3'')">
<span class="fieldset-legend">How can I get ActivityMon trial version?</span></a>
<div id="faq-answer-3" class="faq-answer">Trial version is available for download in the <a href=''{{ path(''DownloadResource'') }}''>Download</a> section. It can be used without any charge for 7 days from&nbsp;the first installation to test ActivityMon functionality and features.</div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-4'')">
<span class="fieldset-legend">Activation key is not accepted by the ActivityMon, error 0x00004E88 is reported. Whatis the problem?</span></a>
<div id="faq-answer-4" class="faq-answer">You are trying to activate ActivityMon version which is within the purchased update period. Install the ActivityMon version released within purchased update period or buy update for your ActivityMon products.</div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-5'')">
<span class="fieldset-legend">I am not able to enter ActivityMon Parental&nbsp;Control activation key, the error message shown says it cannot be used with the application. What is the problem?</span></a>
<div id="faq-answer-5" class="faq-answer">Probably you are trying to enter the activation key into the commercial version of ActivityMon products. Download and install setup package named ActivityMon Parental Control.</div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-6'')">
<span class="fieldset-legend">Can be ActivityMon used with anti-virus installed?</span></a>
<div id="faq-answer-6" class="faq-answer">ActivityMon is a standard <img src="https://static.activitymon.com/windows16.png" />&nbsp;Windows&reg; application and as such there should be no collision with any anti-virus software. ActivityMon is permanently tested with the free versions of <a target="_blank" href="https://www.microsoft.com/cs-cz/windows/comprehensive-security">Windows&nbsp;Defender</a>,
<a target="_blank" href="http://www.avg.com">AVG</a> a <a target="_blank" href="http://www.avast.com">Avast Antivirus</a>.
<!-- Návody jak nastavit jednotlivé antivirové produkty:<br />
<a target="_blank" href="https://www.activitymon.com/cs/jak/nastavit-avast-antivirus">Avast Antivirus</a><br />
<a target="_blank" href="https://www.activitymon.com/cs/jak/nastavit-avg-antivirus">AVG Antivirus</a><br />
<a target="_blank" href="https://www.activitymon.com/cs/jak/nastavit-norton-antivirus">Norton Antivirus</a> --></div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-8'')">
<span class="fieldset-legend">I lost/forget the access password to ActivityMon products. Is it possible to obtain or reset it?</span></a>
<div id="faq-answer-8" class="faq-answer">ActivityMon strictly restricts access to obtained data only with correct password. In case of password is lost the only way is to reinstall application. Unfortunately data is lost in such a case.</div>
</div>

<br />

<p>E-mail: <a href="mailto:support@activitymon.com">support@activitymon.com</a></p>

<!-- <table class="invisible">

        <tr class="invisible"><td class="invisible">Monday</td><td class="invisible">8:00 - 16:00</td></tr>
        <tr class="invisible"><td class="invisible">Tuesday</td><td class="invisible">8:00 - 16:00</td></tr>
        <tr class="invisible"><td class="invisible">Wednesday</td><td class="invisible">8:00 - 16:00</td></tr>
        <tr class="invisible"><td class="invisible">Thursday</td><td class="invisible">8:00 - 16:00</td></tr>
        <tr class="invisible"><td class="invisible">Friday</td><td class="invisible">8:00 - 16:00</td></tr>
        
</table> -->
<p>Phone: +420 725 365 757</p>');
INSERT INTO ContentTemplate (ContentId,LanguageId,Created,Changed,Title,Content)
	VALUES (175,1,'2021-04-26 17:39:03.000','2021-04-26 15:39:12.000','Než nás budete kontaktovat','<p>Před tím než budete kontaktovat technickou podporu podívejte se na <a href="#faq">často kladené otázky</a>, odpověď možná naleznete již tam.</p>

<p>Zkontrolujte si také zda používáte nejnovější dostupnou verzi aplikace, jak to udělat popisuje odstavec Jak aktualizovat ActivityMon. Případný problém může být již v aktuálních verzích vyřešen, navíc novější verze mohou obsahovat i novou funkcionalitu.</p>

<p>Technická podpora je poskytována pouze na nejnovější verze produktů ActivityMon. Technická podpora není poskytována na problémy způsobené produkty třetích stran nebo na staré verze produktů ActivityMon.</p>
<a name="faq"><h1 class="page-title">Často kladené otázky (FAQ)</h1></a>

<div><a class="faq-question" onclick="switchElement(''faq-answer-1'')">
<span class="fieldset-legend">Fungují produkty ActivityMon na Microsoft&reg;&nbsp;Windows&reg;&nbsp;10?</span></a>
<div id="faq-answer-1" class="faq-answer">Ano, fungují. A nejen to: aktuálně jsou produkty ActivityMon přímo na Windows&reg;&nbsp;10 vyvíjeny. Rodina produktů ActivityMon je testována pro 32bitové i 64bitové verze operačních systémů společnosti Microsoft&reg;<img src="https://static.activitymon.com/windows16.png" />&nbsp;<i><b>Windows&reg;&nbsp;10/8.1/8/7/Vista/XP</b></i>. Serverové produkty jsou pak určeny pro serverové operační systémy Microsoft&reg;
<img src="https://static.activitymon.com/windows16.png" />&nbsp;<i><b>Windows&reg;&nbsp;Server&nbsp;2019/2016/2012 (R2)/2008 (R2)/2003</b></i>
téže firmy.

<table><tr><td>
<center><img alt="Microsoft Windows" src="https://static.activitymon.com/img/win/400.png" width="60" height="60" align="left" />Windows&reg; 10<br />
Windows&reg; 8.1/8<br />
Windows&reg; 7/Vista/XP</center>
</td><td>
<center><img alt="Microsoft Windows" src="https://static.activitymon.com/img/win/400.png" width="60" height="60" align="left" />Windows&reg; Server 2019/2016<br />
Windows&reg; Server 2012 (R2)<br />
Windows&reg; Server 2008 (R2)/2003</center></td></tr></table></div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-7'')">
<span class="fieldset-legend">Před lety jsem si zakoupil(a) licenci navždy. Aktivační klíč mi ale nejde použít s aktuální verzí,
v čem je problém?</span></a>
<div id="faq-answer-7" class="faq-answer">Prodávané aktivační klíče jsou časově neomezené a můžete je používat bez omezení
s verzemi, které spadají do zakoupeného období aktualizací, které ale omezené je (viz informace na Vaší aktivační kartě).
Aktualizace jsou u všech stávajících produktů omezeny na 12 měsíců, u starších produktů ActivityMon Home/Family byly omezeny
na 5 měsíců.<br />
Nejsme schopni doživotně dodávat bezplatně aktualizace našich produktů.</div>
</div>
        
<div><a class="faq-question" onclick="switchElement(''faq-answer-2'')">
<span class="fieldset-legend">Kolik licencí je potřeba zakoupit?</span></a>
<div id="faq-answer-2" class="faq-answer">Licenční politika produktů ActivityMon je založena čistě na počtu sledovaných počítačů: počet zakoupených
licencí musí být alespoň stejný s počtem monitorovaných počítačů. <b>Není potřeba kupovat licence pro instalace aplikace
používané pouze pro prohlížení monitorovaných dat.</b> To je výhoda oproti konkurenčním produktům, které většinou vyžadují
zakoupení licencí i pro takovéto instalace.</div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-3'')">
<span class="fieldset-legend">Je možné získat zkušební verze produktů ActivityMon?</span></a>
<div id="faq-answer-3" class="faq-answer">Ano, testovací verze pro všechny produkty ActivityMon je dostupná v sekci
<a href="{{ path(''DownloadResource'') }}">Ke stažení</a>. Verzi je možné bezplatně používat až po&nbsp;dobu 15ti dnů abyste si mohli vyzkoušet
její vlastnosti a funkce.</div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-4'')">
<span class="fieldset-legend">Nelze vložit aktivační klíč, ActivityMon hlásí chybu 0x00004E88. V čem je problém?</span></a>
<div id="faq-answer-4" class="faq-answer">Snažíte se aktivovat verzi aplikace, která již nespadá do Vašeho aktualizačního
období. Řešením je instalace verze, která byla vydána ještě v rámci zakoupených aktualizací, nebo zakoupením aktualizací
produktů ActivityMon.</div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-5'')">
<span class="fieldset-legend">Nelze vložit aktivační klíč pro produkt ActivityMon Parental&nbsp;Control, aplikace píše že jej nelze použít se stávající verzí. V čem je problém?</span></a>
<div id="faq-answer-5" class="faq-answer">S největší pravděpodobností máte nainstalovanou komerční verzi produktů ActivityMon.
Stáhněte a nainstalujte si instalační balík označený jako ActivityMon Parental Control - instalaci lze provézt přes stávající
komerční verzi, jinak řečeno není nutné ji nejprve odinstalovat.</div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-6'')">
<span class="fieldset-legend">Může být ActivityMon používán společně s nainstalovaným antivirovým programem?</span></a>
<div id="faq-answer-6" class="faq-answer">ActivityMon je permanentně testován s dostupnými verzemi antivirů
<a target="_blank" href="https://www.microsoft.com/cs-cz/windows/comprehensive-security">Windows&nbsp;Defender</a>,
<a target="_blank" href="http://www.avg.com">AVG</a> a <a target="_blank" href="http://www.avast.com">Avast Antivirus</a>.
Návody jak nastavit jednotlivé antivirové produkty:<br />
<a target="_blank" href="https://www.activitymon.com/cs/jak/nastavit-avast-antivirus">Avast Antivirus</a><br />
<a target="_blank" href="https://www.activitymon.com/cs/jak/nastavit-avg-antivirus">AVG Antivirus</a><br />
<a target="_blank" href="https://www.activitymon.com/cs/jak/nastavit-norton-antivirus">Norton Antivirus</a></div>
</div>

<div><a class="faq-question" onclick="switchElement(''faq-answer-8'')">
<span class="fieldset-legend">Ztratil(a)/zapomněl(a) jsem své přístupové heslo k aplikaci ActivityMon. Je možné je
nějak získat či obnovit?</span></a>
<div id="faq-answer-8" class="faq-answer">ActivityMon zcela záměrně neumožňuje jakýkoli přístup k datům při ztrátě
hesla. V takovéto situaci zbývá jediná možnost a tou je aplikaci odinstalovat a nainstalovat ji znovu. Bohužel, tím
samozřejmě přijdete o dosud zaznamenaná data.</div>
</div>

<br />

<p>E-mail: <a href="mailto:podpora@activitymon.com">podpora@activitymon.com</a></p>

<table class="invisible">

        <tr class="invisible"><td class="invisible">Pondělí</td><td class="invisible">8:00 - 16:00</td></tr>
        <tr class="invisible"><td class="invisible">Úterý</td><td class="invisible">8:00 - 16:00</td></tr>
        <tr class="invisible"><td class="invisible">Středa</td><td class="invisible">8:00 - 16:00</td></tr>
        <tr class="invisible"><td class="invisible">Čtvrtek</td><td class="invisible">8:00 - 16:00</td></tr>
        <tr class="invisible"><td class="invisible">Pátek</td><td class="invisible">8:00 - 16:00</td></tr>
        
</table>
<p>Tel.: +420 725 365 757</p>');
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'podpora',175,1,1,1,0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'support',175,2,1,1,0);

UPDATE SiteFrontend SET PageTemplate='sites/rodicovska-kontrola-cz/page.html.twig' WHERE SiteId=406;

INSERT INTO Content (Name, `Type`, Script) VALUES ('DownloadResource', 1, 'download/resources.php');
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'ke-stazeni',176,1,1,1,0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'download',176,2,1,1,0);

INSERT INTO ContentTemplate (ContentId,LanguageId,Created,Changed,Title,Content)
	VALUES (176,1,'2021-04-26 17:39:03.000','2021-04-26 15:39:12.000','Ke stažení',
'<p>
{% if session.lang == ''en'' %}
{%   set Released = ''released on'' %}
{%   set Build = ''Build'' %}
{% else %}
{%   set Released = ''uvolněno'' %}
{%   set Build = ''Verze'' %}
{% endif %}
{% for resource in resources %}
{% if resource.name == ''cloud-parental'' %}
<center><a href=''{{ resource.url }}''>
<img src=''https://static.activitymon.com/img/boxes/parental/300.png'' width=''150'' />
<br />
<h3>{{ resource.label }}</h3></a>
{{ Build }} {{ resource.version }}, {{ Released }} {{ resource.released }}<br /></center>
{% endif %}
{% endfor %}
</p>');
INSERT INTO ContentTemplate (ContentId,LanguageId,Created,Changed,Title,Content)
	VALUES (176,2,'2021-04-26 17:39:03.000','2021-04-26 15:39:12.000','Download','<p></p>');

--INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
--	VALUES (8,'download',17,2,1,1,0);
--INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
--	VALUES (8,'ke-stazeni',17,1,1,1,0);

INSERT INTO Content (Name, Type) VALUES ('parBlockSupport', 2);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'podpora',177,1,1,1,0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'support',177,2,1,1,0);
INSERT INTO ContentTemplate (ContentId,LanguageId,Created,Changed,Content)
	VALUES (177,0,'2020-12-20 00:03:04.000','2021-03-14 23:16:59.000','{% if session.lang == ''en'' %}
{%   set Support = ''Support'' %}
{%   set HowToSetup = ''How To Setup'' %}
{% else %}
{%   set Support = ''Podpora'' %}
{%   set HowToSetup = ''Jak nastavit'' %}
{% endif %}
{% set Heading = Support %}
<h2>{{ Heading }}</h2>
<div class=''content''>
  <a href=''{{ path(''parSupport'') }}''>{{ Support }}</a><br />

  <ol>{{ HowToSetup }}</ol>
  <li><a href=''{{ path(''GuideAvast'') }}''>Avast Antivirus</a></li>
  <li><a href=''{{ path(''GuideAvg'') }}''>AVG Antivirus</a></li>
  <li><a href=''{{ path(''GuideCis'') }}''>Comodo Internet Security</a></li>
  <li><a href=''{{ path(''GuideNav'') }}''>Norton Antivirus</a></li>
  <li><a href=''{{ path(''GuideDefender'') }}''>Windows Defender</a></li>
</div>');

INSERT INTO Content (Name, Script, Type) VALUES ('parSubscriptionBeta', 'parental/subscription-beta.php', 1);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'predplatne/beta',178,1,1,1,0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'subscription/beta',178,2,1,1,0);
INSERT INTO ContentTemplate (ContentId,LanguageId,Created,Changed,Title,Content)
	VALUES (178,0,'2021-04-26 17:39:03.000','2021-04-26 15:39:12.000',NULL,'<p>Předplatné na tři měsíce bylo přiřazeno k vašemu účtu</p>');

INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8,'',134,0,1,2,0);

INSERT INTO Content (Name, Type) VALUES ('ActivitiesBlock', 2);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (10,'aktivity',179,1,1,1,0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (10,'activities',179,2,1,1,0);
INSERT INTO ContentTemplate (ContentId,LanguageId,Created,Changed,Content)
	VALUES (179,0,'2020-12-20 00:03:04.000','2021-03-14 23:16:59.000','{% if session.lang == ''en'' %}
{%   set Heading = ''Activities'' %}
{%   set Users = ''Users'' %}
{%   set Applications = ''Applications'' %}
{%   set WebSites = ''WebSites'' %}
{%   set Settings = ''Settings'' %}
{% else %}
{%   set Heading = ''Aktivity'' %}
{%   set Users = ''Uživatelé'' %}
{%   set Applications = ''Aplikace'' %}
{%   set WebSites = ''Webové stránky'' %}
{%   set Settings = ''Nastavení'' %}
{% endif %}
<h2>{{ Heading }}</h2>
<div class=''content''>
<!--  <li><a href=''{{ path(''ActivitiesUsers'') }}''>{{ Users }}</a></li> -->
  <li><a href=''{{ path(''ActivitiesApplications'') }}''>{{ Applications }}</a></li>
  <li><a href=''{{ path(''ActivitiesWebSites'') }}''>{{ WebSites }}</a></li>
  <li><a href=''{{ path(''ActivitiesSettings'') }}''>{{ Settings }}</a></li>
</div>');

ALTER TABLE Subscription DROP COLUMN DatabaseId;

INSERT INTO ConfirmationType (Name,Comment) VALUES ('user-child','User monitoring as  the child');

CREATE TABLE ConfirmationUserMonitoring (
	ConfirmationUuid binary(16) NOT NULL,
	DatabaseId INT NOT NULL,
	UserUuid binary(16) NOT NULL,
	UserMonitoredUuid binary(16) NULL
)
ENGINE=InnoDB
DEFAULT CHARSET=utf8
COLLATE=utf8_general_ci;

INSERT INTO Content (Name, Script, Type, Parameters) VALUES ('parUserMonitoring', 'activities/confirm-user.php', 1, 1);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8, 'aktivity/uzivatel', 180, 1, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8, 'activities/user', 180, 2, 1, 1, 0);

INSERT INTO Content (Name, Script, Type, Parameters) VALUES ('MailConfirmUser', 'activities/confirm-user.php', 1, 0);
INSERT INTO ContentTemplate (ContentId,LanguageId,Created,Changed,Title,Content)
	VALUES (181,1,'2021-05-24 19:03:35.000','2021-05-24 19:03:35.000','Potvrzení rodičovské kontroly uživatele {{ user }}','<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený uživateli,</p>

  <p>obdrželi jsme žádost o vytvoření uživatelského účtu na portálu
  <a href="https://{{ site }}">{{ site }}</a> pro tuto mailovou adresu.
  Pokud jste tuto žádost zaslal(a) Vy klepněte pro potvrzení na tento odkaz:</p>

  <p><a href="https://{{ site }}/cs/potvrzeni/{{ confirmationuuid }}">https://{{ site }}/cs/potvrzeni/{{ confirmationuuid }}</a></p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>V případě, že jste o vytvoření uživatelského účtu nezažádali, se omlouváme za nevyžádanou poštu. Tento
  e-mail prostě ignorujte a smažte jej, žádná další akce z Vaší strany není potřeba - účet nebude vytvořen.</p>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>
');

INSERT INTO Content (Name, Script, Type, Parameters) VALUES ('ActivitiesUsers', 'activities/users.php', 1, 0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8, 'aktivity/uzivatele', 182, 1, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (8, 'activities/users', 182, 2, 1, 1, 0);

ALTER TABLE AccountUserSession MODIFY COLUMN LastAccess timestamp DEFAULT current_timestamp() NOT NULL;

INSERT INTO Content (Name, Script, Type) VALUES ('apiBuild', 'api/build.php', 1);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (13,'build',183,0,1,1,0);

INSERT INTO `Sequence` (Uuid, Counter)VALUES (0x295fbb50f79d409c920642ba0216193d, 179);

INSERT INTO Content (Name, Script, Type, Parameters) VALUES ('AdminAccounts', 'admin/accounts.php', 1, 0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (3, 'administrace/uzivatelske-ucty', 184, 1, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (3, 'administration/user-accounts', 184, 2, 1, 1, 0);

INSERT INTO Content (Name, Script, Type, Parameters) VALUES ('AdminAccount', 'admin/account.php', 1, 1);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (3, 'administrace/uzivatelsky-ucet', 185, 1, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (3, 'administration/user-account', 185, 2, 1, 1, 0);

INSERT INTO Html(Name, LanguageId, Content)
	VALUES ('InfoAccountDeleted', NULL, '{% if request.lang == \'en\' %}\nUser Account has been successsfully deleted{% else %}\nUživatelský účet byl úspěšně smazán{% endif %}');

DELETE FROM Html WHERE Name='OperatingSystems';

INSERT INTO Subject (Uuid,AccountId,`Type`,Name,Comment,Deleted) VALUES
	 (0x69c163d82af211eda2610242ac120002,1,1,'CPL Jobs s.r.o.',NULL,0);
INSERT INTO SubjectBilling (Uuid,SubjectUuid,Invalidated,Email,Phone,FirstName,LastName,Company,Street,City,Zip,State,Country,TaxId,VatId) VALUES
	 (0x69c163d82af211eda2610242ac120002,0x69c163d82af211eda2610242ac120002,NULL,'lucie.matznerova@cpljobs.cz',NULL,NULL,NULL,'CPL Jobs s.r.o.','Jindřišská 16','Praha','110 00',NULL,'Česká Republika','26687036','CZ26687036');
UPDATE Subject SET Deleted=1
	WHERE Uuid=0xEB725D85C3FB4FF7B87FF82BDF4E9A2B;

DELETE FROM Html WHERE Name='ActivitiesChartApps';
DELETE FROM Html WHERE Name='ActivitiesChartSites';
