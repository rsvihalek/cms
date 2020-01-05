/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

UPDATE ScriptText SET Text='Copyright &copy; 2008 - 2020 ActivityMon Software, veškerá práva vyhrazena<br />\r\nTento webový server používá cookies a další nástroje pro sledování pohybu uživatele - používáním těchto stránek berete uvedené na vědomí a s použitím těchto nástrojů a cookies souhlasíte' WHERE Id=20;
UPDATE ScriptText SET Text='Copyright &copy; 2008 - 2020 ActivityMon Software, All Rights Reserved<br />\r\nThis web site uses cookies - by browsing this website you acknowledge cookies using and confirming it' WHERE Id=19;

INSERT INTO Site (Hash, Dns) VALUES (0xe8e3b294a529dda95921cc82e1baa2655d8ff39d, 'api.activitymon.com');
INSERT INTO SiteFrontend (SiteHash, Label) VALUES (0xe8e3b294a529dda95921cc82e1baa2655d8ff39d, 'api.ActivityMon.com');

INSERT INTO Site (Hash, Dns) VALUES (0x73964757aada88f0f8c3c752a549c591e51453ef, 'update.activitymon.com');
INSERT INTO SiteFrontend (SiteHash, Label) VALUES (0x73964757aada88f0f8c3c752a549c591e51453ef, 'update.ActivityMon.com');

INSERT INTO Site (Hash, Dns) VALUES (0xa35ba39d11b6650a9fbf462a18f64d1db1306933, 'go.activitymon.com');
INSERT INTO SiteFrontend (SiteHash, Label) VALUES (0xa35ba39d11b6650a9fbf462a18f64d1db1306933, 'go.ActivityMon.com');

INSERT INTO Site (Hash, Dns, CategoryId) VALUES (0xaf8fd8010cd1f92fcb4db63a77a4c9f592bc9770, 'cloud.activitymon.com');
INSERT INTO SiteFrontend (SiteHash, Label) VALUES (0xaf8fd8010cd1f92fcb4db63a77a4c9f592bc9770, 'cloud.ActivityMon.com');
