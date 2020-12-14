/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

RENAME TABLE Invoice2 TO Invoice;
RENAME TABLE Invoice2Item TO InvoiceItem;
RENAME TABLE Invoice2File TO InvoiceFile;

DELETE FROM ScriptText WHERE Variable IN ('Registration', 'Shop');

UPDATE ContentCategoryPath SET LanguageId=2 WHERE Id=49;

INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProductCategory1', 2, 'Parental Control Setup Package');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProductCategory2', 2, 'Employee Surveillance Setup Packge');
INSERT INTO Html (Name, LanguageId, Content) VALUES ('ProductCategory3', 2, 'Network Surveillance Setup Package');

DELETE FROM Html WHERE Name IN ('ConfirmationSent', 'CopyrightHeader', 'BeforeContact', 'FAQ', 'avast', 'avg', 'nav', 'cis');
UPDATE Html SET Content='(c) Copyright 2008 - 2021 Roman Svihalek, ActivityMon Software' WHERE Id=80;

UPDATE Content SET Script='download/summary.php' WHERE Id=17;
UPDATE Content SET Script='download/parental.php' WHERE Id=19;
UPDATE Content SET Script='download/commercial.php' WHERE Id=20;
UPDATE Content SET Script='download/network.php' WHERE Id=21;

UPDATE ContentTemplate
	SET Content='<p>Před tím než budete kontaktovat technickou podporu podívejte se na <a href="#faq">často kladené otázky</a>, odpověď možná naleznete již tam.</p>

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
Windows&reg; 8.1/8/7<br />
Windows&reg; Vista/XP</center>
</td><td>
<center><img alt="Microsoft Windows" src="https://static.activitymon.com/img/win/400.png" width="60" height="60" align="left" />Windows&reg; Server 2016<br />
Windows&reg; Server 2012 (R2)/2008 (R2)<br />
Windows&reg; Server 2003</center></td></tr></table></div>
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
<a href="{{ path(''Download'') }}">Ke stažení</a>. Verzi je možné bezplatně používat až po&nbsp;dobu 15ti dnů abyste si mohli vyzkoušet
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
<p>Tel.: +420 725 365 757</p>'
	WHERE Id=36;

UPDATE ContentTemplate
	SET Content='<p>Before you contact our technical support see the <a href="#faq">Frequently Asked Question</a>, please.</p>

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
Windows&reg; 8.1/8/7<br />
Windows&reg; Vista/XP</center>
</td><td>
<center><img alt="Microsoft Windows" src="https://static.activitymon.com/img/win/400.png" width="60" height="60" align="left" />Windows&reg; Server 2016<br />
Windows&reg; Server 2012 (R2)/2008 (R2)<br />
Windows&reg; Server 2003</center></td></tr></table></div>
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
<div id="faq-answer-3" class="faq-answer">Trial version is available for download in the <a href=''{{ path(''Download'') }}''>Download</a> section. It can be used without any charge for 7 days from&nbsp;the first installation to test ActivityMon functionality and features.</div>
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
<p>Phone: +420 725 365 757</p>'
	WHERE Id=37;

INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, Published, PathType, Http) VALUES (4, 'xmlrpc.php', 58, 1, 1, 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, Published, PathType, Http) VALUES (4, 'blog/xmlrpc.php', 58, 1, 1, 1);

UPDATE SiteRequest SET ResponseStatus=NULL WHERE Id<=42016;
UPDATE SiteFrontend SET PageTemplate='activitymon.html.twig', DefaultLanguageId=1 WHERE SiteId=45;

UPDATE `Language` SET Name='cs' WHERE Id=1;
ALTER TABLE `Language` ADD AliasId TINYINT NULL;
INSERT INTO `Language` (Id, Name, AliasId) VALUES (3, 'cz', 1);

INSERT INTO Content (Name, Script, Parameters) VALUES ('AdminContentSites', 'admin/sites-frontend.php', 0);
INSERT INTO ContentCategoryPath (LanguageId, CategoryId, `Path`, ContentId, Published, PathType, Http)
        VALUES (1, 3, 'administrace/obsah/weby', (SELECT Id FROM Content WHERE Name='AdminContentSites'), 1, 1, 0);
INSERT INTO ContentCategoryPath (LanguageId, CategoryId, `Path`, ContentId, Published, PathType, Http)
        VALUES (2, 3, 'administration/content/sites', (SELECT Id FROM Content WHERE Name='AdminContentSites'), 1, 1, 0);

INSERT INTO Content (Name, Script, Parameters) VALUES ('AdminContentSite', 'admin/site-frontend.php', 1);
INSERT INTO ContentCategoryPath (LanguageId, CategoryId, `Path`, ContentId, Published, PathType, Http)
        VALUES (1, 3, 'administrace/obsah/web', (SELECT Id FROM Content WHERE Name='AdminContentSite'), 1, 1, 0);
INSERT INTO ContentCategoryPath (LanguageId, CategoryId, `Path`, ContentId, Published, PathType, Http)
        VALUES (2, 3, 'administration/content/site', (SELECT Id FROM Content WHERE Name='AdminContentSite'), 1, 1, 0);
