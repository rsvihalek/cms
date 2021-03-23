/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--INSERT INTO Announcement(CategoryId, Visible, Created, LanguageId, Text)
--VALUES(8, 1, '2021-02-01', 1, 'Stránky Rodicovska-kontrola.cz byly zprovozněny');
--INSERT INTO Announcement(CategoryId, Visible, Created, LanguageId, Text)
--VALUES(8, 1, '2021-02-01', 2, 'Site Rodicovska-kontrola.cz has been created');

UPDATE ContentCategoryPath SET `Path`='administration/content/categories-list'
	WHERE Id=101;
UPDATE ContentCategoryPath SET `Path`='administrace/obsah/seznam-kategorii'
	WHERE Id=102;

INSERT INTO Content (Name, Script, Parameters)
	VALUES ('AdminContentCategory', 'admin/content-category.php', 1);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (3, 'administration/content/category', 155, 2, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId,`Path`,ContentId,LanguageId,Published,PathType,Http)
	VALUES (3, 'administrace/obsah/kategorie', 155, 1, 1, 1, 0);

-- MailOrderNotPayed
INSERT INTO Content (Name, Script, Parameters)
	VALUES ('MailOrderNotPayed', NULL, 0);
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Title, Content)
	VALUES (156, 1, '2020-03-19 15:34:00', '2020-03-19 15:34:00', 'Platba za objednávku na {{ site }}','<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený zákazníku,</p>

  <p>dosud jsme neobdrželi platbu za Vaši objednávku na našem online obchodě
  <a href=''{{ shopurl }}''>{{ shopname }}</a>:</p>

  <p>Variabilní symbol zrušené objednávky: {{ symbol }}<br />
  Celková částka zrušené objednávky: {{ price }}</p>
  
  <p>V příloze tohoto mailu naleznete proforma fakturu dosud neuhrazené objednávky.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>');

-- MailAccount
UPDATE ContentTemplate SET Title='Potvrzení zřízení účtu na {{ site }}', Content='<!doctype html>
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
'
	WHERE Id=10;

-- MailAccountReset
UPDATE ContentTemplate SET Title='Resetování hesla účtu na portálu {{ site }}', Content='<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený uživateli,</p>

  <p>obdrželi jsme žádost o resetování hesla pro uživatelský účet <a href=''mailto:{{ email }}''>{{ email }}</a>
    na portálu <a href=''https://{{ site }}''>{{ site }}</a>. Pokud jste tuto žádost zaslal(a)
    Vy klepněte pro potvrzení změny hesla na tento odkaz:</p>

  <p><a href=''https://{{ site }}/cs/potvrzeni/{{ confirmationuuid }}''>https://{{ site }}/cs/potvrzeni/{{ confirmationuuid }}</a></p>

  <p>V případě, že jste o resetování hesla k účtu nezažádali, se omlouváme za nevyžádanou poštu. Tento
    e-mail prostě ignorujte a smažte jej, žádná další akce z Vaší strany není potřeba - heslo k Vašemu účtu zůstane nezměněno.</p>
    
  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>
'
	WHERE Id=14;

-- MailCustomInvoice
UPDATE ContentTemplate SET Content='<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený zákazníku,</p>

  <p>děkujeme Vám za objednávku našich služeb a zasíláme Vám platební údaje pro jejich úhradu:</p>

  <p>Bankovní spojení<br />
    pro platby v rámci České republiky: {{ account_cs }}<br />
  IBAN: {{ iban }}<br />
  BIC: {{ bic }}</p>

  <p>Variabilní symbol platby: {{ symbol }}<br />
  Částka celkem: {{ price }}</p>

  <p>V příloze tohoto mailu naleznete fakturu/daňový doklad.</p>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>
'
	WHERE Id=23;

-- MailOrderCancel
UPDATE ContentTemplate SET Title='Zrušení objednávky v obchodě {{ shopname }}', Content='<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený zákazníku,</p>

  <p>vzhledem k tomu, že jsme dosud neobdrželi Vaši platbu za objednávku na našem online obchodě
  <a href=''{{ shopurl }}''>{{ shopname }}</a>, byla tato objednávka zrušena.</p>

  <p>Variabilní symbol zrušené objednávky: {{ symbol }}<br />
  Celková částka zrušené objednávky: {{ price }}</p>
  
  <p>V příloze tohoto mailu naleznete proforma fakturu zrušené objednávky.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>
'
	WHERE Id=19;

-- MailAccountShop
UPDATE ContentTemplate SET Title='{{ site }} - potvrzení vytvoření uživatelského účtu', Content='<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený uživateli,</p>

  <p>obdrželi jsme žádost o vytvoření uživatelského účtu na našem online obchodě
  <a href=''https://{{ site }}/shop.php?session={{ sessionuuid }}''>{{ site }}</a> pro tuto mailovou adresu.
  Pokud jste tuto žádost zaslal(a) Vy klepněte pro potvrzení na tento odkaz:</p>

  <p><a href=''https://{{ site }}/cs/potvrzeni/{{ confirmationuuid }}''>https://{{ site }}/cs/potvrzeni/{{ confirmationuuid }}</a></p>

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
</html>'
	WHERE Id=12;

-- MailOrder
UPDATE ContentTemplate SET Title='Objednávka v obchodě {{ site }}', Content='<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený zákazníku,</p>

  <p>děkujeme Vám za objednávku na našem online obchodě <a href="https://{{ site }}">{{ site }}</a> a zasíláme Vám
  platební údaje pro úhradu zmíněné objednávky:</p>

  <p>Bankovní spojení<br />
    pro platby v rámci České republiky: {{ account_cs }}<br />
  IBAN: {{ iban }}<br />
  BIC: {{ bic }}</p>

  <p>Variabilní symbol platby: {{ symbol }}<br />
  Částka celkem: {{ price }}</p>

  <p>V příloze tohoto mailu naleznete proforma fakturu s podrobnostmi objednávky. Po uhrazení, a připsaní částky na náš
  bankovní účet, Vám bude zaslána výsledná faktura - daňový doklad, a k Vašemu účtu budou přiřazeny zakoupené produkty.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>'
	WHERE Id=17;

-- MailPayment
UPDATE ContentTemplate SET Title='Zakoupené produkty z obchodu {{ site }}', Content='<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený zákazníku,</p>

  <p>děkujeme Vám ještě jednou za nákup na našem online obchodě <a href="https://{{ site }}">{{ site }}</a>. Vaše platba
  byla v pořádku připsána na náš účet.</p>

  <p>Zakoupené produkty byly přiřazeny k Vašemu účtu <a href="mailto:{{ email }}">{{ email }}</a> a budou Vám zobrazeny
  hned na úvodní stránce po přihlášení do Vašeho účtu <a href="https://{{ site }}">{{ site }}</a>.</p>

  <p>Pokud mezi zakoupenými produkty byl(y) i aktivační klíč(e) pak je naleznete v příloze.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>
'
	WHERE Id=21;

-- MailEndSubscriptionNear
INSERT INTO Content (Name, Script, Parameters) VALUES ('MailEndSubscriptionNear', NULL, 0);
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Title, Content)
	VALUES (157, 1, '2020-03-19 20:03:00', '2020-03-19 20:03:00', 'Blíží se konec předplatného', '<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený zákazníku,</p>

  <p>věříme, že jste s naším produktem spokojeni. Blíží se však konec Vašeho předplatného a proto Vám nabízíme jeho prodloužení
  v našem online obchodě <a href=''https://{{ site }}''>https://{{ site }}</a>.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>');

-- MailEndSubscription
INSERT INTO Content (Name, Script, Parameters) VALUES ('MailEndSubscription', NULL, 0);
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Title, Content)
	VALUES (158, 1, '2020-03-19 20:42:00', '2020-03-19 20:42:00', 'Vaše předplatné včera skončilo', '<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený zákazníku,</p>

  <p>věříme, že jste s naším produktem byli spokojeni. Dnes Vámi zakoupené předplatné skončilo a proto Vám nabízíme jeho prodloužení
  v našem online obchodě <a href=''https://{{ site }}''>https://{{ site }}</a>.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>');

-- MailEndActivationKeyNear
INSERT INTO Content (Name, Script, Parameters) VALUES ('MailEndActivationKeyNear', NULL, 0);
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Title, Content)
	VALUES (159, 1, '2020-03-19 20:54:00', '2020-03-19 20:54:00', 'Blíží se konec aktualizačního období aktivačního klíče', '<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený zákazníku,</p>

  <p>věříme, že jste s naším produktem spokojeni. Blíží se však konec aktualizačního období Vámi zakoupeného
  aktivačního klíče a proto Vám nabízíme zakoupení jeho prodloužení v našem online obchodě <a href=''https://{{ site }}''>https://{{ site }}</a>.</p>

  <p>Samozřejmě Vám náš produkt bude fungovat i nadále jako dosud i bez zakoupení aktualizací, ale nebudete
  moci stahovat jeho aktualizace a používat tak nové funkce, opravy a vylepšení.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>');
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Title, Content)
	VALUES (159, 2, '2020-03-19 20:54:00', '2020-03-19 20:54:00', 'Blíží se konec aktualizačního období aktivačního klíče', '<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Dear customer,</p>

  <p>we believe you are satisfied with our product. We would like to inform you update period of activation key
  will expire in 14 todays. We would like to offer you to purchase the update of it in our online shop
  <a href=''https://{{ site }}''>https://{{ site }}</a>.</p>

  <p>Ofcourse our product will continue to work with no limitation in the future without the updates purchase
  but you will not be able to download updates with fixes, new functions and improvements.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>Sincerely<br />
  ActivityMon Software team</p>

</body>
</html>');

-- MailEndActivationKey
INSERT INTO Content (Name, Script, Parameters) VALUES ('MailEndActivationKey', NULL, 0);
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Title, Content)
	VALUES (160, 1, '2020-03-19 21:01:00', '2020-03-19 21:01:00', 'Aktualizační období Vašeho aktivačního klíče skončilo', '<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Vážený zákazníku,</p>

  <p>věříme, že jste s naším produktem byli spokojeni. Dnes skončilo aktualizační období Vámi zakoupeného
  aktivačního klíče a proto Vám nabízíme jeho prodloužení v našem online obchodě
  <a href=''https://{{ site }}''>https://{{ site }}</a>.</p>

  <p>Samozřejmě Vám náš produkt bude fungovat i nadále jako dosud i bez zakoupení aktualizací, ale nebudete
  moci stahovat jeho aktualizace a používat tak nové funkce, opravy a vylepšení.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>S pozdravem a přáním hezkého dne<br />
  ActivityMon Software tým</p>

</body>
</html>');
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Title, Content)
	VALUES (160, 2, '2020-03-19 21:01:00', '2020-03-19 21:01:00', 'Activation key update period expired', '<!doctype html>
<html>
<head>
  <meta charset="UTF-8" />
  <link rel="stylesheet" type="text/css" href="https://static.activitymon.com/mails/styles.css">
</head>

<body>

  <p>Dear customer,</p>

  <p>we believe you are satisfied with our product. We have to inform you update period of activation key
  has expired today and we would like to offer you to purchase the update of it in our online shop
  <a href=''https://{{ site }}''>https://{{ site }}</a>.</p>

  <p>Ofcourse our product will continue to work with no limitation in the future without the updates purchase
  but you will not be able to download updates with fixes, new functions and improvements.</p>

  <table><tr>
    <td><img src="https://static.activitymon.com/img/boxes/parental/150.png" alt="ActivityMon Parental Control" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/workstation/150.png" alt="ActivityMon Workstation" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/server/150.png" alt="ActivityMon Server" /></td>
    <td><img src="https://static.activitymon.com/img/boxes/terminal/150.png" alt="ActivityMon Terminal Server" /></td>
  </tr></table>

  <p>Sincerely<br />
  ActivityMon Software team</p>

</body>
</html>');

INSERT INTO FileType (Id, Name, Mime, Extension) VALUES (8, 'HyperText Markup Language', 'text/html', 'html');
ALTER TABLE ContentTemplate ADD MimeTypeId INT DEFAULT NULL;

INSERT INTO Content (Name, Script, Parameters) VALUES ('baseRobotsTxt', NULL, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (4, 'robots.txt', 161, 0, 1, 1, 1);
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Content, MimeTypeId)
	VALUES (161, 0, '2021-03-22 18:04:34.000','2021-03-22 18:04:34.000','User-agent: *
Disallow: /',4);

INSERT INTO Content (Name, Script, Parameters) VALUES ('actRobotsTxt', NULL, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (1, 'robots.txt', 162, 0, 1, 1, 1);
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Content, MimeTypeId)
	VALUES (162, 0, '2021-03-22 18:04:34.000','2021-03-22 18:04:34.000','User-agent: *
Disallow:',4);

INSERT INTO Content (Name, Script, Parameters) VALUES ('emulRobotsTxt', NULL, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (2, 'robots.txt', 163, 0, 1, 1, 1);
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Content, MimeTypeId)
	VALUES (163, 0, '2021-03-22 18:04:34.000','2021-03-22 18:04:34.000','User-agent: *
Disallow:',4);

UPDATE SiteFrontend SET DefaultLanguageId=2 WHERE SiteId=1105;
INSERT INTO Content (Name,Script) VALUES ('apiIndex','api/index.php');
INSERT INTO ContentCategoryPath (Path, CategoryId, ContentId, LanguageId, Published, PathType, Http)
	VALUES ('', 13, 164, 0, 1, 1, 0);

INSERT INTO Content (Name,Script) VALUES ('apiBackend','api/backend.php');
INSERT INTO ContentCategoryPath (Path, CategoryId, ContentId, LanguageId, Published, PathType, Http)
	VALUES ('backend.php', 13, 165, 0, 1, 1, 0);

INSERT INTO Content (Name,Script) VALUES ('apiResource','api/resource.php');
INSERT INTO ContentCategoryPath (Path, CategoryId, ContentId, LanguageId, Published, PathType, Http)
	VALUES ('resource.php', 13, 166, 0, 1, 1, 1);

INSERT INTO Content (Name,Script) VALUES ('apiCronDaily','cron/daily.php');
INSERT INTO ContentCategoryPath (Path, CategoryId, ContentId, LanguageId, Published, PathType, Http)
	VALUES ('cron/daily', 13, 167, 0, 1, 1, 0);

INSERT INTO Content (Name,Script) VALUES ('apiCronHourly','cron/hourly.php');
INSERT INTO ContentCategoryPath (Path, CategoryId, ContentId, LanguageId, Published, PathType, Http)
	VALUES ('cron/hourly', 13, 168, 0, 1, 1, 0);

INSERT INTO Content (Name,Script) VALUES ('apiCronWeekly','cron/weekly.php');
INSERT INTO ContentCategoryPath (Path, CategoryId, ContentId, LanguageId, Published, PathType, Http)
	VALUES ('cron/weekly', 13, 169, 0, 1, 1, 0);

CREATE TABLE Resource (
	Id INT auto_increment NOT NULL,
	Name varchar(50) NOT NULL,
	CONSTRAINT Resource_PK PRIMARY KEY (Id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO Resource (Name) VALUES ('cloud-parental');         -- 1
INSERT INTO Resource (Name) VALUES ('cloud-parental-moncore'); -- 2
INSERT INTO Resource (Name) VALUES ('mssql32');                -- 3
INSERT INTO Resource (Name) VALUES ('mssql64');                -- 4
INSERT INTO Resource (Name) VALUES ('MsSql2012x86');           -- 5
INSERT INTO Resource (Name) VALUES ('MsSql2012x64');           -- 6
INSERT INTO Resource (Name) VALUES ('MsSql2019x64');           -- 7

UPDATE SetupVersion SET Label='0.0.0.0' WHERE Id=37;
INSERT INTO SetupVersion (Label,Serialized) VALUES ('2.2.0.177',570425521);

CREATE TABLE ResourceFile (
	Id INT auto_increment NOT NULL,
	ResourceId INT NOT NULL,
	Released DATETIME NOT NULL,
	VersionId INT NOT NULL,
	Size BIGINT NOT NULL,
	Url varchar(200) NOT NULL,
	Published BIT NOT NULL,
	CONSTRAINT ResourceFile_PK PRIMARY KEY (Id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
INSERT INTO ResourceFile (ResourceId, Released, VersionId, `Size`, Url, Published)
	VALUES (3, '2010-01-01 00:00:00.000', 37, 115763632, 'https://downloads.activitymon.com/mssql/SQLEXPR2008_x86_ENU.exe', 1);
INSERT INTO ResourceFile (ResourceId, Released, VersionId, `Size`, Url, Published)
	VALUES (4, '2010-01-01 00:00:00.000', 37, 128331696, 'https://downloads.activitymon.com/mssql/SQLEXPR2008_x64_ENU.exe', 1);
INSERT INTO ResourceFile (ResourceId, Released, VersionId, `Size`, Url, Published)
	VALUES (5, '2010-01-01 00:00:00.000', 37, 263173304, 'https://downloads.activitymon.com/mssql/en_sql_server_2012_express_with_service_pack_4_x86_100066349.exe', 1);
INSERT INTO ResourceFile (ResourceId, Released, VersionId, `Size`, Url, Published)
	VALUES (6, '2010-01-01 00:00:00.000', 37, 312128848, 'https://downloads.activitymon.com/mssql/en_sql_server_2012_express_with_service_pack_4_x64_100066349.exe', 1);
INSERT INTO ResourceFile (ResourceId, Released, VersionId, `Size`, Url, Published)
	VALUES (7, '2010-01-01 00:00:00.000', 37, 268090448, 'https://downloads.activitymon.com/mssql/SQL2019-SSEI-Expr.exe', 1);
INSERT INTO ResourceFile (ResourceId, Released, VersionId, `Size`, Url, Published)
	VALUES (1, '2021-03-22 13:38:00.000', 52, 12527400, 'https://downloads.activitymon.com/2-2/RodicovskaKontrolaCz-2-2-0-177.exe', 1);
INSERT INTO ResourceFile (ResourceId, Released, VersionId, `Size`, Url, Published)
	VALUES (2, '2021-03-22 13:38:00.000', 52, 7127176, 'https://downloads.activitymon.com/2-2/MonCoreSetup-2-2-0-177.exe', 1);

UPDATE ContentCategoryPath SET CategoryId=1 WHERE Id=356;
UPDATE ContentCategory SET Name='site base' WHERE Id=4;
UPDATE Content SET Name='baseBanIp' WHERE Id=58;

INSERT INTO Content (Name, Script, Parameters) VALUES ('apiHeurekaXml', NULL, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (13, 'heureka.xml', 170, 0, 1, 1, 1);
INSERT INTO ContentTemplate (ContentId, LanguageId, Created, Changed, Content, MimeTypeId)
	VALUES (170,0,'2021-03-22 20:56:49.000','2021-03-22 20:56:49.000','<?xml version="1.0" encoding="utf-8" ?>
<SHOP>
<!-- http://sluzby.heureka.cz/napoveda/import/ -->
  
  <!-- ActivityMon Parental Control -->
  <SHOPITEM>  
    <PRODUCT>ActivityMon Parental Control</PRODUCT>
    <DESCRIPTION>
      ActivityMon Parental Control umožňuje sledovat činnost uživatelů na jednom
      domácím počítači a následně získaná data prohlížet a analyzovat.
      Umožní vám tak zjistit co např. dělají děti na počítači
      (parental control).

      ActivityMon umí sledovat spouštěné a běžící procesy, jejich
      používání uživatelem, snímat obrazovku nebo aktivní okno podle
      zadaných kritérií, snímat stisknuté klávesy, připojená/odpojená
      zařízení atd. Samozřejmostí je komfortní a uživatelsky přívětivý
      prohlížeč událostí, ve kterém je možné prohlédnout, analyzovat,
      exportovat získaná data a screenshoty. Součástí je i přehledný
      pohled na data ve formě kalendáře jak ho znáte z aplikace
      MS Outlook.

      Zakoupená licence může být provozována navždy. Součástí licence
      je i 12 měsíců bezplatných aktualizací!

      Získaná data aplikace uchovává po určenou dobu, data jsou chráněna
      přístupovým heslem a 256ti bitovým AES algoritmem proti zneužití.
    </DESCRIPTION>
    <URL>http://www.activitymon.com/cs/produkty/home-family</URL>
    <IMGURL>https://static.activitymon.com/img/boxes/parental/300.png</IMGURL>
    <PRICE>832,50</PRICE>
    <PRICE_VAT>999</PRICE_VAT>
    <VAT>21</VAT>
    <MANUFACTURER>Roman Švihálek, ActivityMon Software</MANUFACTURER>
    <DELIVERY_DATE>0</DELIVERY_DATE>
    <CATEGORYTEXT>Počítače a kancelář - Software - Kancelářské aplikace</CATEGORYTEXT>
  </SHOPITEM>

  <!-- ActivityMon Family -->
  <SHOPITEM>
    <PRODUCT>ActivityMon Family (5 domácích počítačů)</PRODUCT>
    <DESCRIPTION>
      ActivityMon Family umožňuje sledovat činnost uživatelů až na
      pěti domácích počítačích v rámci jedné rodiny, používaných pro
      nevýdělečné účely. Získaná data je možné následně prohlížet a
      analyzovat. Umožní vám tak zjistit co např. dělají děti na
      počítači (parental control).

      ActivityMon umí sledovat spouštěné a běžící procesy, jejich
      používání uživatelem, snímat obrazovku nebo aktivní okno podle
      zadaných kritérií, snímat stisknuté klávesy, připojená/odpojená
      zařízení atd. Samozřejmostí je komfortní a uživatelsky přívětivý
      prohlížeč událostí, ve kterém je možné prohlédnout, analyzovat,
      exportovat získaná data a screenshoty. Součástí je i přehledný
      pohled na data ve formě kalendáře jak ho znáte z aplikace
      MS Outlook.

      Zakoupená licence může být provozována navždy. Součástí licence
      je i 12 měsíců bezplatných aktualizací!

      Získaná data aplikace uchovává po určenou dobu, data jsou chráněna
      přístupovým heslem a 256ti bitovým AES algoritmem proti zneužití.
    </DESCRIPTION>
    <URL>http://www.activitymon.com/cs/produkty/family</URL>
    <IMGURL>https://static.activitymon.com/img/boxes/parental/300.png</IMGURL>
    <PRICE>2165,83</PRICE>
    <PRICE_VAT>2599</PRICE_VAT>
    <VAT>21</VAT>
    <MANUFACTURER>Roman Švihálek, ActivityMon Software</MANUFACTURER>
    <DELIVERY_DATE>0</DELIVERY_DATE>
    <CATEGORYTEXT>Počítače a kancelář - Software - Kancelářské aplikace</CATEGORYTEXT>
  </SHOPITEM>

  <!-- ActivityMon Workstation - 1 licence -->
  <SHOPITEM>
    <PRODUCT>ActivityMon Workstation (sledování zaměstnanců) - 1 licence navždy, 12 měsíců bezplatných aktualizací</PRODUCT>
    <DESCRIPTION>
      ActivityMon umožňuje sledovat činnost zaměstnanců na počítači
      a následně získaná data prohlížet a analyzovat. Umožní vám tak
      zjistit co dělají Vaši zaměstnanci v pracovní době, zda dělají
      to co jim bylo zadáno a zda např. nevynášejí firemní data.

      ActivityMon umí sledovat spouštěné a běžící procesy, jejich
      používání uživatelem, snímat obrazovku nebo aktivní okno podle
      zadaných kritérií, detekovat čas nečinnosti uživatele, snímat
      stisknuté klávesy, připojená/odpojená zařízení, atd. Samozřejmostí
      je komfortní a uživatelsky přívětivý prohlížeč událostí, ve kterém
      je možné prohlédnout, analyzovat, exportovat získaná data a
      screenshoty. Součástí je i přehledný pohled na data ve formě
      kalendáře.
      
      Data ze sledovaných počítačů je možné nechat distribuovat po síti
      LAN nebo pomocí FTP i na vzdálené servery. Následně si tak můžete
      prohlédnout činnost zaměstnanců na jednom místě bez fyzického
      přístupu ke sledovaným počítačům. Sledované počítače samozřejmě v
      takovou chvíli nemusí ani běžet.
      
      Zakoupená licence může být provozována navždy (narozdíl od mnoha
      konkurenčních produktů). Součástí licence je i 12 měsíců bezplatných
      aktualizací!

      Získaná data aplikace uchovává po určenou dobu, data jsou chráněna
      přístupovým heslem a 256ti bitovým AES algoritmem proti zneužití.
    </DESCRIPTION>
    <URL>http://www.activitymon.com/cs/produkty/corporate</URL>
    <IMGURL>https://static.activitymon.com/img/boxes/workstation/300.png</IMGURL>
    <PRICE>1165,83</PRICE>
    <PRICE_VAT>1399</PRICE_VAT>
    <VAT>21</VAT>
    <MANUFACTURER>Roman Švihálek, ActivityMon Software</MANUFACTURER>
    <DELIVERY_DATE>0</DELIVERY_DATE>
    <CATEGORYTEXT>Počítače a kancelář - Software - Kancelářské aplikace</CATEGORYTEXT>
  </SHOPITEM>

  <!-- ActivityMon Corporate - 5 licenci -->
  <SHOPITEM>
    <PRODUCT>ActivityMon Corporate (sledování zaměstnanců) - 5 licencí navždy, 12 měsíců bezplatných aktualizací</PRODUCT>
    <DESCRIPTION>
      ActivityMon umožňuje sledovat činnost zaměstnanců na počítači
      a následně získaná data prohlížet a analyzovat. Umožní vám tak
      zjistit co dělají Vaši zaměstnanci v pracovní době, zda dělají
      to co jim bylo zadáno a zda např. nevynášejí firemní data.

      ActivityMon umí sledovat spouštěné a běžící procesy, jejich
      používání uživatelem, snímat obrazovku nebo aktivní okno podle
      zadaných kritérií, detekovat čas nečinnosti uživatele, snímat
      stisknuté klávesy, připojená/odpojená zařízení, atd. Samozřejmostí
      je komfortní a uživatelsky přívětivý prohlížeč událostí, ve kterém
      je možné prohlédnout, analyzovat, exportovat získaná data a
      screenshoty. Součástí je i přehledný pohled na data ve formě
      kalendáře.

      Data ze sledovaných počítačů je možné nechat distribuovat po síti
      LAN nebo pomocí FTP i na vzdálené servery. Následně si tak můžete
      prohlédnout činnost zaměstnanců na jednom místě bez fyzického
      přístupu ke sledovaným počítačům. Sledované počítače samozřejmě v
      takovou chvíli nemusí ani běžet.

      Zakoupená licence může být provozována navždy (narozdíl od mnoha
      konkurenčních produktů). Součástí licence je i 12 měsíců bezplatných
      aktualizací!

      Získaná data aplikace uchovává po určenou dobu, data jsou chráněna
      přístupovým heslem a 256ti bitovým AES algoritmem proti zneužití.
    </DESCRIPTION>
    <URL>http://www.activitymon.com/cs/produkty/corporate-5-licenci</URL>
    <IMGURL>https://static.activitymon.com/img/boxes/workstation/300.png</IMGURL>
    <PRICE>4879</PRICE>
    <PRICE_VAT>5854,8</PRICE_VAT>
    <VAT>21</VAT>
    <MANUFACTURER>Roman Švihálek, ActivityMon Software</MANUFACTURER>
    <DELIVERY_DATE>0</DELIVERY_DATE>
    <CATEGORYTEXT>Počítače a kancelář - Software - Kancelářské aplikace</CATEGORYTEXT>
  </SHOPITEM>

  <!-- ActivityMon Workstation - 10 licenci -->
  <SHOPITEM>
    <PRODUCT>ActivityMon Workstation (sledování zaměstnanců) - 10 licencí navždy, 12 měsíců bezplatných aktualizací</PRODUCT>
    <DESCRIPTION>
      ActivityMon umožňuje sledovat činnost zaměstnanců na počítači
      a následně získaná data prohlížet a analyzovat. Umožní vám tak
      zjistit co dělají Vaši zaměstnanci v pracovní době, zda dělají
      to co jim bylo zadáno a zda např. nevynášejí firemní data.

      ActivityMon umí sledovat spouštěné a běžící procesy, jejich
      používání uživatelem, snímat obrazovku nebo aktivní okno podle
      zadaných kritérií, detekovat čas nečinnosti uživatele, snímat
      stisknuté klávesy, připojená/odpojená zařízení, atd. Samozřejmostí
      je komfortní a uživatelsky přívětivý prohlížeč událostí, ve kterém
      je možné prohlédnout, analyzovat, exportovat získaná data a
      screenshoty. Součástí je i přehledný pohled na data ve formě
      kalendáře.

      Data ze sledovaných počítačů je možné nechat distribuovat po síti
      LAN nebo pomocí FTP i na vzdálené servery. Následně si tak můžete
      prohlédnout činnost zaměstnanců na jednom místě bez fyzického
      přístupu ke sledovaným počítačům. Sledované počítače samozřejmě v
      takovou chvíli nemusí ani běžet.

      Zakoupená licence může být provozována navždy (narozdíl od mnoha
      konkurenčních produktů). Součástí licence je i 12 měsíců bezplatných
      aktualizací!

      Získaná data aplikace uchovává po určenou dobu, data jsou chráněna
      přístupovým heslem a 256ti bitovým AES algoritmem proti zneužití.
    </DESCRIPTION>
    <URL>http://www.activitymon.com/cs/produkty/corporate-10-licenci</URL>
    <IMGURL>https://static.activitymon.com/img/boxes/workstation/300.png</IMGURL>
    <PRICE>7278,7</PRICE>
    <PRICE_VAT>6065,6</PRICE_VAT>
    <VAT>21</VAT>
    <MANUFACTURER>Roman Švihálek, ActivityMon Software</MANUFACTURER>
    <DELIVERY_DATE>0</DELIVERY_DATE>
    <CATEGORYTEXT>Počítače a kancelář - Software - Kancelářské aplikace</CATEGORYTEXT>
  </SHOPITEM>

  <!-- ActivityMon Workstation - 20 licenci -->
  <SHOPITEM>
    <PRODUCT>ActivityMon Workstation (sledování zaměstnanců) - 20 licencí navždy, 12 měsíců bezplatných aktualizací</PRODUCT>
    <DESCRIPTION>
      ActivityMon umožňuje sledovat činnost zaměstnanců na počítači
      a následně získaná data prohlížet a analyzovat. Umožní vám tak
      zjistit co dělají Vaši zaměstnanci v pracovní době, zda dělají
      to co jim bylo zadáno a zda např. nevynášejí firemní data.

      ActivityMon umí sledovat spouštěné a běžící procesy, jejich
      používání uživatelem, snímat obrazovku nebo aktivní okno podle
      zadaných kritérií, detekovat čas nečinnosti uživatele, snímat
      stisknuté klávesy, připojená/odpojená zařízení, atd. Samozřejmostí
      je komfortní a uživatelsky přívětivý prohlížeč událostí, ve kterém
      je možné prohlédnout, analyzovat, exportovat získaná data a
      screenshoty. Součástí je i přehledný pohled na data ve formě
      kalendáře.

      Data ze sledovaných počítačů je možné nechat distribuovat po síti
      LAN nebo pomocí FTP i na vzdálené servery. Následně si tak můžete
      prohlédnout činnost zaměstnanců na jednom místě bez fyzického
      přístupu ke sledovaným počítačům. Sledované počítače samozřejmě v
      takovou chvíli nemusí ani běžet.

      Zakoupená licence může být provozována navždy (narozdíl od mnoha
      konkurenčních produktů). Součástí licence je i 12 měsíců bezplatných
      aktualizací!

      Získaná data aplikace uchovává po určenou dobu, data jsou chráněna
      přístupovým heslem a 256ti bitovým AES algoritmem proti zneužití.
    </DESCRIPTION>
    <URL>http://www.activitymon.com/cs/produkty/corporate-20-licenci</URL>
    <IMGURL>https://static.activitymon.com/img/boxes/workstation/300.png</IMGURL>
    <PRICE>8855,8</PRICE>
    <PRICE_VAT>10627</PRICE_VAT>
    <VAT>21</VAT>
    <MANUFACTURER>Roman Švihálek, ActivityMon Software</MANUFACTURER>
    <DELIVERY_DATE>0</DELIVERY_DATE>
    <CATEGORYTEXT>Počítače a kancelář - Software - Kancelářské aplikace</CATEGORYTEXT>
  </SHOPITEM>

  <!-- ActivityMon Server -->
  <SHOPITEM>
    <PRODUCT>ActivityMon Server (sledování zaměstnanců)</PRODUCT>
    <DESCRIPTION>
      ActivityMon umožňuje sledovat činnost zaměstnanců na firemním
      serveru a následně získaná data prohlížet a analyzovat. Umožní
      vám tak zjistit co dělají Vaši zaměstnanci v pracovní době, zda
      dělají to co jim bylo zadáno a zda např. nevynášejí firemní data.

      ActivityMon umí sledovat spouštěné a běžící procesy, jejich
      používání uživatelem, snímat obrazovku nebo aktivní okno podle
      zadaných kritérií, detekovat čas nečinnosti uživatele, snímat
      stisknuté klávesy, připojená/odpojená zařízení, atd. Samozřejmostí
      je komfortní a uživatelsky přívětivý prohlížeč událostí, ve kterém
      je možné prohlédnout, analyzovat, exportovat získaná data a
      screenshoty. Součástí je i přehledný pohled na data ve formě
      kalendáře.

      Data ze sledovaných počítačů je možné nechat distribuovat po síti
      LAN nebo pomocí FTP i na vzdálené servery. Následně si tak můžete
      prohlédnout činnost zaměstnanců na jednom místě bez fyzického
      přístupu ke sledovaným počítačům. Sledované počítače samozřejmě v
      takovou chvíli nemusí ani běžet.

      Zakoupená licence může být provozována navždy (narozdíl od mnoha
      konkurenčních produktů). Součástí licence je i 12 měsíců bezplatných
      aktualizací!

      Získaná data aplikace uchovává po určenou dobu, data jsou chráněna
      přístupovým heslem a 256ti bitovým AES algoritmem proti zneužití.
    </DESCRIPTION>
    <URL>http://www.activitymon.com/cs/produkty/server</URL>
    <IMGURL>https://static.activitymon.com/img/boxes/server/300.png</IMGURL>
    <PRICE>2249,17</PRICE>
    <PRICE_VAT>2699</PRICE_VAT>
    <VAT>21</VAT>
    <MANUFACTURER>Roman Švihálek, ActivityMon Software</MANUFACTURER>
    <DELIVERY_DATE>0</DELIVERY_DATE>
    <CATEGORYTEXT>Počítače a kancelář - Software - Kancelářské aplikace</CATEGORYTEXT>
  </SHOPITEM>
</SHOP>
',3);

INSERT INTO Content (Name, Script, Parameters) VALUES ('apiError', 'api/error.php', 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (13, 'error', 171, 0, 1, 1, 1);

INSERT INTO Content (Name, Script, Parameters) VALUES ('AdminWebResources', 'admin/web-resources.php', 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (3, 'administration/web-resources', 172, 2, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (3, 'administrace/webove-zdroje', 172, 1, 1, 1, 0);

INSERT INTO Content (Name, Script, Parameters) VALUES ('AdminWebResource', 'admin/web-resource.php', 1);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (3, 'administration/web-resource', 173, 2, 1, 1, 0);
INSERT INTO ContentCategoryPath (CategoryId, `Path`, ContentId, LanguageId, Published, PathType, Http)
	VALUES (3, 'administrace/webovy-zdroj', 173, 1, 1, 1, 0);

ALTER TABLE Resource ADD CONSTRAINT Resource_UN UNIQUE KEY (Name);

INSERT INTO HttpMethod (Id, `Method`) VALUES (5, 'OPTIONS');
