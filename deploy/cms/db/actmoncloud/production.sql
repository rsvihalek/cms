-- phpMyAdmin SQL Dump
-- version 4.8.5
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Mar 15, 2021 at 02:24 PM
-- Server version: 10.3.17-MariaDB
-- PHP Version: 7.4.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `actmoncloud001`
--

DELIMITER $$
--
-- Procedures
--
CREATE PROCEDURE `activitiesEnvironment` (IN `deviceid` INT, IN `installguid` BINARY(16), IN `osversionid` INT, IN `computerid` INT, IN `domainid` INT)  NO SQL
BEGIN
	DECLARE envid INT;

	START TRANSACTION;

	COMMIT;
    
    SELECT envid;
END$$

CREATE PROCEDURE `updateApplicationUsage` (IN `accountid` INT)  BEGIN
    DECLARE startday DATE;
    DECLARE stopday DATE;
    DECLARE processday DATE;
    DECLARE mintime DATETIME;
    DECLARE maxtime DATETIME;

    START TRANSACTION;

	DELETE FROM TempApps;

    INSERT INTO TempApps (SessionGuid, ModuleId, Started, Stopped)
    SELECT p.SessionGuid, IFNULL(m.Id, 0) AS ModuleId, p.Started, p.Stopped FROM Process p
    LEFT OUTER JOIN Module m ON p.ModuleId=m.Id
    LEFT OUTER JOIN Path pth ON m.PathHash=pth.Hash
    WHERE p.Modified=1
    GROUP BY SessionGuid, ModuleId;

    SELECT DATE(MIN(Started)), DATE(MAX(Stopped)) FROM TempApps INTO @startday, @stopday;
    IF NOT @startday IS NULL THEN
        SET @processday = @startday;
        REPEAT
            SET @mintime = CONVERT(@processday, DATETIME);
            SET @maxtime = CONVERT(DATE_ADD(@processday, INTERVAL 1 DAY), DATETIME);

            INSERT INTO ApplicationUsage(UserId, EnvironmentId, ModuleId, Date, Duration)
                SELECT s.UserId, svc.EnvironmentId AS EnvironmentId, p.ModuleId, @processday, SUM(datetimeDuration(f.Started, f.Stopped, @mintime, @maxtime)) AS FocusDuration FROM (Focus f
                LEFT OUTER JOIN Window w ON f.WindowGuid=w.Guid
                LEFT OUTER JOIN Process p ON w.ProcessGuid=p.Guid)
                LEFT OUTER JOIN Module m ON p.ModuleId=m.Id
                LEFT OUTER JOIN Path pth ON m.PathHash=pth.Hash
                LEFT OUTER JOIN TempApps ta ON (p.SessionGuid=ta.SessionGuid AND IFNULL(p.ModuleId, 0)=ta.ModuleId)
                LEFT OUTER JOIN Session s ON p.SessionGuid=s.Guid
                LEFT OUTER JOIN Service svc ON p.ServiceGuid=svc.Guid
                WHERE (NOT ta.SessionGuid IS NULL) AND (NOT datetimeDuration(f.Started, f.Stopped, @mintime, @maxtime) IS NULL)
                GROUP BY UserId, EnvironmentId, ModuleId
            ON DUPLICATE KEY UPDATE Duration=VALUES(Duration);

            INSERT INTO WebSiteUsage(UserId, EnvironmentId, SiteHash, Date, Duration)
                SELECT s.UserId, svc.EnvironmentId AS EnvironmentId, u.SiteHash, @processday,
                    SUM(datetimeDuration(wi.Started, wi.Stopped, @mintime, @maxtime)) AS SiteDuration
                FROM (WebInfo wi
                LEFT OUTER JOIN Url u ON wi.UrlHash=u.Hash
                LEFT OUTER JOIN Window w ON wi.WindowGuid=w.Guid
                LEFT OUTER JOIN Process p ON w.ProcessGuid=p.Guid)
                LEFT OUTER JOIN Module m ON p.ModuleId=m.Id
                LEFT OUTER JOIN Path pth ON m.PathHash=pth.Hash
                LEFT OUTER JOIN TempApps ta ON (p.SessionGuid=ta.SessionGuid AND IFNULL(p.ModuleId, 0)=ta.ModuleId)
                LEFT OUTER JOIN Session s ON p.SessionGuid=s.Guid
                LEFT OUTER JOIN Service svc ON p.ServiceGuid=svc.Guid
                WHERE (NOT ta.SessionGuid IS NULL) AND (NOT datetimeDuration(wi.Started, wi.Stopped, @mintime, @maxtime) IS NULL)
                GROUP BY UserId, EnvironmentId, SiteHash
            ON DUPLICATE KEY UPDATE Duration=VALUES(Duration);
            
            SET @processday = DATE_ADD(@processday, INTERVAL 1 DAY);
        UNTIL @processday > @stopday
        END REPEAT;
    END IF;
    
    UPDATE Process p LEFT OUTER JOIN TempApps ta ON (p.SessionGuid=ta.SessionGuid AND IFNULL(p.ModuleId, 0)=ta.ModuleId)
    SET Modified=0
    WHERE NOT ta.ModuleId IS NULL;
    
    COMMIT;
END$$

--
-- Functions
--
CREATE FUNCTION `datetimeDuration` (`start1` DATETIME, `stop1` DATETIME, `start2` DATETIME, `stop2` DATETIME) RETURNS INT(11) NO SQL
BEGIN
	DECLARE start DATETIME;
	DECLARE end DATETIME;
    
    SET @start := datetimeMax(start1, start2);
    SET @end := datetimeMin(stop1, stop2);
    
	IF @start <= @end THEN
    	RETURN TIMESTAMPDIFF(SECOND, @start, @end);
    END IF;

    RETURN NULL;
END$$

CREATE FUNCTION `datetimeMax` (`first` DATETIME, `second` DATETIME) RETURNS DATETIME NO SQL
BEGIN
	IF first > second THEN
    	RETURN first;
    END IF;
    
    RETURN second;
END$$

CREATE FUNCTION `datetimeMin` (`first` DATETIME, `second` DATETIME) RETURNS DATETIME NO SQL
BEGIN
	IF first < second THEN
    	RETURN first;
    END IF;
    
    RETURN second;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `AccountUser`
--

CREATE TABLE `AccountUser` (
  `Id` int(11) NOT NULL,
  `AccountId` int(11) NOT NULL,
  `DateRangeId` tinyint(4) NOT NULL DEFAULT 0,
  `UserId` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `AccountUser`
--

INSERT INTO `AccountUser` (`Id`, `AccountId`, `DateRangeId`, `UserId`) VALUES
(1, 1, 1, 3);

-- --------------------------------------------------------

--
-- Table structure for table `Activation`
--

CREATE TABLE `Activation` (
  `Guid` binary(16) NOT NULL,
  `SubscriptionGuid` binary(16) NOT NULL,
  `AccountId` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Activation`
--

INSERT INTO `Activation` (`Guid`, `SubscriptionGuid`, `AccountId`) VALUES
(0x0cd9421204f6489e83296002334b0b32, 0xd716e475f68511e88b94cef76c35c748, 1),
(0x3db2d5d875ee40c09c336aa1d1758ef1, 0xd716e475f68511e88b94cef76c35c748, 1),
(0x7195ab7e95f84975b253cdb896e3f173, 0xd716e475f68511e88b94cef76c35c748, 1);

-- --------------------------------------------------------

--
-- Table structure for table `ApplicationEvent`
--

CREATE TABLE `ApplicationEvent` (
  `Guid` binary(16) NOT NULL,
  `EventId` int(11) NOT NULL,
  `Timestamp` int(11) NOT NULL,
  `SessionId` int(11) DEFAULT NULL,
  `Additional` int(11) DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

-- --------------------------------------------------------

--
-- Table structure for table `ApplicationUsage`
--

CREATE TABLE `ApplicationUsage` (
  `UserId` int(11) NOT NULL,
  `EnvironmentId` int(11) NOT NULL,
  `ModuleId` int(11) NOT NULL,
  `Date` date NOT NULL,
  `Duration` int(11) NOT NULL COMMENT 'in seconds'
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `ApplicationUsage`
--

INSERT INTO `ApplicationUsage` (`UserId`, `EnvironmentId`, `ModuleId`, `Date`, `Duration`) VALUES
(1, 1, 1, '2020-10-08', 5155),
(1, 1, 2, '2020-10-08', 2),
(1, 1, 3, '2020-10-08', 3),
(1, 1, 5, '2020-10-08', 1713),
(1, 1, 4, '2020-10-08', 1545),
(1, 1, 6, '2020-10-08', 7834),
(1, 1, 6, '2020-10-09', 34655),
(1, 1, 7, '2020-10-09', 10),
(1, 1, 4, '2020-10-09', 1316),
(1, 1, 8, '2020-10-09', 4),
(1, 1, 9, '2020-10-09', 5),
(1, 1, 10, '2020-10-09', 17),
(1, 1, 11, '2020-10-09', 47429),
(1, 1, 12, '2020-10-09', 18),
(1, 1, 2, '2020-10-09', 204),
(1, 1, 13, '2020-10-09', 20),
(1, 1, 14, '2020-10-09', 2225),
(1, 1, 3, '2020-10-09', 7),
(1, 1, 15, '2020-10-09', 200),
(1, 1, 5, '2020-10-09', 46),
(1, 1, 16, '2020-10-09', 241),
(1, 1, 17, '2020-10-09', 3),
(1, 1, 2, '2020-10-10', 11394),
(1, 1, 3, '2020-10-10', 4),
(1, 1, 11, '2020-10-10', 60993),
(1, 1, 12, '2020-10-10', 43),
(1, 1, 15, '2020-10-10', 1394),
(1, 1, 16, '2020-10-10', 26),
(1, 1, 14, '2020-10-10', 7),
(1, 1, 18, '2020-10-10', 12539),
(1, 1, 2, '2020-10-11', 62009),
(1, 1, 11, '2020-10-11', 24374),
(1, 1, 15, '2020-10-11', 14),
(1, 1, 4, '2020-10-11', 3),
(1, 1, 2, '2020-10-12', 40),
(1, 1, 3, '2020-10-12', 3),
(1, 1, 5, '2020-10-12', 634),
(1, 1, 7, '2020-10-12', 4),
(1, 1, 11, '2020-10-12', 65333),
(1, 1, 16, '2020-10-12', 12),
(1, 1, 19, '2020-10-12', 23),
(2, 2, 2, '2020-10-12', 6),
(2, 2, 11, '2020-10-12', 18685),
(2, 2, 16, '2020-10-12', 8),
(2, 2, 11, '2020-10-13', 81618),
(2, 2, 16, '2020-10-13', 4782),
(2, 2, 11, '2020-10-14', 33012),
(3, 4, 20, '2021-01-15', 21),
(3, 4, 21, '2021-01-15', 1),
(3, 4, 22, '2021-01-15', 266),
(3, 4, 23, '2021-01-15', 12),
(3, 4, 24, '2021-01-15', 6),
(3, 5, 4, '2021-01-15', 2259),
(3, 5, 20, '2021-01-15', 3066),
(3, 5, 21, '2021-01-15', 3),
(3, 5, 23, '2021-01-15', 4),
(3, 5, 24, '2021-01-15', 6),
(3, 5, 25, '2021-01-15', 1),
(3, 5, 22, '2021-01-15', 3),
(3, 5, 26, '2021-01-15', 1540);

-- --------------------------------------------------------

--
-- Table structure for table `Architecture`
--

CREATE TABLE `Architecture` (
  `Id` int(11) NOT NULL,
  `Name` varchar(10) CHARACTER SET ascii NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Architecture`
--

INSERT INTO `Architecture` (`Id`, `Name`) VALUES
(1, 'x86'),
(2, 'itanium'),
(3, 'x64'),
(4, 'arm64');

-- --------------------------------------------------------

--
-- Table structure for table `Caption`
--

CREATE TABLE `Caption` (
  `Hash` binary(20) NOT NULL,
  `Text` varchar(250) CHARACTER SET utf8 NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Caption`
--

INSERT INTO `Caption` (`Hash`, `Text`) VALUES
(0xda39a3ee5e6b4b0d3255bfef95601890afd80709, ''),
(0xbce06414177f72ab70e6387b6af9f8ceef0d6049, 'Search'),
(0xc234a876817076973c4a1d48801cc0c69056a97a, 'Untitled - Notepad'),
(0xc68313d5b8d498cba66410a8aa59956d7cd9a270, 'New tab - Personal - Microsoft​ Edge'),
(0x77e5cf5b13505580b5c66733614541641d71d665, 'https://www.echo24.cz - Personal - Microsoft​ Edge'),
(0x505d820a541ba6c81497c382f64d3b482ad562e9, 'Echo24.cz - Názorový deník - Personal - Microsoft​ Edge'),
(0x9824c263d156a1d4242022da738dc2869ca7bcc1, 'Avast | Bezplatný antivirus a VPN | 100 % zdarma a intuitivní and 1 more page - Personal - Microsoft​ Edge'),
(0xce4f37dc981816f68669d0f7923330f58366b9c0, 'NCR Global – Digital Banking, Enterprise POS Systems, Complete Payment Solutions and 2 more pages - Personal - Microsoft​ Edge'),
(0xfc07b705c1b41c0ccd38dd3e2cd1363882204fc0, 'Avast | Bezplatný antivirus a VPN | 100 % zdarma a intuitivní and 2 more pages - Personal - Microsoft​ Edge'),
(0xc80dc21f8a06d126f16735bc0309eff13de72e9c, 'bonprix: E-shop s módními oděvy a zbožím do bytu and 3 more pages - Personal - Microsoft​ Edge'),
(0xa6b265131097344a6396e3b389041d5a428b0c6b, 'Módní, rozmanité dámské oblečení a super ceny u bonprix and 3 more pages - Personal - Microsoft​ Edge'),
(0x894ce5714c59affa15e734b22c55b2d9c078e978, 'Rozmanité dámské prádlo koupíte online u bonprix and 3 more pages - Personal - Microsoft​ Edge'),
(0xe4795f2abdf48c752bad6f9aee576e4bf04379ff, 'Rozmanité dámské prádlo koupíte online u bonprix and 4 more pages - Personal - Microsoft​ Edge'),
(0x2d9437b7b05d570995ca783f629bb064e1120554, 'Oblíbený kousek pro dobrý pocit: podprsenka s dvouvrstvými košíčky - růžová, Koš. E and 4 more pages - Personal - Microsoft​ Edge'),
(0x30d3d479ada60b285e9f67693340da75d3074380, 'Window Dialog'),
(0x861d556d11407f728c2a1fdd71238fcbc92be417, 'Google Chrome Installer'),
(0xa36890402c9aadaa656cdc2333870781ddd88210, 'Untitled - Google Chrome'),
(0xe7b39d044b44da5a01767e01180198049f9a69c0, 'Jump List for Google Chrome'),
(0x1fb215f0546e863d608633a06d99e9ee2625bd3b, 'Dámské kalhotky v široké nabídce v e-shopu bonprix and 4 more pages - Personal - Microsoft​ Edge'),
(0x75f02956d6a9962369dde7f96d8577b06fa26b15, 'Dámské kalhotky v široké nabídce v e-shopu bonprix and 5 more pages - Personal - Microsoft​ Edge'),
(0x1c8c7ee7f28c4e7375746f1926cf88c379d193eb, 'Kalhotky String béžovo-modro-světle šedý melír-růžová - bpc bonprix collection koupit online - bonprix.cz and 5 more pages - Personal - Microsoft​ Edge'),
(0xdb32891b40bcccf633850190dd3569b85bf32f78, 'String Microtouch (4 ks v balení) černá - Žena - bonprix.cz and 5 more pages - Personal - Microsoft​ Edge'),
(0xa554bb4e85e4cab9d8bf728cf35eece147d5d818, 'Dámské kalhotky v široké nabídce v e-shopu bonprix and 6 more pages - Personal - Microsoft​ Edge'),
(0x08f09000fc79fc3cade9e8d9a9c1f862af218c89, 'String Microtouch (4 ks v balení) černá - Žena - bonprix.cz and 6 more pages - Personal - Microsoft​ Edge'),
(0x19661d3d7246094fad4d2cb1006c36acb0a395a2, 'google chrome download - Bing and 7 more pages - Personal - Microsoft​ Edge'),
(0xfd36563d4d78f2309bc7fd78abb0c9e92c7dfa87, 'google chrome download - Bing and 8 more pages - Personal - Microsoft​ Edge'),
(0xfb370fef131e283e50aee89ce838f1a3f52ada2d, 'Google Chrome - Download the Fast, Secure Browser from Google and 8 more pages - Personal - Microsoft​ Edge'),
(0x2011419d15fad0104eb852d1704f8680734d3b34, 'Google Chrome Web Browser and 8 more pages - Personal - Microsoft​ Edge'),
(0xda59ccfd725b3fcba214a7e97c79133ec0cf4372, 'Welcome to Chrome - Google Chrome'),
(0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, 'Přihlášení – účty Google - Google Chrome'),
(0x28e9ff99b79848e74e4815793237a97a371058c9, 'Nejlepší místo pro vaše amatérské erotické fotky a videa | Amateri.com - Google Chrome'),
(0x679cc31f316e6574b693b95998937698fb146a50, 'Muži v dámském | Amateri.com - Google Chrome'),
(0x7151149b5016195ab136ffb2fdb314529ac0f987, 'Free Shemale and Tranny Porno Videos - Trending - Page 1 - Google Chrome'),
(0xec48c72cfab7a8541c9eb95fdd805fd705a47ef6, 'dolce trans viene sodomizzato neroizzato da cazzone ner - aShemaletube.com - Google Chrome'),
(0x800e007bdcdf6bcdbcf0a14d97181b53491b9676, 'Echo24.cz - Názorový deník - Google Chrome'),
(0xb0c8266929fcf2e54ba58bb1e7dc2becea4d6a1c, 'Facebook - Log In or Sign Up - Google Chrome'),
(0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, 'Facebook - Google Chrome'),
(0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, 'Konverzace | Amateri.com - Google Chrome'),
(0x84a0ae1279ad6744cda5c78f82cf226605cf9ea5, 'Firefox Installer'),
(0x239604f66a8526b306cc96ecac6077a748a52527, 'Mozilla Firefox'),
(0x78b173dd219579d527deeecff1f4ebb800eda4f3, 'firefox download - Bing and 7 more pages - Personal - Microsoft​ Edge'),
(0x9f20adfe656dd78aa65ec1a6679a36ec11988712, 'Download Firefox Browser — Fast, Private & Free — from Mozilla and 7 more pages - Personal - Microsoft​ Edge'),
(0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, 'Erotický video chat | Amateri.com - Google Chrome'),
(0x3f02302b001502588c9831a9478c0e48754b729c, 'Welcome to Firefox - Mozilla Firefox'),
(0x20a353adce014b6d21bfe64f1f556bef4f4f720a, 'MOBILedit - Mozilla Firefox'),
(0x29bbfbcabd5e12667dc2e679059ac2c1a6f8ebb8, 'Downloads — MOBILedit - Mozilla Firefox'),
(0xdaeb2e389c34e0f1e4a78ce8558241ead7cd2d05, 'Newsletter — MOBILedit - Mozilla Firefox'),
(0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, 'Firefox Privacy Notice — Mozilla - Mozilla Firefox'),
(0x1fd53f709a7a1063dfa2e54546161c24eb251265, 'Neznámá stránka - ActivityMon Account - Mozilla Firefox'),
(0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, 'Přihlášení - ActivityMon Account - Mozilla Firefox'),
(0xa79af387f53f3ed01df59ee0c0212f9e022785dc, 'Souhrn - ActivityMon Account - Mozilla Firefox'),
(0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, 'Aktivity - ActivityMon Account - Mozilla Firefox'),
(0x4b55c22fe5cbd069a3b933084a56513486ad9673, 'www.ashemaletube.com wants to'),
(0x81bbbc301bce2f943e5cc078e4f5a34157c03e3e, 'Daddy and his tranny teen - aShemaletube.com - Google Chrome'),
(0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, 'Roman Švihálek | Facebook - Google Chrome'),
(0x55df76ba66ab5de986882c285a7b9d19c5362cf4, '(1) Roman Švihálek | Facebook - Google Chrome'),
(0xddede7651fdee65b544419b5e1e67b102e17ab5a, '(2) Roman Švihálek | Facebook - Google Chrome'),
(0x6c330cad1a835512dd351b632a60687f35da22b6, '(1) Facebook - Google Chrome'),
(0x17ae0235f7199309dd1e8381b487286626e1ac55, 'Sreality.cz • reality a nemovitosti z celé ČR - Google Chrome'),
(0xd902dbce8fda876632989581704140fd32ae771f, 'Sreality.cz - Google Chrome'),
(0xc7f73bb54d928922c3838bb789ee9fb8a5b1eb37, 'Settings'),
(0xdcd228e0439a0d12dfcc2dadafa020a6c1243121, 'Byty na prodej Třebíč • Sreality.cz - Google Chrome'),
(0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, 'restaurace na paloucku - Hledat Googlem - Google Chrome'),
(0x6b073c282b690040313d33d30d48d88ac72ba617, 'Na Paloučku - Google Chrome'),
(0x4af14aa37d964317c7c1cc7aa6a97e43ea16e909, 'Fotogalerie | Na Paloučku - Google Chrome'),
(0x25e6862f03e947e62feccc08da8f82e1672df77b, 'Volume Control'),
(0x9e774ec7821954304b14d55b57cda21fb7ad82a3, 'Microsoft Store'),
(0x85dfa32c97d8618d1bea083609e2c8a29845abe5, 'Account'),
(0x68074b808a6b4cb6bfdef8565357226035058dd9, 'Messenger'),
(0xf90905a5a596c7e61ccf4398d40a07135503a74d, 'Untitled - Personal - Microsoft​ Edge'),
(0x739b09597a7a3ff5aad2af89822a3d779a017de7, 'Free Shemale and Tranny Porno Videos - Trending - Page 2 - Google Chrome'),
(0x6938c5a389924afa78a99feb2c66b06fb38e01f6, 'blonde ts girl ride cock - aShemaletube.com - Google Chrome'),
(0x9de93338bbc7f9946ddb32e77c3d86ff031032b1, 'Untitled and 7 more pages - Personal - Microsoft​ Edge'),
(0x9303b20bd0d18e210a3afa734994a21ac590192e, 'Log into Facebook | Facebook and 7 more pages - Personal - Microsoft​ Edge'),
(0xeed59ec2be6b5076c31bdaf50e511ae15753ed88, 'Log into Facebook | Facebook - Personal - Microsoft​ Edge'),
(0xc51e4bf89a42f64f9a67322681d4ae0910a03b88, 'Messenger - Personal - Microsoft​ Edge'),
(0x2ae5659dd396946b91853fae6631e185630c174d, 'IvankaB | Amateri.com - Google Chrome'),
(0x75ff3858195421055184b8b9ddc37c57ac2fe8be, 'Jiří Ovčáček | Facebook - Google Chrome'),
(0x5f210081fee729ca1c28154c6d4cdb1f8eb4bb85, 'All products... — MOBILedit - Mozilla Firefox'),
(0x1ac81b22cba5be41cc6fb5c4a807b47a12968259, 'New Tab - Google Chrome'),
(0x31cbd8b567af4b77be5bca064f1f84f96a2233bb, 'Bitdefender - Global Leader in Cybersecurity Software - Google Chrome'),
(0xda93edccee355fc37299b8a267b8aa21314028a3, 'Action center'),
(0x5bf71dfac95341ed0114990c5f2d896054a9caa1, 'Seznam Slovník - Google Chrome'),
(0x16b6e0c696afc500fe76af1de5165a0563e80afc, 'Calculator'),
(0x846f71a6255ae136ca2f641ff62e7aa130ddf685, 'obrat překlad z češtiny do angličtiny – Seznam Slovník - Google Chrome'),
(0xb85e80f6cff795e3934b9d0029ce7a6d157798d6, '(1) Jana Špátová | Facebook - Google Chrome'),
(0x67e98a1915705659c7b60b19945eb12792ccae85, '(2) Jana Špátová | Facebook - Google Chrome'),
(0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '(2) Facebook - Google Chrome'),
(0xec87c708e417a7ab497bba725861cc2c4fcd174d, 'https://l.facebook.com/l.php?u=https%3A%2F%2Fwww.respekt.cz%2Fkomentare%2Fmilos-zeman-je-cynik%3Ffbclid%3DIwAR04I8Xd-w6b9TV1-2DlQk89hRUkgNGrhKU3bxOUwtXu7vj0JcgI2zcMxGc&h=AT1_i5ZPLCLwIj_2MIBFIzFe34czzJB4siwcOrHqlMTbGwONWPQWGJ7Udkqbcn9aBnPCSlpRVwH5tz8c'),
(0xf72002a607144f18a043412804396baf169afd97, 'Miloš Zeman je cynik • RESPEKT - Google Chrome'),
(0xc8f6ea861693f42d7a57c556056d8334c11bb330, 'Watch | Facebook - Google Chrome'),
(0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '(3) Facebook - Google Chrome'),
(0xce6b8fa4c419acca3d0138c7e160ac1b0aa1f972, 'Pár koupí opuštěnou věž a přemění ji na speciální prázdninový dům | Chalupáři-Zahrádkáři - Personal - Microsoft​ Edge'),
(0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac, 'Save As'),
(0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3, 'Open'),
(0xe5a207dfc32e490035e3aee87d1000068d879bfc, 'Nestrašte a nevyhrožujte, vzkazuje exprezident Klaus Babišovi s Prymulou - Echo24.cz - Google Chrome'),
(0xf7d7cd95ce2b73a93a70f501ab760ce4ed40242a, 'Dámská nadměrná obuv | Podměrná obuv dámská | Pánská nadměrná obuv | Andypola.cz - Google Chrome'),
(0x204f2ba6e36bc6bd81fb9737c1d9d3d6ddbcb4a0, 'Kožené lodičky, otevřená špička a pata. Krémové. - Dámská obuv, Nadměrná obuv, Dámská obuv, Podměrná obuv, Dámská obuv, Kožená edice, Dámská obuv, Lodičky, podpatky, klínky, Jaro/Léto 2020, Lodičky, Podpatky - Andypola.cz - Google Chrome'),
(0x9a742d8857c5031f5165ede9ff6347372d98fd69, 'Dámská nadměrná obuv | Andypola.cz - Google Chrome'),
(0xc193036cb48b8e2b79de9637dec5951a780ceb32, 'trasované páskové sandály, podpatek. Béové. - Dámská obuv, Nejen pro nevěsty, NOVÁ KOLEKCE, Lodičky, podpatky, Dámská obuv, Společenské a párty, Dámská obuv, Podměrná obuv, Dámská obuv, Nadměrná obuv, Dámská obuv, Lodičky, podpatky, klínky - Andypo'),
(0x2d68456c4e7b35b44bc0edc0548c45313c6469ce, 'Kožené elegantní lodičky černé. - NOVÁ KOLEKCE, Lodičky, podpatky, NOVÁ KOLEKCE, Kožená edice, Dámská obuv, Nadměrná obuv, Dámská obuv, Podměrná obuv, Dámská obuv, Kožená edice, Dámská obuv, Lodičky, podpatky, klínky - Andypola.cz - Google Chrome'),
(0x8756d53935cc3db2e38e381d0a199cd9095f6656, 'Kožené elegantní lodičky červené. - NOVÁ KOLEKCE, Lodičky, podpatky, NOVÁ KOLEKCE, Kožená edice, Dámská obuv, Nadměrná obuv, Dámská obuv, Podměrná obuv, Dámská obuv, Kožená edice, Dámská obuv, Lodičky, podpatky, klínky - Andypola.cz - Google Chrome'),
(0x5ae18a951a24f2172e8c0a6f778d4e13a11ebac9, 'Vysoké kozačky mušketýrky. Šedý semiš. - NOVÁ KOLEKCE, Kozačky, polokozačky, Dámská obuv, Nadměrná obuv, Dámská obuv, Podměrná obuv, Dámská obuv, Kozačky, kotníčková obuv - Andypola.cz - Google Chrome'),
(0xf2a9ddd3950d3e36ee515c6d925b8feef52d62f7, 'Vysoké lodičky. Vzorek hadí kůže. Černé. - Dámská obuv, Nadměrná obuv, Dámská obuv, Podměrná obuv, Dámská obuv, Lodičky, podpatky, klínky, NOVÁ KOLEKCE, Lodičky, podpatky - Andypola.cz - Google Chrome'),
(0x3708503c7482a457e0890c79ea974f5f55e42998, 'Task Switching'),
(0x1c3031b50936ddea1625624eea3cf46536e4c6ff, 'Lodičky T-bar s ozdobou na špičce. Stříbrné. - AW 2018, Dámská obuv Podzim Zima 2018, Dámská obuv, Nejen pro nevěsty, Dámská obuv, Společenské a párty, Dámská obuv, Lodičky, podpatky, klínky, Dámská obuv, Sandály, pantofle, Dámská obuv, Nadměrná obuv'),
(0x2cfa032f5bd0cb44b3c55895cfa2162f3554c487, 'Semišové pantofle mules. Černá. - Dámská obuv, Nadměrná obuv, Dámská obuv, Podměrná obuv, Dámská obuv, Lodičky, podpatky, klínky, Dámská obuv, Sandály, pantofle, Jaro/Léto 2020, Sandály, Pantofle, Jaro/Léto 2020, Lodičky, Podpatky, SLEVY % - Andypola'),
(0x89229b7604786ba9f8acc57ef634a28d9f9fb9a0, 'Semišové vysoké lodičky, černá špička. Červené. - Zimní kolekce , Dámská kolekce PODZIM/ZIMA, Dámská obuv, Nadměrná obuv, Dámská obuv, Lodičky, podpatky, klínky, Dámská obuv, Podměrná obuv, VÝPRODEJ, Lodičky, podpatek, SLEVY % - Andypola.cz - Google '),
(0x809d4e46e51cd2ed44fc65263e1f7a219173b12a, 'Vysoké semišové kozačky na podpatku. Tmavě béžové, popelavé. - Zimní kolekce , Dámská kolekce PODZIM/ZIMA, Dámská obuv, Nadměrná obuv, Dámská obuv, Kozačky, kotníčková obuv - Andypola.cz - Google Chrome'),
(0x4500095b0bbbe188a8d1c7fed8325b596074fe82, 'Přiznání číšníků a servírek | Facebook - Google Chrome'),
(0xdd3b939901c4b80540a6a9e9cfd45c4071ea6a40, 'Hana Trnovcová | Facebook - Google Chrome'),
(0xb2f186cf6b65c8a585176207b0ddcab904836f5c, 'MatureCD | Amateri.com - Google Chrome'),
(0x094c5683453d489dfa48b4c38c5adc0b1333d63f, 'ilovechick | Amateri.com - Google Chrome'),
(0x9f4f8d5a5f97d4104b023f9715a3d32ac0ef7360, 'https://l.facebook.com/l.php?u=https%3A%2F%2Fwww.botovo.cz%2Fpancuchy-enrika-100den.html%3Futm_source%3Dfacebook.com%26utm_medium%3Dcpc%26utm_campaign%3Ddpa%2520-%25202%2520fotky%2520-%2520oktober%25202020%26utm_content%3Dcarousel%2520-%2520vas%2520s'),
(0xcae3d58f4d33546921d2bcc4338944ee1b8c5609, 'Pančuchy Enrika 100DEN | Botovo.cz - Google Chrome'),
(0x934c3707686055a00809e88af9c94a5dc9f3645d, 'ActivityMon'),
(0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, 'Hanula Freedome | Facebook - Google Chrome'),
(0xc1d46162de8e07641179e457b4e3bc64815c8424, 'Menu | Na Paloučku - Google Chrome'),
(0x41d79c5c1bbdd3978d66905af694198b0204d4de, 'Nápojový lístek | Na Paloučku - Google Chrome'),
(0x7832ad2ee58c8dbe383853076bb6afcbe05da258, 'Milan Bendl | Facebook - Google Chrome'),
(0x40710c5718544ea5a8a297c438d601b63751f0b4, 'Kerndlova Anna | Facebook - Google Chrome'),
(0x6fca74ef6f6b478b8368f186d2b2b58ac25540d0, 'TSStefany | Amateri.com - Google Chrome'),
(0xf0851ef06fe989d119764bd59a8f46cd5ae82d31, 'Kateřina Šrámková | Facebook - Google Chrome'),
(0x6e9f7ee4878e9704ab6025d5c98ae5c92e91113f, 'Tereza Šrámková | Facebook - Google Chrome'),
(0xa75c5428bb669e75c343bac6e99349f838bb27a5, 'asdwq | Amateri.com - Google Chrome'),
(0xe20637e88e3113d9583df12d39132f833c3ff377, 'AsilaQueer | Amateri.com - Google Chrome'),
(0xfd524e75bd08b6591f035f018a6f1ccfd021f852, 'Restaurace Na Paloučku | Facebook - Google Chrome'),
(0x6582643ad334a3497ed054f8ad93583734cb04dd, 'Uložená videa | Facebook - Google Chrome'),
(0xe58732d8de88c6e99fbd2db2cf4b15a4bb23df10, '(4) Facebook - Google Chrome'),
(0xe931cb5b030b0b23b76dc4c2cda72c59d8286727, 'Networks'),
(0x5cbd584046863bc7b753e57e8681a98a87f36f0f, 'Services'),
(0x3bf0f4bc7abb208090f83abfb12dbe406a976093, 'Task Manager'),
(0x700869dc5e37deb64f3dc9bf4596ad870260953e, 'File Explorer'),
(0xbc0792d8dc81e8aa30b987246a5ce97c40cd6833, 'System'),
(0x9b36bb572313d09c828142f3e5fd6c5d647f6da1, 'System Properties'),
(0xfd701b814e2f2bc7e9d28c51a98bc061e7d100e8, 'Join a Domain or Workgroup'),
(0xec09ef5518870dc1c12ab00f949d224b7a329397, 'Computer Name/Domain Changes'),
(0xe86d6956c2fad54938e3bc8f2087e0ec793c9ed8, 'Microsoft Windows'),
(0xcfe408fc59930130662794382e042171d3b3f1f4, 'Mix | Amateri.com - Google Chrome'),
(0xe3c4dd70f640b52e0379973ab035f49f63537e0a, 'https://l.facebook.com/l.php?u=https%3A%2F%2Fwww.czc.cz%2Fhuawei-watch-gt-2-pro-nebula-gray%2F297503%2Fprodukt%3Futm_source%3Dfacebook%26utm_medium%3Dcpc%26utm_campaign%3Dhuawei-watch-gt-2-pro-09-2020-zajmy-nf%26fbclid%3DIwAR1jTLqlxKxFD7OXdLE9ZcsqMO0'),
(0x0a52308cc9a68b2fcfaf6fdb3553507f84446cdc, 'Dari Licea Olivera | Facebook - Google Chrome'),
(0x5ad76e5ffade2083650ab49c4fd3126889c0aa79, 'Connection is secure'),
(0x656e3904a5d02c0b363627b055e8e5098ad508bb, 'Free Shemale and Tranny Porno Videos - Trending - Page 3 - Google Chrome'),
(0xb8588f79948d823b7b920bae8fd08972c66818e3, 'triolinkaTS | Amateri.com - Google Chrome'),
(0x4378a3ca52330a7e574ac7d98add6f6701146ff0, 'blade23 | Amateri.com - Google Chrome'),
(0xac586926061f4f1ee93e213c2a7106ef1cf8b452, 'Baleríny - Nadměrná obuv | Nazouváky | Andypola.cz - Google Chrome'),
(0x83a4fc81db1c6358822593bc9efab0d643f79e81, 'Baleríny - Nadměrná obuv | Nazouváky | Andypola.cz Stránka-6 Pořadí-orden - Google Chrome'),
(0xabdc4a088ed73471a4764b86e0b72af5eff43a26, 'anyone know her name? - aShemaletube.com - Google Chrome'),
(0x9cfea576aefe001d2d89a3b9a59c6dc7dbc9f7b0, 'https://l.facebook.com/l.php?u=https%3A%2F%2Fwww.idnes.cz%2Fzpravy%2Fmediahub%2Fmartin-reznicek-udalosti-komentare.A201013_085418_mediahub_jpl%3Ffbclid%3DIwAR1cpCztjwNbb2jP1Wk0n-GEPztFU9JR0jt6SWSpHI8XCCWQVAk6wi0O7-w&h=AT1pf2fHTe1UmnWEjcsztc1qVenb_Yoh'),
(0xab0dcef4eff63aeb202f3beb61f7688817699c2a, 'Pentagon má v šuplíku plán, česká vláda nic. Řezníček se opřel do Zaorálka - iDNES.cz - Google Chrome'),
(0xd262e12b6dee4ddba7db1fc338a03afc4fd6c491, 'https://l.facebook.com/l.php?u=https%3A%2F%2Fwww.reflex.cz%2Fclanek%2Fkomentare%2F103394%2Fdelame-maximum-pro-to-aby-zemrelo-1000-mrtvych-babisova-husakovstina-odhalila-premierovu-bezradnost.html%3Ffbclid%3DIwAR2iymbfC33a6EAdwC8kG9kBaZIIZuH13K1DOf8GP'),
(0x7e5d8c25cae4c7a01fa67cd5bb06916bc2de2253, 'Děláme maximum pro to, aby zemřelo 1000 mrtvých. Babišova husákovština odhalila premiérovu bezradnost | Reflex.cz - Google Chrome'),
(0xf5f48ff4ae3dadfb363f24bff4bf111e39c005df, 'Daniela Augustinová | Facebook - Google Chrome'),
(0x27eafa1071fcc6fdc1c4ec2b84128eb13db7b9dd, 'Cimrmanovské hlášky | Facebook - Google Chrome'),
(0x119a000f8261c4afcc4e6285f893a6f0a2c4f365, 'osforensics - Hledat Googlem - Google Chrome'),
(0xccf469608f4284ee8dd4bfe5c428b10bf48961fb, 'dvtv pohlreich - Hledat Googlem - Google Chrome'),
(0xd8fbd2ab47972ed3545d07c8c82ca91825576945, 'Pohlreich: Možná skončím, na situaci ve státě jsem rezignoval, okýnka byznys nespasí - Aktuálně.cz - Google Chrome'),
(0xdcf31c26f6b25c6a47f5240d9cc7bc6db8081e32, 'https://l.facebook.com/l.php?u=https%3A%2F%2Fwww.seznamzpravy.cz%2Fclanek%2Fprymula-zavrel-republiku-zemanovi-se-chysta-vyjimka-pro-jeho-slavnost-123940%3Ffbclid%3DIwAR3ZAbOsbBv8JLJr_jgYZWFoXREs2ZzzP8laK6_4wu3FNqHBHdbaXY2zN9M%23utm_source%3Dfacebook%'),
(0x82e5eb4784176be79b1677bc7869a9a31c359605, 'Babiš a Hamáček jedou prezidentovi rozmluvit jeho slavnost, Hrad žádá výjimku - Seznam Zprávy - Google Chrome'),
(0x1099b8ab782de16da3fb792b0d89b119d20107d9, 'innova stoma - Hledat Googlem - Google Chrome'),
(0x436ef1f445e23fa7718d1fde9166715837738b3e, 'Zubař Praha | Innova Stoma - Google Chrome'),
(0xf2c4f95791b8c18f234cb3583930b65b9e574a81, 'Spolek přátel podivuhodných profilů | Facebook - Google Chrome'),
(0x9f35c91c81ab205d6e16291c131ee0926267e7d8, 'ABAP Developer | CoolJobs - Google Chrome'),
(0x8535673745bdcc0ec99a3e445134faa149d5a693, 'Jan Kuchar | Facebook - Google Chrome'),
(0x679b712ebe3683c19c6120f8863bc957d359b65c, 'Karolina Kunclova - Google Chrome'),
(0x6c9de158d75edd363b3a135f31157d88d1bddd90, 'Karolina Kunclova | Facebook - Google Chrome'),
(0xc08d70c870d2ab4f85a529a64aa96b624a632a4d, 'Shemale AC – Premium Transsexual Porn Streaming NOW - Google Chrome'),
(0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, 'Karel píše! - Google Chrome'),
(0x390ada858a44a78fd4686e3d0ad0174d32ac39f0, 'Katka Paleckova | Facebook - Google Chrome'),
(0x43135be03f9377f6cc19a20a496d387d831cf0bc, 'roman paukner - Hledat Googlem - Google Chrome'),
(0x5117c4893555902e958a1f0283b32b2fbfea0c55, 'roman paukner – Vyhledávání Google - Google Chrome'),
(0xfd6c3ebf7befca9f8208f86c76e4d4180303745c, 'Install'),
(0xa8b54e27fa2fc066b9966aec17674105e91b5c83, 'New notification'),
(0xe45b0d851ef773141d62688300d7eef70b835628, 'Windows Security'),
(0x3f53c0c37c8bac3f42aea7ae88964453d55fa3ef, 'rodicovska-kontrola.cz Průvodce Instalací'),
(0x8bab4a28897ba36e90981fcea3873bddae54d39f, 'Windows Shell Experience Host'),
(0x16c7c95dec4da617735b7aff765457fd261a7da7, 'svchost.log - Notepad'),
(0x8442c4fc6d2003c97d8dd741c082d1fbd73594b2, 'rundll32_sviha.log - Notepad'),
(0x87217c070a6681c89e1dd5985f1befb31c6f5e00, 'Program Manager'),
(0x1cee310db88def77acd00a370e1182c62176751b, 'rundll32.exe Properties'),
(0x867031b7fb705418af7ec58953a84060043aa5c7, 'Unable to terminate process'),
(0xae52aaf365a17d712c2456c891a2d0fe5c44c884, 'Service Control'),
(0x46c7bedee2079e4db6baa34e516d3fc324506a20, '{a62a2825-a580-434d-a28d-798efe6c9546}'),
(0x1fdd1f8f26717db98e393bc64eab0d792e0c9f83, 'svchost.exe Properties'),
(0x32faaecac742100f7753f0c1d0aa0add01b4046b, 'debug'),
(0x500d1ad82b2a9e532e251e94d31de3f8a5cf4174, 'x86'),
(0x87888589df2fb330a3cb379486bd9946462e45c2, 'rundll32_svihalek.log - Notepad'),
(0xf54265a61dee6add95b1cdfcf884cb823cc415eb, '{7c6a2646-5351-4af7-b6f9-4db7a0cd0af5}'),
(0xef979001e2b0653e396fb5f4feefd8a58cb130df, 'Jump List for Notepad'),
(0x3f4e898ebf91ddc4fc2e93862c37927fda7f0b9d, 'ActivityMon - Microsoft Visual Studio (Administrator)'),
(0xd0f53a38081a02ca70b90d627b26df3460aa8399, 'Download | www.ActivityMon.com - Google Chrome'),
(0xa3ae6171693944abd6ea1ceb86b48ac7453fb0dc, 'Download | www.ActivityMon.com'),
(0xbbeec6fc8b45056a10a827d99770d92c2d7ceca6, 'New Tab'),
(0x4c0ab2c3487611e7976cce892e56e3dabfe27f1f, 'GetLogicalDrives - Hledat Googlem'),
(0x05b38cee8e9cfcdd6d4fe312eb9216294d0b62b8, 'GetLogicalDrives function (fileapi.h) - Win32 apps | Microsoft Docs'),
(0x4a8c15758f800b132562a8c0bbe0d98cf8b91f45, 'Attach to Process'),
(0x7d86a4dd428235602d3a451901479723b6d49d16, 'Inconsistent Line Endings'),
(0x7ae16a4d76fbaa7104f9e4a6946046d413e23793, 'ActivityMon - RpcServer.h'),
(0x474c797713f37901928aafb6adbae0241d1750bd, 'logs'),
(0xe507d973f6b81e32f537e3a42847d1c8663d6d47, 'Setup.log - Notepad');

-- --------------------------------------------------------

--
-- Table structure for table `Comment`
--

CREATE TABLE `Comment` (
  `Id` int(11) NOT NULL,
  `SessionId` int(11) NOT NULL,
  `Timestamp` int(11) NOT NULL,
  `Text` varchar(250) CHARACTER SET utf8 NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

-- --------------------------------------------------------

--
-- Table structure for table `Computer`
--

CREATE TABLE `Computer` (
  `Id` int(11) NOT NULL,
  `Name` varchar(20) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Computer`
--

INSERT INTO `Computer` (`Id`, `Name`) VALUES
(1, 'DESKTOP-M0V8HS9'),
(2, 'WIN10X64CLOUD'),
(3, 'DESKTOP-AJ6R7BD'),
(4, 'WIN10DEVELOP');

-- --------------------------------------------------------

--
-- Table structure for table `Config`
--

CREATE TABLE `Config` (
  `Name` varchar(30) CHARACTER SET ascii NOT NULL,
  `Value` varchar(260) CHARACTER SET ascii NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Config`
--

INSERT INTO `Config` (`Name`, `Value`) VALUES
('Version', '4'),
('Maintenance', '0');

-- --------------------------------------------------------

--
-- Table structure for table `Cpu`
--

CREATE TABLE `Cpu` (
  `Id` int(11) NOT NULL,
  `Name` varchar(250) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL,
  `Identifier` varchar(250) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Cpu`
--

INSERT INTO `Cpu` (`Id`, `Name`, `Identifier`) VALUES
(1, 'Intel(R) Core(TM) i9-9820X CPU @ 3.30GHz', 'Intel64 Family 6 Model 85 Stepping 4'),
(2, 'Intel(R) Core(TM) i7-10875H CPU @ 2.30GHz', 'Intel64 Family 6 Model 165 Stepping 2');

-- --------------------------------------------------------

--
-- Table structure for table `DateRange`
--

CREATE TABLE `DateRange` (
  `Id` tinyint(4) NOT NULL,
  `Name` varchar(15) CHARACTER SET ascii NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `DateRange`
--

INSERT INTO `DateRange` (`Id`, `Name`) VALUES
(0, 'today'),
(1, 'yesterday'),
(20, 'last 7 days'),
(30, 'this week'),
(40, 'this month'),
(100, 'custom');

-- --------------------------------------------------------

--
-- Table structure for table `Device`
--

CREATE TABLE `Device` (
  `Id` int(11) NOT NULL,
  `FingerPrint` binary(20) NOT NULL,
  `TypeId` tinyint(4) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Device`
--

INSERT INTO `Device` (`Id`, `FingerPrint`, `TypeId`) VALUES
(1, 0xd79ba4fb9cc83cd5213f1eccde95adbeb814f7ae, 1),
(2, 0xc74ec0e3604059a9d1033d44ff95f776df1cb20e, 1);

-- --------------------------------------------------------

--
-- Table structure for table `DeviceCpu`
--

CREATE TABLE `DeviceCpu` (
  `Id` int(11) NOT NULL,
  `DeviceId` int(11) NOT NULL,
  `Number` int(11) NOT NULL,
  `CpuId` int(11) DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `DeviceCpu`
--

INSERT INTO `DeviceCpu` (`Id`, `DeviceId`, `Number`, `CpuId`) VALUES
(1, 1, 0, 1),
(2, 2, 0, 2),
(3, 2, 1, 2);

-- --------------------------------------------------------

--
-- Table structure for table `DeviceType`
--

CREATE TABLE `DeviceType` (
  `Id` tinyint(4) NOT NULL,
  `Name` varchar(15) CHARACTER SET ascii NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `DeviceType`
--

INSERT INTO `DeviceType` (`Id`, `Name`) VALUES
(0, '<uknown>'),
(1, 'computer');

-- --------------------------------------------------------

--
-- Table structure for table `Domain`
--

CREATE TABLE `Domain` (
  `Id` int(11) NOT NULL,
  `Name` varchar(20) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Domain`
--

INSERT INTO `Domain` (`Id`, `Name`) VALUES
(1, 'WORKGROUP'),
(2, 'DESKTOP-M0V8HS9'),
(3, 'WIN10X64CLOUD'),
(4, 'DESKTOP-AJ6R7BD'),
(5, 'ACTMON');

-- --------------------------------------------------------

--
-- Table structure for table `Environment`
--

CREATE TABLE `Environment` (
  `Id` int(11) NOT NULL,
  `DeviceId` int(11) NOT NULL,
  `InstallGuid` binary(16) NOT NULL,
  `OSVersionId` int(11) NOT NULL,
  `ComputerId` int(11) NOT NULL,
  `DomainId` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Environment`
--

INSERT INTO `Environment` (`Id`, `DeviceId`, `InstallGuid`, `OSVersionId`, `ComputerId`, `DomainId`) VALUES
(1, 1, 0xbe2f1f5ec0ba49b196e7d1010549269b, 1, 1, 1),
(2, 1, 0xbe2f1f5ec0ba49b196e7d1010549269b, 1, 2, 1),
(3, 2, 0x8ee77b1ae1b74277b9d7c369fd5cd7fc, 2, 3, 1),
(4, 2, 0x03f03a67b9514b4490adeeba8e9ef5ae, 2, 3, 1),
(5, 2, 0xf06f7bbf205d4f618e2f4a1efd2d6418, 2, 3, 1),
(6, 1, 0xd51d0e73cc2445e0a9a15f744dff909e, 2, 1, 1),
(7, 1, 0xf0180c8af7ce48f88adc9ba62f400f38, 2, 1, 1),
(8, 1, 0xf0180c8af7ce48f88adc9ba62f400f38, 2, 4, 5),
(9, 1, 0xec0177412db74e88a546d4fcd314b0e8, 2, 1, 1),
(10, 1, 0xa8bd8cc8205d49619e782639a3868c5e, 2, 1, 1),
(11, 1, 0x7e54b94c316c4e93949d2399a305deae, 2, 1, 1),
(12, 1, 0x61135a9ffefc40b7a829916c28dd6c70, 2, 1, 1);

-- --------------------------------------------------------

--
-- Table structure for table `Event`
--

CREATE TABLE `Event` (
  `Id` int(11) NOT NULL,
  `Label` varchar(20) COLLATE utf8_czech_ci NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

-- --------------------------------------------------------

--
-- Table structure for table `ExternalDevice`
--

CREATE TABLE `ExternalDevice` (
  `Id` int(11) NOT NULL,
  `Guid` binary(16) NOT NULL,
  `ServiceId` int(11) NOT NULL,
  `Volume` varchar(1) CHARACTER SET armscii8 NOT NULL,
  `Label` varchar(100) CHARACTER SET utf8 DEFAULT NULL,
  `Type` int(11) NOT NULL,
  `Serial` int(11) DEFAULT NULL,
  `ConnectEventId` int(11) NOT NULL,
  `Connected` int(11) NOT NULL,
  `DisconnectEventId` int(11) NOT NULL,
  `Disconnected` int(11) DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

-- --------------------------------------------------------

--
-- Table structure for table `Focus`
--

CREATE TABLE `Focus` (
  `Guid` binary(16) NOT NULL,
  `WindowGuid` binary(16) NOT NULL,
  `Started` datetime NOT NULL,
  `Stopped` datetime NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Focus`
--

INSERT INTO `Focus` (`Guid`, `WindowGuid`, `Started`, `Stopped`) VALUES
(0x4cd9dd53a5084401a8de4fefeec62a50, 0xcca7b50b2af549a4aa144c70d2f0e3f1, '2020-10-08 19:29:08', '2020-10-08 20:42:59'),
(0x153e65151335449d88258e7c5c04c02d, 0xcca7b50b2af549a4aa144c70d2f0e3f1, '2020-10-08 20:42:59', '2020-10-08 20:55:02'),
(0xda82cbacea72482bbabfe1c9121cf42a, 0x45be7e26b6b349ac874c0c448dda9a48, '2020-10-08 20:55:02', '2020-10-08 21:11:13'),
(0x2da2fb22f2d74fe6bc7097354ba4b2bc, 0xcca7b50b2af549a4aa144c70d2f0e3f1, '2020-10-08 21:11:13', '2020-10-08 21:11:14'),
(0x0411737fc08c4c98b256d686e0acb169, 0x45be7e26b6b349ac874c0c448dda9a48, '2020-10-08 21:11:14', '2020-10-08 21:11:18'),
(0x12737447f6fa4943a1d60c3089a3cb77, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-08 21:11:18', '2020-10-08 21:11:19'),
(0x87286af21890486ea0351cb43a0f292c, 0x0f628a3e8e1d4d659d438f37f3cff3f3, '2020-10-08 21:11:19', '2020-10-08 21:11:22'),
(0xd2f651d0e7934586818402a5f8834871, 0x86671a5db7104a18aef0140573bddf21, '2020-10-08 21:11:22', '2020-10-08 21:11:23'),
(0x9243d6db926f411eb06d8dfcdc4ec227, 0x7b93bc98b9ac4f05b9eb07fa678297a8, '2020-10-08 21:11:23', '2020-10-08 21:37:08'),
(0x3accc9683ecf48478492df1f7b3e1ed2, 0x45be7e26b6b349ac874c0c448dda9a48, '2020-10-08 21:37:08', '2020-10-08 21:49:26'),
(0x5488800451294804aa9608bd9169da43, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-08 21:49:26', '2020-10-09 09:23:58'),
(0x05a876fb211943b8aa266df1185ba10c, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 09:23:58', '2020-10-09 09:24:17'),
(0xac4d9f58e9224dd098cbc50ab5b11651, 0x1ff55c9ca85e468990db64f6a8fcb7cd, '2020-10-09 09:24:17', '2020-10-09 09:24:27'),
(0xdcff3729342d4eb1a33b61edfb4beb98, 0x7b93bc98b9ac4f05b9eb07fa678297a8, '2020-10-09 09:24:27', '2020-10-09 09:46:23'),
(0xbf9ddf0ce6f44b4aa8496f786f1c28a6, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 09:46:23', '2020-10-09 09:57:41'),
(0x946ba94a7a6e49f9bba34d0488130c4f, 0x94bda59bbb3d44cbba3d07cadb8d61a5, '2020-10-09 09:57:41', '2020-10-09 09:57:42'),
(0x31d7d0cba14145169c58f345f40e9b18, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 09:57:42', '2020-10-09 09:57:44'),
(0x7feddacac8884b6797e3c200e0151c43, 0x346c0bf1c14f4754867e67a6b58a5b03, '2020-10-09 09:57:44', '2020-10-09 09:57:47'),
(0x503388c0aabe40b888dc1235fe19c5c6, 0x346c0bf1c14f4754867e67a6b58a5b03, '2020-10-09 09:57:47', '2020-10-09 09:57:48'),
(0x228f69d8fb9c42b68a459358eb069a41, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 09:57:48', '2020-10-09 09:57:49'),
(0xf9cce6b676614ab58fa5e9528c562255, 0xce2e502eefd74b668a57d94e3ae32e11, '2020-10-09 09:57:49', '2020-10-09 09:57:53'),
(0xfc0070dc79684b0a889681b698d8037a, 0x8cd9607c314e4b8f8a9d55a51a94da26, '2020-10-09 09:57:53', '2020-10-09 09:57:53'),
(0x7a72f3febabf4e008fb1590bca603577, 0xce2e502eefd74b668a57d94e3ae32e11, '2020-10-09 09:57:53', '2020-10-09 09:57:54'),
(0x4f6e197c7c8b404ab2b6a40f8b69e6c0, 0xb438d11f4b584cc1babcba64fe6eba41, '2020-10-09 09:57:54', '2020-10-09 09:58:11'),
(0x92d5cbd7203e493192c0c81383e3cd95, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 09:58:11', '2020-10-09 09:58:12'),
(0xce3737c7de574e689bc553c495ec7ce3, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 09:58:12', '2020-10-09 09:58:41'),
(0xfde757c3ed694cbc930b6a1a2dab5c12, 0xa32730f915fb4940860e455cec5c39d8, '2020-10-09 09:58:41', '2020-10-09 09:58:43'),
(0x473e3dd3a0154d459a880569e40d639a, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 09:58:43', '2020-10-09 09:59:20'),
(0x8a3ecb3cb45049749d7c7966e4f026fe, 0x308a7e7ddfd743fcb62e8544c3e7762d, '2020-10-09 09:59:20', '2020-10-09 09:59:23'),
(0x6813d869e2634173b0b8824cf27a8e79, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 09:59:23', '2020-10-09 09:59:30'),
(0xcff6dfab80aa47df8e0b88223be06d97, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 09:59:30', '2020-10-09 09:59:34'),
(0xc09917d71fdc4ddbab1cb011e8a4903b, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 09:59:34', '2020-10-09 09:59:51'),
(0x1e8ab205f0d048d4a96d2f8e4c469b47, 0x5cc13856d53341e68e5eb87dbd100b2b, '2020-10-09 09:59:51', '2020-10-09 09:59:53'),
(0x6ed2d1c811fa44e28046ac11dda4cd70, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-09 09:59:53', '2020-10-09 10:03:02'),
(0x6be4ac0e2d754491ab2f0db3336bd1a4, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 10:03:02', '2020-10-09 10:37:08'),
(0xa8a4889786f9474f8f6e385040189f31, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 10:37:08', '2020-10-09 10:37:42'),
(0x771cf13739d74d319dd8a5d734fae489, 0xc7511c35475c47d69b11702fd9df52b9, '2020-10-09 10:37:42', '2020-10-09 10:38:02'),
(0xd2ee97f047e54a1488881008c91d413d, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 10:38:02', '2020-10-09 10:38:05'),
(0xf0a332510aa8401687254575c8087451, 0xa5632aa12dbe4b97a2e02232dc92b00a, '2020-10-09 10:38:05', '2020-10-09 10:38:17'),
(0x88cbe8654db8424280d1ff667c79cd9a, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 10:38:17', '2020-10-09 10:38:22'),
(0xc8e8588da38849ff83b537396e44603f, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 10:38:22', '2020-10-09 10:57:19'),
(0x9b54162ccd0249d9b5e43559698bde54, 0xa5632aa12dbe4b97a2e02232dc92b00a, '2020-10-09 10:57:19', '2020-10-09 11:33:31'),
(0x8fc5d0cc0fd746eb892e7d50cce71364, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 11:33:31', '2020-10-09 11:33:58'),
(0x3f85a97e244b494293423f31a2abcdab, 0x80f6c041c1c5491dada07799653ca038, '2020-10-09 11:33:58', '2020-10-09 11:33:59'),
(0x8212e9c6936743fbac8c0f82adbfb3dc, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 11:33:59', '2020-10-09 11:38:28'),
(0x300ab22d10a245329b9fbeae42934ac4, 0x0f628a3e8e1d4d659d438f37f3cff3f3, '2020-10-09 11:38:28', '2020-10-09 11:38:32'),
(0xa33e1f5fe09546a98116e34cbd954933, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 11:38:32', '2020-10-09 14:05:10'),
(0xc7bec4d94a5c411799dcbce4e9bd8ef9, 0xa5632aa12dbe4b97a2e02232dc92b00a, '2020-10-09 14:05:10', '2020-10-09 14:05:12'),
(0xe5f3b90f67da43ddb0d292c9de8d2684, 0x5cc13856d53341e68e5eb87dbd100b2b, '2020-10-09 14:05:12', '2020-10-09 14:05:16'),
(0xe5b66cab87364e4f82e1b6eccb96860d, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-09 14:05:16', '2020-10-09 14:05:20'),
(0xa350eb5668d140e9acc71190d2b1140b, 0x1472c69fcfd44425a0d4ed15c7dd64b4, '2020-10-09 14:05:20', '2020-10-09 14:06:01'),
(0xb4014d6c192043fdacd7d53886bf0e42, 0xa5632aa12dbe4b97a2e02232dc92b00a, '2020-10-09 14:06:01', '2020-10-09 14:06:15'),
(0x89b22f64cd1f493b971ec644497bbaa7, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 14:06:15', '2020-10-09 16:00:34'),
(0x865161a744cf4b6e8fa504842f03d41f, 0x45be7e26b6b349ac874c0c448dda9a48, '2020-10-09 16:00:34', '2020-10-09 16:00:56'),
(0xbe214966e09544da880717b3aae52eed, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 16:00:56', '2020-10-09 16:02:47'),
(0x5db5a9d64870409e973f29f0127e00eb, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-09 16:02:47', '2020-10-09 16:02:52'),
(0x197b13507c8c42a688d4e2a855e2cedf, 0xd77f238a2b7d4076b58f6ffbc8cf007f, '2020-10-09 16:02:52', '2020-10-09 16:03:00'),
(0x7751c28e646e4dad9a39d8c5833f1930, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 16:03:00', '2020-10-09 16:04:36'),
(0xcf9be580932247f7b5136fb7d1ef7df8, 0x0f628a3e8e1d4d659d438f37f3cff3f3, '2020-10-09 16:04:36', '2020-10-09 16:04:39'),
(0xf1dff786012147a2b5e4b3d3b97d453f, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-09 16:04:39', '2020-10-09 16:04:41'),
(0xa8082e8334e546f480f666c5b0ee0e83, 0x3c2a5e122bf54ce8a5931ca4dc7f998f, '2020-10-09 16:04:41', '2020-10-09 16:05:27'),
(0xf52dd763272e448498c4e05c9db83a87, 0xa5b7ef0391dd4560a47612f408592e41, '2020-10-09 16:05:27', '2020-10-09 16:05:30'),
(0x84923de4cc444f24a8a8c5dffedaaed5, 0x3c2a5e122bf54ce8a5931ca4dc7f998f, '2020-10-09 16:05:30', '2020-10-09 16:06:52'),
(0x6e5f5a75ff584eb2b54f913140924a23, 0x030b4cb4de834d58a7079e4cf0fcb444, '2020-10-09 16:06:52', '2020-10-09 16:06:57'),
(0x171fe1de18db439cac154cb12e2e0c02, 0xddf28a0e228446709d8f30bdd1f66218, '2020-10-09 16:06:57', '2020-10-09 16:07:00'),
(0x344df48d872544428a17baaf13030c79, 0x86671a5db7104a18aef0140573bddf21, '2020-10-09 16:07:00', '2020-10-09 16:07:01'),
(0xd43811ec50b14e71a5bc15d9a45a1c63, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-09 16:07:01', '2020-10-09 16:07:10'),
(0xd2b2285efdd849c59676f55b828b5aa7, 0x030b4cb4de834d58a7079e4cf0fcb444, '2020-10-09 16:07:10', '2020-10-09 16:07:14'),
(0x97eb488f2dbb4cd98ce0e4956153780d, 0x34b7e981d1e3472493638f894497d471, '2020-10-09 16:07:14', '2020-10-09 16:07:24'),
(0x8ba0ebbaae5d4886bb46b8f3a9b5684f, 0x030b4cb4de834d58a7079e4cf0fcb444, '2020-10-09 16:07:24', '2020-10-09 16:07:26'),
(0x667cc816b69c405f8a29ad747ba37f9e, 0x3c2a5e122bf54ce8a5931ca4dc7f998f, '2020-10-09 16:07:26', '2020-10-09 16:07:30'),
(0x5e1bc8d1905b420580c93d72b9dfa362, 0x857585919ded4474889fa5f47c6cf833, '2020-10-09 16:07:30', '2020-10-09 16:07:34'),
(0x7fb4fdd7f4c648b3ac2b7a5e021125d6, 0x48ccfbb6fe2a4fc68a8f35eecdec20e8, '2020-10-09 16:07:34', '2020-10-09 16:08:24'),
(0xb010ff6257474474891972b8a0a37812, 0x857585919ded4474889fa5f47c6cf833, '2020-10-09 16:08:24', '2020-10-09 16:08:46'),
(0xfe0917678d2147978a2922036f02bdff, 0x5cc13856d53341e68e5eb87dbd100b2b, '2020-10-09 16:08:46', '2020-10-09 16:08:50'),
(0xbc1e9aedc6b5425ab271068b466c6e50, 0x857585919ded4474889fa5f47c6cf833, '2020-10-09 16:08:50', '2020-10-09 16:08:51'),
(0x491abc936a03483593f17b35602bf480, 0x3c2a5e122bf54ce8a5931ca4dc7f998f, '2020-10-09 16:08:51', '2020-10-09 16:09:16'),
(0xffa39b47216a4af2b7063fdeb4c9b2af, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 16:09:16', '2020-10-09 16:17:16'),
(0x4a5bbd9873b4479d83cc9444e4661d2b, 0x45be7e26b6b349ac874c0c448dda9a48, '2020-10-09 16:17:16', '2020-10-09 16:17:40'),
(0x56646d5d11384defa8ad191edb616f5f, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 16:17:40', '2020-10-09 16:51:00'),
(0x57983866e5234952b7583a448ca047dd, 0x3c2a5e122bf54ce8a5931ca4dc7f998f, '2020-10-09 16:51:00', '2020-10-09 16:51:02'),
(0x8bad20d538ed4272b110ed08333bc581, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 16:51:02', '2020-10-09 17:32:39'),
(0x3ccfd5e66a3840a582e147fdaac82e78, 0x857585919ded4474889fa5f47c6cf833, '2020-10-09 17:32:39', '2020-10-09 17:33:15'),
(0xc2f5e2e3b7ba4572854ff53008257972, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 17:33:15', '2020-10-09 18:24:38'),
(0x82da1e797a1443cc8d6c2a136bf5fe8d, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 18:24:38', '2020-10-09 18:24:51'),
(0x1cdbd694a3d44f229549e585cc207f6d, 0x857585919ded4474889fa5f47c6cf833, '2020-10-09 18:24:51', '2020-10-09 18:25:02'),
(0x2d5b0c863d414b89965677896fac5467, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 18:25:02', '2020-10-09 18:25:14'),
(0xbf6c91625ee64f789597fc29a0e80816, 0x857585919ded4474889fa5f47c6cf833, '2020-10-09 18:25:14', '2020-10-09 18:27:50'),
(0x1651397136944d4a9191244ead78db38, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 18:27:50', '2020-10-09 19:23:28'),
(0x8e3c0c61aecb4eccbbbbd049ff7c2824, 0xa5632aa12dbe4b97a2e02232dc92b00a, '2020-10-09 19:23:28', '2020-10-09 19:23:53'),
(0x3b4d03ea1ce34876a0a48787a6cc77e4, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 19:23:53', '2020-10-09 20:46:19'),
(0x9828a37959dd404a98ae4d72e926cba9, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 20:46:19', '2020-10-10 08:38:39'),
(0x99ae4e2cc29242dcbe218911c8c88527, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-10 08:38:39', '2020-10-10 08:41:45'),
(0x0efa1a9fe42043318f6e759400bf6077, 0xb307f9dd235145df9c750f7ba6284e16, '2020-10-10 08:41:45', '2020-10-10 08:42:25'),
(0x847f39bac92d4a92a8bc1e1442d83032, 0x857585919ded4474889fa5f47c6cf833, '2020-10-10 08:42:25', '2020-10-10 08:42:34'),
(0xabffbac73af94ebbab2b92c1bf4b747f, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-10 08:42:34', '2020-10-10 09:54:37'),
(0x011d4703d7f74c6d9596edce285d1a5c, 0x0f628a3e8e1d4d659d438f37f3cff3f3, '2020-10-10 09:54:37', '2020-10-10 09:54:41'),
(0xca301c4e0c624a67938cd9beea497f0a, 0x6e34d0b4d2e14599a48bb9eab55aeb35, '2020-10-10 09:54:41', '2020-10-10 09:54:43'),
(0x4fa66b2707f04e508d776cdf34cd4971, 0x5cc13856d53341e68e5eb87dbd100b2b, '2020-10-10 09:54:43', '2020-10-10 09:54:46'),
(0x39efcfedad5f41a8bf2f98a07feaec64, 0x6e34d0b4d2e14599a48bb9eab55aeb35, '2020-10-10 09:54:46', '2020-10-10 09:55:46'),
(0xe14c4ed1a22c4125a7f5637d5b5d8930, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-10 09:55:46', '2020-10-10 09:56:01'),
(0x1c267c83558047ec8ff62ac3390210f0, 0x6e34d0b4d2e14599a48bb9eab55aeb35, '2020-10-10 09:56:01', '2020-10-10 10:18:10'),
(0xb11c02fc2f1d48c5b5e7b1637f31016b, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-10 10:18:10', '2020-10-10 12:27:22'),
(0xf95ead4e9b454a13aa1ba027afff5baa, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-10 12:27:22', '2020-10-10 13:21:11'),
(0xe85ee5e5bd9c4d34b471c2c2ee2eefed, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-10 13:21:11', '2020-10-10 15:05:19'),
(0xfdee035ac84e40b8b84c4b6554372690, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-10 15:05:19', '2020-10-10 16:33:55'),
(0x966ddba518ff4264b537e06d9322b499, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-10 16:33:55', '2020-10-10 17:03:51'),
(0x4204c6c9e46e43b39091c69047f44bd7, 0xa5632aa12dbe4b97a2e02232dc92b00a, '2020-10-10 17:03:51', '2020-10-10 17:03:58'),
(0xf5fddb2ac89c477faf2d8a74a015a189, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-10 17:03:58', '2020-10-10 17:20:16'),
(0x73c4e129ebce403787b61b9f975baace, 0x857585919ded4474889fa5f47c6cf833, '2020-10-10 17:20:16', '2020-10-10 17:20:33'),
(0x301a4936db7348b499d2011c27e95840, 0x753ca8610e5548e885dc4b714b25a973, '2020-10-10 17:20:33', '2020-10-10 20:49:32'),
(0xb4932890429242d08d3ea54181ecc12f, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-10 20:49:32', '2020-10-10 20:50:18'),
(0xd9502d88d8ec46bfb62375c4df9e97e3, 0x3c2a5e122bf54ce8a5931ca4dc7f998f, '2020-10-10 20:50:18', '2020-10-10 20:50:21'),
(0x962cf034556540cf85b9c6243d2bb7a4, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-10 20:50:21', '2020-10-11 17:11:51'),
(0xb55a73c714d94b52bcda5f3873e3b7ce, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-11 17:11:51', '2020-10-11 17:12:22'),
(0x98960ca2acde4d68bc3b6bf9db1f7b12, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 17:12:22', '2020-10-11 17:12:49'),
(0xbd7cc6a798b74fd887cf09118f697c43, 0xb5c9ab9aec454e9ea3b3fac5a9dac0a0, '2020-10-11 17:12:49', '2020-10-11 17:13:02'),
(0xf01d35dd2317420ca4e4358ae82b8b38, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 17:13:02', '2020-10-11 17:13:16'),
(0x9fa2716d41094863ad251c2c030cdf32, 0x14fbefd9a24e4defa0c1727de0df4ffe, '2020-10-11 17:13:16', '2020-10-11 17:13:21'),
(0x4f15e8b9b61e446a8ebad1717d97b645, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 17:13:21', '2020-10-11 17:57:59'),
(0xd19528653f974be3a6f2cfa0fa8c5b7c, 0x6e34d0b4d2e14599a48bb9eab55aeb35, '2020-10-11 17:57:59', '2020-10-11 17:58:02'),
(0xe08d4c3658b64815a178808ceb66ca11, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 17:58:02', '2020-10-11 18:15:52'),
(0xa29c674912c949af8286a85e3e29a133, 0x9cd0a78a9cae4e0981892a92d40c7acb, '2020-10-11 18:15:52', '2020-10-11 18:15:54'),
(0x66e045ab750a4fa18b780cae5f8b4be9, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 18:15:54', '2020-10-11 18:30:06'),
(0x0fc9e276511a49d397237e572ba8190b, 0x6e34d0b4d2e14599a48bb9eab55aeb35, '2020-10-11 18:30:06', '2020-10-11 18:30:16'),
(0xbd5b7db7eab94954a5008bb6099cff57, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 18:30:16', '2020-10-11 20:36:36'),
(0x9169732753d14b88acc75021efc89cbd, 0x6e34d0b4d2e14599a48bb9eab55aeb35, '2020-10-11 20:36:36', '2020-10-11 20:36:37'),
(0x3f7d47ad1aa44778815408c4b0181f93, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 20:36:37', '2020-10-11 21:16:53'),
(0x4644b287b37a427580146fe026c5d1b6, 0x0e2c28222e6547aabe4253acbda4ca17, '2020-10-11 21:16:53', '2020-10-11 21:16:56'),
(0x93db50c190a942548937eabc03ad5149, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 21:16:56', '2020-10-11 21:17:18'),
(0x533c69ce4eab4ff1979165fab4804d10, 0xa23762ab99654d278f7c3ed4be11e741, '2020-10-11 21:17:18', '2020-10-11 21:17:21'),
(0x950186e5a5b24792911a08c146384f9f, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 21:17:21', '2020-10-11 21:17:36'),
(0x45f43992f3ef4a1f89d233ce00d3ca5a, 0xb822a076fd7541cda3d6ced62c4743b4, '2020-10-11 21:17:36', '2020-10-11 21:17:55'),
(0x9131ea919fe54a6d899ad8ee6cd900c5, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 21:17:55', '2020-10-11 21:17:59'),
(0xddf0b1b4a68545e58befaecc0984f505, 0x7b93bc98b9ac4f05b9eb07fa678297a8, '2020-10-11 21:17:59', '2020-10-11 21:18:02'),
(0xa0d638b21f944a6183fa7e13f367b751, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-11 21:18:02', '2020-10-11 21:18:48'),
(0xd06e4ea70e8b4abb9701c36c1db0f264, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-11 21:18:48', '2020-10-12 08:33:22'),
(0xef6068d83fd04e7db32565122a0176d8, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 08:33:22', '2020-10-12 09:49:58'),
(0x25b672a0f3e94051a7f635ce3b2f4488, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 09:49:58', '2020-10-12 11:36:50'),
(0xedde1107104846e69358d3ebe3ae8779, 0x00a8aed527a14aa49bfd301e35fb752b, '2020-10-12 11:36:50', '2020-10-12 11:36:53'),
(0xa119ac5d53d04fb687bdb87a3347c5e9, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 11:36:53', '2020-10-12 12:39:28'),
(0x56f8fbfd4d9444d68e326b30ed3c502b, 0xb3a5b17bd0704336aec4894a4fbdf903, '2020-10-12 12:39:28', '2020-10-12 12:39:31'),
(0x7cefce7814ba4369a34d54052489db77, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 12:39:31', '2020-10-12 12:39:44'),
(0x45be9e3dee8e4175886bfc16fe79d4fd, 0x7a3654ca37c04706a470fae818853006, '2020-10-12 12:39:44', '2020-10-12 12:39:46'),
(0x497ce3d69229401f835d82e4881354a5, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 12:39:46', '2020-10-12 12:40:01'),
(0x80090ec6ba4840bd9a002f69563cd37d, 0xb822a076fd7541cda3d6ced62c4743b4, '2020-10-12 12:40:01', '2020-10-12 12:40:07'),
(0x620c11d862af40c18d62a18b72575acf, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 12:40:07', '2020-10-12 13:41:53'),
(0xa1539b709d9546c6ab11b89a5e0ee9c6, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 13:41:53', '2020-10-12 15:29:24'),
(0x6b01aa6325e440d9916c64aab6019094, 0x8331fc3b0ee648a484836998a3b24e10, '2020-10-12 15:29:24', '2020-10-12 15:29:27'),
(0xde2a65a9c9384d33b824c0ad4538e406, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 15:29:27', '2020-10-12 15:29:42'),
(0x8398e8094ee946eb9834d4caae93b0cf, 0x262ebd3c0923487596e661f19afa246d, '2020-10-12 15:29:42', '2020-10-12 15:29:44'),
(0x17784243a2f34d0a9c86ed743701b3ed, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 15:29:44', '2020-10-12 15:30:03'),
(0x332ce64e19494bfe810e30208d4a9d84, 0xb822a076fd7541cda3d6ced62c4743b4, '2020-10-12 15:30:03', '2020-10-12 15:30:07'),
(0x9becbc96dbc24420a1712c7fdd531692, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-12 15:30:07', '2020-10-12 17:30:19'),
(0x58b6f07a5c204b628f7a524df9484ec5, 0xc24e47add0a842d0a0c718e780d25a08, '2020-10-12 17:57:21', '2020-10-12 17:57:22'),
(0xb1a50df6d90e4cd09050225643eb7b4f, 0xbce64f6e22b1459b81cd78df0cfe1abb, '2020-10-12 17:57:22', '2020-10-12 17:57:25'),
(0x06c9c04eece748a0a6ba805e37d3bf11, 0xc24e47add0a842d0a0c718e780d25a08, '2020-10-12 17:57:25', '2020-10-12 17:57:29'),
(0x76be6aefc3304f0aa718ca043777fec8, 0x0ca6854fce8f4c888430831a6404651b, '2020-10-12 17:57:29', '2020-10-12 17:57:33'),
(0xa7fe786af7f84251a2fc3857a0fea2d6, 0xb55ebbb911cd49cfbe2d44d94d6d6223, '2020-10-12 17:57:33', '2020-10-12 17:57:36'),
(0x08d7d7545e3845b5a1323a2d374f2395, 0x456cf95465044df48b67bb2b16333d4c, '2020-10-12 17:57:36', '2020-10-12 17:57:38'),
(0x7dfca4b9b7094c579598ae22a218184f, 0xeb0c64f212a34be999bfb2c81c8ea6da, '2020-10-12 17:57:38', '2020-10-12 17:57:42'),
(0x4b95de45ffe34f4eabcd0787384ec77e, 0x0ca6854fce8f4c888430831a6404651b, '2020-10-12 17:57:42', '2020-10-12 18:03:53'),
(0x73c1f463c0e1403c9a12d53f81031a6a, 0xb2c28a1a08ca4092ac68448fbcba8093, '2020-10-12 18:03:53', '2020-10-12 18:14:27'),
(0xcf5a534633264aae914613988bb51668, 0x0ca6854fce8f4c888430831a6404651b, '2020-10-12 18:14:27', '2020-10-12 18:38:31'),
(0xf0bdef1659384639a73dd013885c308c, 0x456cf95465044df48b67bb2b16333d4c, '2020-10-12 18:38:31', '2020-10-12 18:38:32'),
(0xb26751bd3076477caa370050ea1a21ea, 0x60ecd2caf63547868441544eea6a9c58, '2020-10-12 18:38:32', '2020-10-12 18:38:44'),
(0x4332b3ff2b8046c6b039196f38c3c4e7, 0x0ca6854fce8f4c888430831a6404651b, '2020-10-12 18:38:44', '2020-10-12 18:46:05'),
(0x22f24e1799f843058f763d9b88cc896b, 0x0ca6854fce8f4c888430831a6404651b, '2020-10-12 18:46:05', '2020-10-12 18:46:51'),
(0xe7a41498609b4f61a3d8d38763ee08c8, 0xde37aa5f6773486f9ca06b246b3273fd, '2020-10-12 18:46:51', '2020-10-12 18:46:54'),
(0xd4d469150ddd41ad9fe56cb2167d4df8, 0x0ca6854fce8f4c888430831a6404651b, '2020-10-12 18:46:54', '2020-10-12 18:47:01'),
(0xec6ced5295764ecf9346b9eba5db6886, 0x456cf95465044df48b67bb2b16333d4c, '2020-10-12 18:47:01', '2020-10-12 18:47:01'),
(0xeac64d25957e4be59dc9d7c23e16274e, 0xda83fce51e9f4b95b46b0d21ebbef85b, '2020-10-12 18:47:01', '2020-10-12 18:47:04'),
(0x5bb7119601264fe39ef8fb3d3bd6f62d, 0x0ca6854fce8f4c888430831a6404651b, '2020-10-12 18:47:04', '2020-10-12 18:47:06'),
(0xf28a7fae329e4cf1b80418cb9fa56571, 0xc01b357f98674ceb8fc34ceb6d32f4ba, '2020-10-12 18:47:06', '2020-10-12 18:47:08'),
(0x4dc8e2148f064785ac9294e1379e3aa0, 0x0ca6854fce8f4c888430831a6404651b, '2020-10-12 18:47:08', '2020-10-12 18:47:12'),
(0x1ece65ae0541479fa789aa2cb6d82c01, 0xda83fce51e9f4b95b46b0d21ebbef85b, '2020-10-12 18:47:12', '2020-10-12 18:47:23'),
(0xf130820098684ef9aadd58dff60ca33e, 0xfe150bd1a0504ffa9cda7e8c2cf1a81b, '2020-10-12 18:47:23', '2020-10-12 18:47:28'),
(0xb65cb32e96964d539688a7af995cff71, 0x2a935be5d33b41cd848121f31a34013e, '2020-10-12 18:47:28', '2020-10-12 18:47:32'),
(0xc54edd4e5c9b4565b256af16b98b466c, 0xf7579135180642f3a17d2f700ee75d9c, '2020-10-12 18:47:32', '2020-10-12 18:47:34'),
(0x3e458c38da5946dca99c0ab13f0a57d3, 0x2a935be5d33b41cd848121f31a34013e, '2020-10-12 18:47:34', '2020-10-12 18:47:35'),
(0x30dbacf8232b4ceb94c7d5d79020c8f2, 0x5941a9df219344949513ebc5923a1a59, '2020-10-12 18:47:35', '2020-10-12 18:47:46'),
(0xc02da259dfa34a1dae2fd10c94d46ae0, 0xde9bf652c8834755a3036332e1d80c9a, '2020-10-12 18:47:46', '2020-10-12 18:47:48'),
(0xd7283de1f2ce45658884508492c7675d, 0x2a935be5d33b41cd848121f31a34013e, '2020-10-12 18:47:48', '2020-10-12 18:47:50'),
(0x4a5473b5f62842cdbb5a1a04a9afc46f, 0x5752d45455234ebca3bea1cf5944656b, '2020-10-12 18:47:50', '2020-10-12 18:47:51'),
(0x58789e81e675478aa03482ce9c8d2b16, 0x57ef37e07659480799e3437878514c0c, '2020-10-12 18:48:21', '2020-10-12 18:48:24'),
(0xba6ffd0b5d094bb39e97183fd6665736, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-12 18:48:24', '2020-10-12 18:48:27'),
(0x324c43a9acaa48ed95613e7ddec07e2d, 0x3658b1980cbc40e783b6e6f50d8212f5, '2020-10-12 18:48:27', '2020-10-12 18:48:30'),
(0x3d6dc4e6375443ffaba05d77d5decee5, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-12 18:48:30', '2020-10-12 18:48:38'),
(0x9a612445032b4f5fb8d4b803b7fc7a10, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-12 18:48:38', '2020-10-12 19:32:44'),
(0x3c53e09f81104851947414e5194f1968, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-12 19:32:44', '2020-10-12 22:29:21'),
(0x9861826c07d6468ca4efb5e3ea15fb30, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-12 22:29:21', '2020-10-12 22:34:15'),
(0x654f7a8fc3774fb780da8bdb9e1ac140, 0xa371a0c6ba2745ae8d104110dcfb5a66, '2020-10-12 22:34:15', '2020-10-12 22:34:18'),
(0x47923afca41342558946c0c590de753b, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-12 22:34:18', '2020-10-13 09:30:24'),
(0x1ec4a64499cc4713b060126ccd8f6340, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 09:30:24', '2020-10-13 10:25:28'),
(0x947397026e3344ceaef81229fb193701, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-13 10:25:28', '2020-10-13 10:26:06'),
(0xf41cee4c89d5473b9934a92620b516c9, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 10:26:06', '2020-10-13 10:27:25'),
(0xe69784a957ee417d8a34b15a3108369b, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-13 10:27:25', '2020-10-13 10:34:42'),
(0x3705ad7d4bb64afeae1d495b02c62f1c, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 10:34:42', '2020-10-13 11:01:54'),
(0x0eeef0f2f8e845b7872792bbeeed6fc7, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-13 11:01:54', '2020-10-13 11:04:29'),
(0x06defd1d131241a6ab4382644edd79e0, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 11:04:29', '2020-10-13 11:05:31'),
(0x02625fc2ee8a4217ba13f9600cf19529, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-13 11:05:31', '2020-10-13 11:05:51'),
(0x0a2a6a4513dd40cab0dbb69f218a3494, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 11:05:51', '2020-10-13 11:15:06'),
(0x7a3aec23f483421a90938198e4b616ec, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-13 11:15:06', '2020-10-13 11:15:20'),
(0x6c47ae8caa724acb8a738a26fe4576cc, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 11:15:20', '2020-10-13 11:54:52'),
(0x3d268fd5e3bd4b35a0c644929bfb454b, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-13 11:54:52', '2020-10-13 11:54:57'),
(0x51cc52c16e74441ea976f16a1e03dfd6, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 11:54:57', '2020-10-13 12:06:56'),
(0x0d111c8d98ca491c9b42e6bdb17802d7, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-13 12:06:56', '2020-10-13 12:07:09'),
(0x94df962cd5da4290a85f54a0b75cfccc, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 12:07:09', '2020-10-13 12:42:59'),
(0xdb64c5057332483b9c3c16d1c9fc5b83, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-13 12:42:59', '2020-10-13 13:51:19'),
(0x1cee8d30646744b095e0f112d9d0c03c, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 13:51:19', '2020-10-13 15:59:55'),
(0xf49abd9f906a4d6e80d4510e08d1b43a, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 15:59:55', '2020-10-13 20:18:05'),
(0xaf39d919c9cd4bb1a43b8a39a684a029, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 20:18:05', '2020-10-13 21:15:41'),
(0xd255a721c883417db291b47728a57f91, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-13 21:15:41', '2020-10-14 09:10:12'),
(0xf10e1ac989ad4fa2b33c08fbc64d312b, 0xbdc18b36147d4cd490068f2a92322880, '2021-01-15 18:52:13', '2021-01-15 18:52:20'),
(0xcf9f3553017c49b5a9ada69fc5e7feb7, 0x403c4a5dc9064309b4287497744efba0, '2021-01-15 18:52:20', '2021-01-15 18:52:21'),
(0x4299fabe4e284f98bae74130ae5c15f3, 0x4e9b98319db94464b67520aec7f23c4f, '2021-01-15 18:52:21', '2021-01-15 18:52:36'),
(0x79e98dc4499942dab8347ff6d60e4f08, 0x72467c33bb5f41249d50cf7d1cec3696, '2021-01-15 18:55:03', '2021-01-15 18:55:09'),
(0x80a95ef18ba44617aca0a771344aa89e, 0xc32a0ad4fb584e29bce23b441dde0524, '2021-01-15 18:55:09', '2021-01-15 18:55:10'),
(0xc1631206eb9f4e7db33bfe6971603142, 0xac96cbb344f74c8983b01937d6000af8, '2021-01-15 18:55:10', '2021-01-15 18:55:15'),
(0x06f919caba3e413dac8bed899301fcef, 0x72467c33bb5f41249d50cf7d1cec3696, '2021-01-15 18:55:15', '2021-01-15 18:55:33'),
(0x2271a71ee30c4f4894206b9817e34475, 0x844ef552a4354e70b439d37b402c02fc, '2021-01-15 18:55:33', '2021-01-15 18:55:37'),
(0x511bbcc0915a4b2fb8e45dc4873fa47c, 0x1acded27dfac4d8dae7967abc57c5329, '2021-01-15 18:55:37', '2021-01-15 18:58:54'),
(0xa7663c2fee07474a8f6e0ea95847ba6a, 0x844ef552a4354e70b439d37b402c02fc, '2021-01-15 18:58:54', '2021-01-15 18:58:56'),
(0xd879f4b38c934f08a91b4da96ea31844, 0x72467c33bb5f41249d50cf7d1cec3696, '2021-01-15 18:58:56', '2021-01-15 18:59:22'),
(0x14312498ba4e4eb6a08896e04e4ccf8a, 0x1acded27dfac4d8dae7967abc57c5329, '2021-01-15 18:59:22', '2021-01-15 18:59:26'),
(0x5320300a6eab4c48bc4b9a44bca26d1b, 0x7233397134bf436592cea6f137704e4d, '2021-01-15 18:59:26', '2021-01-15 18:59:38'),
(0x6930089b40ff4fff8a82a39afbcf0bc7, 0x4ac06d4ebacd4e848fbf3e4137c9784d, '2021-01-15 18:59:38', '2021-01-15 18:59:40'),
(0x428bf8eae09249b8bd05e138f23850fe, 0xf61a652d4c5e4888b84df0d28c4cec6a, '2021-01-15 18:59:40', '2021-01-15 18:59:46'),
(0x240fe19a4a8d49529da31b13a7ac2891, 0xe542db60692c416f9d0042b69d0fd2be, '2021-01-15 21:06:23', '2021-01-15 21:06:24'),
(0xc714e080609d47129bce57e919cd2c3d, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 21:06:24', '2021-01-15 21:06:28'),
(0x64c5b09a64d144be9ae14f0e6933049e, 0x04c74e5d3b5d4d0e8706a8558a5f84fc, '2021-01-15 21:06:28', '2021-01-15 21:06:31'),
(0xfebcdd0a5c4342728c2a03aa6247d0a1, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 21:06:31', '2021-01-15 21:06:34'),
(0x1afb7faf122240689fb9a16ea2cdedbf, 0xa38be478c28646929a959cecacb497cd, '2021-01-15 21:06:34', '2021-01-15 21:06:38'),
(0x5da939fa546d49999b10f860dfc92122, 0x45fa22da23e048b890fedf53f8700e94, '2021-01-15 21:06:38', '2021-01-15 21:06:40'),
(0x17b87a0c7bba41ecb53eb57e1caf12ee, 0x48a8baa174714ac9ba51c309ebd04f81, '2021-01-15 21:06:40', '2021-01-15 21:06:46'),
(0xd56e44afac6541d19592602c4f0d2622, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 21:06:46', '2021-01-15 21:06:55'),
(0x579781a3c4294b1b9b722e3c3f1450ac, 0x3786bc3371be4fe19471ca23967d6148, '2021-01-15 21:06:55', '2021-01-15 21:07:11'),
(0x40b04b7337ee45c58be0b96f0965e28c, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 21:07:11', '2021-01-15 21:07:36'),
(0x255762b828d54ffcbdfb0492b701d41a, 0x8fbc89dab4e84799ad671edc9fd7170a, '2021-01-15 21:07:36', '2021-01-15 21:43:39'),
(0xce3cdadb2ab0430eb8440d92357f3d27, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 21:43:39', '2021-01-15 21:43:47'),
(0x3934a49e37064ee8a4104f96a04e52eb, 0x8fbc89dab4e84799ad671edc9fd7170a, '2021-01-15 21:43:47', '2021-01-15 21:43:49'),
(0x28fbfa40db134eb7a35fa5555ec928b6, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 21:43:49', '2021-01-15 21:57:39'),
(0x7e4792c417a5482b9821b2b3d29e4546, 0x8fbc89dab4e84799ad671edc9fd7170a, '2021-01-15 21:57:39', '2021-01-15 21:57:54'),
(0x4d15e57bc490449db2eb5ebcab6ce3a3, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 21:57:54', '2021-01-15 22:09:57'),
(0xa8e2270b85474598bfdf4e11382835da, 0x8fbc89dab4e84799ad671edc9fd7170a, '2021-01-15 22:09:57', '2021-01-15 22:09:59'),
(0x3a181c8002044e49ab562aedae212878, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 22:09:59', '2021-01-15 22:10:06'),
(0x6b80096af0b84f629b086e836a98173f, 0x1fa43a30482f4745adf8f8264d90ac26, '2021-01-15 22:10:06', '2021-01-15 22:10:08'),
(0x55ee7b3d1c4f440db8be5a0f8a2339a9, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 22:10:08', '2021-01-15 22:10:56'),
(0x7f200e8e5420478187c297ab46a3cd5f, 0x1fa43a30482f4745adf8f8264d90ac26, '2021-01-15 22:10:56', '2021-01-15 22:10:57'),
(0xf0badd1faf374d038948eac11424e83a, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 22:10:57', '2021-01-15 22:11:02'),
(0x94ed7808cf0b4455bd61f42b3e3dbaca, 0x5ad20f4b9c8d4993a0459d0f7f07fc0a, '2021-01-15 22:11:02', '2021-01-15 22:12:03'),
(0x65a836ae308743678a4c6670eb20125b, 0xac2ec6bc86714c3cb55ff9a819ad4aab, '2021-01-15 22:12:03', '2021-01-15 22:35:25'),
(0x5bcfbae8a3034500898ea64902de5c38, 0x9c729f4b4bd84c879212ba4cbaaa963b, '2021-01-15 22:35:25', '2021-01-15 23:01:05'),
(0xc9278d12de5a4508b16eadbd42a578ce, 0x7be98828267a4ba9bbc84d0bee038250, '2021-01-28 03:30:48', '2021-01-28 03:30:49'),
(0x507afd94f24547aab5efe0a1fe7b62d9, 0x9a60d31229b144d89f037e8a70156203, '2021-01-28 03:30:49', '2021-01-28 03:31:07'),
(0x0be1c9d8330649f3af1aa516c460ee82, 0x01574df1124747d0b03b7c50fff5e867, '2021-01-28 03:31:07', '2021-01-28 03:31:13'),
(0x2f6c232314e448adb618d44b8f7ed608, 0x9a60d31229b144d89f037e8a70156203, '2021-01-28 03:31:13', '2021-01-28 03:32:21'),
(0xabbcdfee3c9c4ff7b5840e8513930249, 0x2cbf6ed461024173b6907e2b2902c239, '2021-01-28 03:32:21', '2021-01-28 03:32:26'),
(0x1a025b088a5f48cf8ae20d5b617153bc, 0x1f71efecedc141fa84284fef57d7c23c, '2021-01-28 03:32:26', '2021-01-28 03:32:29'),
(0xc39c6bba44964f1083f92fa255073d54, 0xdb863a1091ee43f2baf3b3efe8498382, '2021-01-28 03:32:29', '2021-01-28 03:32:32'),
(0x92bebed65d4740acbf3c02d407d269de, 0xa405435f1cf54550b2fb396b6314f8cb, '2021-01-28 03:32:32', '2021-01-28 03:32:34'),
(0xccf7aa5290894cfbab7edc2c16dab514, 0x437cce1179084a0182935aa2f5b74923, '2021-01-28 03:32:34', '2021-01-28 03:32:34'),
(0x9c7665fabd01455199542459c55cbffd, 0x4ef751fb7361424eaf18e999cfd4481d, '2021-01-28 03:33:51', '2021-01-28 03:34:34'),
(0xda3f8e3ccb694d13b7050e37b8e049e7, 0x57fe57945c0f4981a6248f1f03d4a1d1, '2021-01-28 03:34:34', '2021-01-28 03:34:40'),
(0x8b914792a6944c9cac880c82328d7f5b, 0x6a8b0f630abe4060a679aee50164fa87, '2021-01-28 03:34:40', '2021-01-28 03:35:08'),
(0xb4c6f4b999db4cf0894d2ffe02bacba5, 0x97820623191047b98e9af511fe9b5536, '2021-01-28 03:35:08', '2021-01-28 03:35:10'),
(0xc044f3808554447db3a8acbab7116d6e, 0x6a8b0f630abe4060a679aee50164fa87, '2021-01-28 03:35:10', '2021-01-28 03:35:13'),
(0x9401592a536543e8be9825246520fcf4, 0x79bf9344dac546dbbb8f2b8a2887fec3, '2021-01-28 03:35:13', '2021-01-28 03:35:15'),
(0x0b92c4467c3647e0a00a7ce1afab13f1, 0x6a8b0f630abe4060a679aee50164fa87, '2021-01-28 03:35:15', '2021-01-28 03:35:27'),
(0x2a65bf5c1ef4466eabaa30698a14c260, 0xb161c89ffc674380a2092c5c48394c59, '2021-01-28 03:35:27', '2021-01-28 03:35:28'),
(0xaec885605e9143129989c126a86fc8d8, 0x6a8b0f630abe4060a679aee50164fa87, '2021-01-28 03:35:28', '2021-01-28 03:35:31'),
(0x71150a585ce04fd9a29ee246ae1bff5b, 0x1a9188693564458682bd0fa8eaacd1c6, '2021-01-28 03:35:31', '2021-01-28 03:35:33'),
(0xebfdb9f88f2d45e7bc914bc1fb68b36d, 0xa0a21c37e4c74e51821792a89782c19a, '2021-01-28 03:35:33', '2021-01-28 03:35:34'),
(0x68c011ab1bcc4d669904778d5c73578a, 0x6a8b0f630abe4060a679aee50164fa87, '2021-01-28 03:35:34', '2021-01-28 03:35:37'),
(0x95d8e0277a6f403a8e92c87632d16de9, 0xd4e914ccb8004bb2ac15d1b14fefbafe, '2021-01-28 03:35:37', '2021-01-28 03:35:39'),
(0x97f697e2be664ca4988e9ea382cba008, 0x6a8b0f630abe4060a679aee50164fa87, '2021-01-28 03:35:39', '2021-01-28 03:39:41'),
(0x3b67e26946be41c99e5186dbc68aa9b2, 0xc190001e156f4a558acdba4ba3959ab2, '2021-01-28 03:39:41', '2021-01-28 03:39:41'),
(0x97fcfd470eff4b0082a8798bdca4e638, 0x92d94a06d1c748bfbe2b883b439ed856, '2021-01-28 03:40:12', '2021-01-28 03:40:13'),
(0x2aa2f66976714ea698e6b3d9594f0465, 0x42dd78fc408044e2ac3cfe33b86fe72a, '2021-01-28 03:40:13', '2021-01-28 03:40:17'),
(0xa37a72ad20104d80bef72c0cf10ed7f2, 0xb7cf07be3a1844309c2d99bd1d56e2d9, '2021-01-28 03:40:17', '2021-01-28 03:40:25'),
(0xef37dc12ea674432be74cb675236ad24, 0x9dab3dfb70c94f09a24560d532dabc8f, '2021-01-28 03:40:25', '2021-01-28 03:41:28'),
(0x4b37e2b052984455b94443b11ce8dc45, 0x2ca29fb0ff684109a75a2102aeae7ccb, '2021-01-28 03:41:28', '2021-01-28 03:41:39'),
(0xc6c1df15d8f6480e8a727f67dd439d12, 0x42dd78fc408044e2ac3cfe33b86fe72a, '2021-01-28 03:41:39', '2021-01-28 03:41:39'),
(0xf88eb04ea2734151ac7e3613c33ab226, 0xbc469d61abd64932b73d4dfbd0d3a389, '2021-01-28 10:30:01', '2021-01-28 10:30:02'),
(0xc9ffecf2aaad4e65abf3c97600e9b225, 0x3e5622e26067475b9b8a33eb07042980, '2021-01-28 10:30:02', '2021-01-28 10:30:07'),
(0x530cdc64e79d4eac8de259004b020134, 0xa5f10717da62438294c9b652e18338eb, '2021-01-28 10:30:07', '2021-01-28 10:30:22'),
(0xbb2c8765502e4e95a8d07298679e4752, 0x200910d5c4da4d6988d5bec8e0e1ee93, '2021-01-28 10:30:22', '2021-01-28 10:35:57'),
(0x3a62f28eee1541c894e480325b7532e8, 0x3e5622e26067475b9b8a33eb07042980, '2021-01-28 10:35:57', '2021-01-28 10:35:57'),
(0x8c6992cc21504842962b483ef3bac982, 0xcca3ffc17f684a06ab69d102001b05e4, '2021-01-28 10:38:46', '2021-01-28 10:38:47'),
(0xc26ea580d885459798479ee3b7c91c7e, 0x4941c42c7c3b4b7cbfa56e882c45d3a3, '2021-01-28 10:38:47', '2021-01-28 10:38:51'),
(0x278c7ac1c0744b6da8b8e5692def739e, 0x6b0752986e3444188872b44ab8134280, '2021-01-28 10:38:51', '2021-01-28 10:39:08'),
(0x165292edb6994b86ac2f7138e61dde2d, 0xce7d14ecd7a9450fbf4f7ed20250fc09, '2021-01-28 10:39:08', '2021-01-28 10:39:10'),
(0xbb0f68e70e4e4d3384032a33442a8759, 0x8f1a77ad7bca4a54b6dff91165981f8b, '2021-01-28 10:39:10', '2021-01-28 10:43:01'),
(0xa1fa9a6a1c014889811b654157575381, 0xce7d14ecd7a9450fbf4f7ed20250fc09, '2021-01-28 10:43:01', '2021-01-28 10:43:06'),
(0x42cb1e7175dd438bb18e3ce1fc01442f, 0x94d2302dabe749c3bee766a8c6d1a22f, '2021-01-28 10:43:06', '2021-01-28 10:43:19'),
(0x30a5e9df7b6c4d169fd7205afa62ffb5, 0x4941c42c7c3b4b7cbfa56e882c45d3a3, '2021-01-28 10:43:19', '2021-01-28 10:43:19'),
(0xff7e2fcd8e7240b2b3d32d92bbf6d148, 0x955de16c7fad4d768a813be504b975fb, '2021-01-28 11:54:50', '2021-01-28 11:54:54'),
(0x840a9f5ddf194ed9a052bb374d207525, 0x3fb5695fdd2c4c57b6c65a4e718df33e, '2021-01-28 11:54:54', '2021-01-28 11:54:55'),
(0xd7757ca9e7f04c64bdab91f00a0ea057, 0xe9d54ba364304a879ec181d0005c2965, '2021-01-28 11:54:55', '2021-01-28 11:54:59'),
(0x916aaaf3630d415383e910fcff80624c, 0x2923dc85d46341a4a33e7e0945905b3e, '2021-01-28 11:54:59', '2021-01-28 11:55:01'),
(0xe689782b89d04eb8a591abc3d83370b4, 0x1fbf43ca3507488295c1d0182d57c49a, '2021-01-28 11:55:01', '2021-01-28 11:55:02'),
(0xb1ce13bc293a44a7bb5c0acd2f42abbf, 0x955de16c7fad4d768a813be504b975fb, '2021-01-28 11:55:02', '2021-01-28 11:55:11'),
(0xe1ee7983c922474fbd924b41f3aadff6, 0xd3a9312f4ada4046b774d483693a570c, '2021-01-28 11:55:11', '2021-01-28 11:55:19'),
(0xca2fab0d14154a878b2b0b342f6a821f, 0x955de16c7fad4d768a813be504b975fb, '2021-01-28 11:55:19', '2021-01-28 11:55:25'),
(0xc9e7115d7d1b45a2b70a541989c8aa6c, 0xbc82ce5d2fc640cd87aee91eb074e2c9, '2021-01-28 11:55:25', '2021-01-28 11:56:09'),
(0x604032667fa5413e9faefa3140a806e1, 0xb323c58bc8084ace8c7bdac20f936822, '2021-01-28 11:56:09', '2021-01-28 11:56:12'),
(0x1fce15cd64734a379d66dd4af4ccc0e8, 0x780eb663867f489d94411635c535d170, '2021-01-28 11:56:12', '2021-01-28 11:57:15'),
(0xe8f7229433b04eaba8b7fd950617ecfa, 0xaaff84013e5944e6a6ad56185fc28de4, '2021-01-28 11:57:15', '2021-01-28 11:57:17'),
(0xd186bcf52bf44e60be56c763890f8669, 0x780eb663867f489d94411635c535d170, '2021-01-28 11:57:17', '2021-01-28 11:57:20'),
(0x304977466a1b467686ef27e01c39e7cb, 0xdadb191a1bd640b5809a72e0113ebdb7, '2021-01-28 11:57:20', '2021-01-28 11:57:23'),
(0xad0e72cc99ab4b8da8d5e0217fae0117, 0x780eb663867f489d94411635c535d170, '2021-01-28 11:57:23', '2021-01-28 11:57:30'),
(0x279d83edf9224c70ba3744a2337c1ee5, 0xbc82ce5d2fc640cd87aee91eb074e2c9, '2021-01-28 11:57:30', '2021-01-28 11:57:31'),
(0x5395bfcd610b49b3b1d41c490923f2e1, 0x955de16c7fad4d768a813be504b975fb, '2021-01-28 11:57:31', '2021-01-28 11:57:35'),
(0x63cd7da71dc24c149c1a55048885173d, 0x5bbb941409ba41db87145802d56b84b8, '2021-01-28 11:57:35', '2021-01-28 11:57:38'),
(0xd5dfe0e34b614ff58b096230fd3ec539, 0x955de16c7fad4d768a813be504b975fb, '2021-01-28 11:57:38', '2021-01-28 11:57:44'),
(0xb1c52456bb2e49d88a08869a7cd5cf03, 0x02c45f6ba2dc4643a8a45d03acf64964, '2021-01-28 11:57:44', '2021-01-28 11:58:01'),
(0xd4720b5be39842d9bd8e9d4c7128dec6, 0x1fbf43ca3507488295c1d0182d57c49a, '2021-01-28 11:58:01', '2021-01-28 11:58:01'),
(0xed2ae9ce58454a8392561151782a1935, 0x76332a6ae006405a925b20bb28c44d05, '2021-01-28 11:59:21', '2021-01-28 11:59:22'),
(0xdf8e45370ebb4d82823db67553594f70, 0x6eb953a3bb6740259cd5c56b8cdb824d, '2021-01-28 11:59:22', '2021-01-28 11:59:23'),
(0x6ac2368b6d1046228c91fa87058ddc16, 0x89941cf87a5c48e7a434fd129932c97f, '2021-01-28 11:59:23', '2021-01-28 11:59:25'),
(0x048eb7d927c44e7182a849a505d77ffa, 0x8a493e56c055436eba8da952c0ac8070, '2021-01-28 11:59:25', '2021-01-28 11:59:27'),
(0x49e5c6804990457b8d9035fa17e018c3, 0x89941cf87a5c48e7a434fd129932c97f, '2021-01-28 11:59:27', '2021-01-28 11:59:28'),
(0x9f871b23aaf04f1a91c5efc9d2f00141, 0x63c0cacb59a1419badb5e3bc54d3d42b, '2021-01-28 11:59:28', '2021-01-28 11:59:33'),
(0xcc9b75e6eec341e7abbcfdcf34c063c1, 0x6d80cc7d2612480ba91aebae6d34deb8, '2021-01-28 11:59:33', '2021-01-28 12:00:22'),
(0xef9ff16b85b643c18604b4d9c96b08e0, 0x89941cf87a5c48e7a434fd129932c97f, '2021-01-28 12:00:22', '2021-01-28 12:00:24'),
(0xe6a0b74a820d49bf9616a5f7eebf4955, 0x63c0cacb59a1419badb5e3bc54d3d42b, '2021-01-28 12:00:24', '2021-01-28 12:00:27'),
(0xab94d37d4a11485082f468bd98cafe23, 0xe276314f5d3c4b62bd130a5e8805d271, '2021-01-28 12:00:27', '2021-01-28 12:01:02'),
(0xec14ffb85351472b99f5f7bfa0bc5d66, 0x6eb953a3bb6740259cd5c56b8cdb824d, '2021-01-28 12:01:02', '2021-01-28 12:01:04'),
(0xc34ad116ad7f48a8b6f67c6f0cbb586f, 0x23ac468c34904223882048b5831dbde9, '2021-01-28 12:01:04', '2021-01-28 12:01:04'),
(0x3bea96f2a7564f6ca8465b9a1c2eba5f, 0xf5d6604c76304798bdef66693f102960, '2021-01-28 12:12:22', '2021-01-28 12:12:24'),
(0x3cdc34031866483982b482f51c308ccf, 0x557d9d8cb58b46bcb9b00ef83aba6927, '2021-01-28 12:12:24', '2021-01-28 12:13:06'),
(0x04bf79f7f66f43bc83ac4d6a440ba754, 0xc82aa04204114de081f27a79996fc4b8, '2021-01-28 12:13:06', '2021-01-28 12:13:13'),
(0x714c5592f7ac478eb7445199a50e554b, 0xc267f0dc6f4a4242a9eedabc4a2b1127, '2021-01-28 12:13:13', '2021-01-28 12:13:59'),
(0x37218c091aa84d508efd4d7306a59cc5, 0x6abd1d13a27a457ba845929dd8889c46, '2021-01-28 12:13:59', '2021-01-28 12:14:03'),
(0xc2fd8dc8de744736be9806f68969bdf1, 0xc267f0dc6f4a4242a9eedabc4a2b1127, '2021-01-28 12:14:03', '2021-01-28 12:14:16'),
(0x07c152e072b144df9ab8e1be71ef3da8, 0x44d64f8a21d844ea8e480d0ab440ed3f, '2021-01-28 12:14:16', '2021-01-28 12:14:53'),
(0x67ec3da0f517415085a2acfa67495a69, 0xc267f0dc6f4a4242a9eedabc4a2b1127, '2021-01-28 12:14:53', '2021-01-28 12:15:07'),
(0x73f6c240fea940ab901b711e463f9385, 0x557d9d8cb58b46bcb9b00ef83aba6927, '2021-01-28 12:15:07', '2021-01-28 12:15:07'),
(0x9f32ccb2ce304acca0567fef5ecf09eb, 0xe40c91cb9bd34a95ac11f35130abb744, '2021-01-28 12:31:49', '2021-01-28 12:31:50'),
(0x5ed7822927ca433db7408960641f04f5, 0x7b97ec98254b46e1ad88a32983fd581e, '2021-01-28 12:31:50', '2021-01-28 12:31:53'),
(0x0b471e0118384ee0b6822eb01d9e642d, 0x1c8214d53f1c4558bea713ea0f9b31e6, '2021-01-28 12:31:53', '2021-01-28 12:31:54'),
(0x703cd29bdf89452d86582122a3515b12, 0x6ee09a80abd24d81b902df2cf078c6c0, '2021-01-28 12:31:54', '2021-01-28 12:31:57'),
(0x3fe4654b08dc4fd8b419f9f9521e8f18, 0x1c8214d53f1c4558bea713ea0f9b31e6, '2021-01-28 12:31:57', '2021-01-28 12:31:58'),
(0xc08aca18ac674eee896ce9233a493418, 0x1499ec87f55f4a089c518af47525199c, '2021-01-28 12:31:58', '2021-01-28 12:32:01'),
(0x5a78f035e2ef41248348f857c6e5e373, 0x1c8214d53f1c4558bea713ea0f9b31e6, '2021-01-28 12:32:01', '2021-01-28 12:32:04'),
(0x5dcd0224a9d14177b7fdcb472dda017c, 0x1a1cfa6e980547ab83443b5325fe6cb7, '2021-01-28 12:32:04', '2021-01-28 12:32:06'),
(0x1f23fa959de34b1ba5d83856bd3e7320, 0x21b6b67332a848d4aa01ad7ef1fadcbc, '2021-01-28 12:32:06', '2021-01-28 12:32:32'),
(0xca83da4b2928443288fa386c24596b6e, 0x1c8214d53f1c4558bea713ea0f9b31e6, '2021-01-28 12:32:32', '2021-01-28 12:32:34'),
(0x9cb8c4943d1a497c8bde36ec2a9224f4, 0x39067525936a460eba7692aa11d0b066, '2021-01-28 12:32:34', '2021-01-28 12:33:02'),
(0x81f3d06fc02c46be832418221dbe4cca, 0x1c8214d53f1c4558bea713ea0f9b31e6, '2021-01-28 12:33:02', '2021-01-28 12:34:57'),
(0x3b1212da1e1f4b85a8578db4da0f1c2f, 0x574ca4d9d39c47639117f945ded61511, '2021-01-28 12:34:57', '2021-01-28 12:35:00'),
(0xaf95e933a7654481a6af51069ccb7803, 0x0e0640b0477a491395afc89bde9f0a2c, '2021-01-28 12:35:00', '2021-01-28 12:35:03'),
(0x40d4bd1cf64c4d0890d28a05813781eb, 0x90fb06040b7e4d9d9ce33bdb2965be90, '2021-01-28 12:35:03', '2021-01-28 12:35:08'),
(0x158d09fbd91e49fb9755153cda3e6e9c, 0x1c8214d53f1c4558bea713ea0f9b31e6, '2021-01-28 12:35:08', '2021-01-28 12:35:15'),
(0xe76a907cc40d4de595db3408a236f6fc, 0x7b97ec98254b46e1ad88a32983fd581e, '2021-01-28 12:35:15', '2021-01-28 12:35:15'),
(0x539e8eabd1984610a224520973091eed, 0x41cbcc9486da46a3bb03edc7e71b3d1f, '2021-01-28 12:02:17', '2021-01-28 12:02:46'),
(0x59d55568fd1e41019a7c730c31de3190, 0x4f3812c662ce4d7ba90cf2ab5fba6977, '2021-01-28 12:02:46', '2021-01-28 12:02:46'),
(0xdee1db00f6eb4dfba21205f3428f0c45, 0x95797fc913ea46efb76bff5e3ced0967, '2021-01-28 12:02:46', '2021-01-28 12:02:49'),
(0xf277871ef2684df79c946f64637fcc03, 0x4f3812c662ce4d7ba90cf2ab5fba6977, '2021-01-28 12:02:49', '2021-01-28 12:02:52'),
(0x18d54d3210694a17a8f9af14aa32a71c, 0x1c0185fcda6b490bb1c576efb0d3643f, '2021-01-28 12:02:52', '2021-01-28 12:02:54'),
(0xc4569876590d49528d26c9ac273f3c96, 0x4f3812c662ce4d7ba90cf2ab5fba6977, '2021-01-28 12:02:54', '2021-01-28 12:03:08'),
(0xa12d3a3fd98a4055b289617e21eef1f2, 0x269c371f5e7b410189dad27fee11a364, '2021-01-28 12:03:08', '2021-01-28 12:03:27'),
(0x641cbb2f0edf4b85ad78691b8328bc5c, 0x4f3812c662ce4d7ba90cf2ab5fba6977, '2021-01-28 12:03:27', '2021-01-28 12:03:51'),
(0xc79a32667f714d8f85a8d8aafb469195, 0x84cc2244dc2347798d2f1252348c79b8, '2021-01-28 12:03:51', '2021-01-28 12:03:53'),
(0x42e316789c044753adcda0e1be89b6de, 0xaed67f98169b4251b7e4d4a59d9d3f8b, '2021-01-28 12:03:53', '2021-01-28 12:03:53'),
(0x1219c76b1c1a465eac828da794f40ced, 0x9dfa068e27fc47cba841e5e489dcd3b4, '2021-01-28 12:36:48', '2021-01-28 12:36:48'),
(0x706d79090dc541dcab8b803056e59fff, 0x2f8fbe54f3254748b48a772842669fe7, '2021-01-28 12:36:48', '2021-01-28 12:36:50'),
(0x5c16e04cec7742feac63c272b8d0b870, 0x19d111544f014b1994e4f61795298df2, '2021-01-28 12:36:50', '2021-01-28 12:37:13'),
(0x3675b01b6c4c424c95e1ec49253f6b2f, 0xdeeee00afecd49119ea605668c473ea9, '2021-01-28 12:37:13', '2021-01-28 12:37:37'),
(0xaa73af22157d4d9eabe9a7545954f085, 0x2f8fbe54f3254748b48a772842669fe7, '2021-01-28 12:37:37', '2021-01-28 12:37:37'),
(0x79714e6591e747c0a072d8e0352a960e, 0x75a333fa11bb4a51bea705db420b02b6, '2021-01-28 12:41:28', '2021-01-28 12:41:29'),
(0x17bdfeaf15a444ea8bc16ef203487bb1, 0xd9895d99cc39414db987fbc6d63a39ff, '2021-01-28 12:41:29', '2021-01-28 12:41:31'),
(0x7575101757b9436aa72ce68e28258f9a, 0x917e924c2e5747bda80b72c3deb34a75, '2021-01-28 12:41:31', '2021-01-28 12:41:31'),
(0x53c85411edca4de48382af03b770b2f5, 0x9ad031df870c4e9f8c029751a1c26445, '2021-01-28 12:43:28', '2021-01-28 12:43:29'),
(0x7ff3938da98f4d18abb7d1444a5193c3, 0xdb754a772cb74107a167539e0c13cc86, '2021-01-28 12:43:29', '2021-01-28 12:43:32'),
(0xc58ff5c177d548378ddc2d2fece0d6ac, 0x1c31741f3ab94b3bbcff08c3fc7ffbaf, '2021-01-28 12:43:32', '2021-01-28 12:43:32'),
(0x2a783432f1194faaab4ce3eee176036c, 0xa6fdcdd852d34201a19a202dfe1da889, '2021-01-28 12:43:32', '2021-01-28 12:44:00'),
(0x740d98d5823c421ab545cf06018f11f4, 0xdb754a772cb74107a167539e0c13cc86, '2021-01-28 12:44:00', '2021-01-28 12:44:03'),
(0xa6b175fccc744dc195672d304701de2b, 0x55c90497dd1a47f7b6c3627b1e310498, '2021-01-28 12:44:03', '2021-01-28 12:44:03'),
(0xf76f27a4c4184421be151bcbf4a8ce5d, 0x530d8237a81345b5b7c578707bd237f3, '2021-01-28 12:53:39', '2021-01-28 12:53:40'),
(0x5cdee778e6c84c7a98d02b630043fcef, 0x1e918d2794a140dc95f87b61a91de2f4, '2021-01-28 12:53:40', '2021-01-28 13:16:22'),
(0x9ddfa46aa53b4e2088defa227356aea1, 0xe14d38bfb70d436ab7a1a1c3f04c6e3e, '2021-01-28 12:49:06', '2021-01-28 12:49:07'),
(0xf6fc816a8c034a25803aed987c768dc4, 0x03c218016ea3441591e17b2950b80096, '2021-01-28 12:49:07', '2021-01-28 12:52:45'),
(0xa90d196da35f4a9a91ae261641f960fa, 0xa18b89a79ecb43eb9abd41c8c8ee5991, '2021-01-28 12:52:45', '2021-01-28 12:52:46'),
(0x26e8c69ac02b4deb8fda5bbbafe0f1ce, 0x7f03314a1c454223977d3869c1e69ce3, '2021-01-28 12:52:46', '2021-01-28 12:52:51'),
(0x6d50415517964e1e827242e70255827e, 0x41a6ec74352349999da727e0e97c7e5f, '2021-01-28 12:52:51', '2021-01-28 12:52:54'),
(0x32385313d468408480ef2f680f7be2d3, 0x8fe1a4c1cf394b65a3a1b466cd298c14, '2021-01-28 12:52:54', '2021-01-28 12:52:55'),
(0xd21ba76692ac4d2190c2fc8a4c7da6ea, 0x41a6ec74352349999da727e0e97c7e5f, '2021-01-28 12:52:55', '2021-01-28 12:52:58'),
(0x9a8d3150af124913a097ca3becbcf6af, 0x7ddacdcc2ba449fa98f0751d06c3f9ab, '2021-01-28 12:52:58', '2021-01-28 12:52:59'),
(0xe6fe133a886c45c1b25f230dded61b7a, 0x41a6ec74352349999da727e0e97c7e5f, '2021-01-28 12:52:59', '2021-01-28 12:53:03'),
(0x2a7e4a28586a4af9b537f26595ce48a8, 0x7f03314a1c454223977d3869c1e69ce3, '2021-01-28 12:53:03', '2021-01-28 12:53:05'),
(0xcb02199f6fcd4d0ea46bd7573539285e, 0xaf2b0e9dabb84a4c86f0206c691e5312, '2021-01-28 12:53:05', '2021-01-28 12:53:05'),
(0xc940414e11624dae9898a48bb66a02ff, 0x3783a9d230104a2ba79cfae4f2baaad8, '2021-01-28 12:56:46', '2021-01-28 12:56:48'),
(0x69a3e9dbe74b45c0b3b8c1b904024d48, 0x9710282a9e644902a28b97ac9116dec4, '2021-01-28 12:56:48', '2021-01-28 12:56:51'),
(0x6da3bd89102141f8a854d72f8a5fba37, 0x864155301f87455681259453d7339757, '2021-01-28 12:56:51', '2021-01-28 12:56:57'),
(0xa10a51024a8d40efae2b0097ddeda1b9, 0xb09d2629428744478a22c70c8647ce55, '2021-01-28 12:56:57', '2021-01-28 12:57:17'),
(0x9efd1b40702547cca134f1ba4af3fe48, 0x864155301f87455681259453d7339757, '2021-01-28 12:57:17', '2021-01-28 12:57:42'),
(0x2cba9c5e6eb64e61a213ca710a470ff3, 0x9710282a9e644902a28b97ac9116dec4, '2021-01-28 12:57:42', '2021-01-28 12:57:42'),
(0x53f89f7a635642c5be508f9bdae0de8c, 0x3719e65ce036451ebe5be6bfdf295737, '2021-01-28 13:00:05', '2021-01-28 13:01:36'),
(0xa3590dc8db314265bf870e50ed83d748, 0x2c00fbace80b45b5aee1a238fa656c88, '2021-01-28 13:01:36', '2021-01-28 13:02:57'),
(0xd3dfb9b9ec0041c59d2b33b982d6a3aa, 0x50b52e6681204895857c529e83373193, '2021-01-28 13:02:57', '2021-01-28 13:02:58'),
(0x57cb0a0320c5480285886be234ead350, 0x2d387a261a354bea89e4c137099288ee, '2021-01-28 13:02:58', '2021-01-28 13:03:00'),
(0x19e7d1531a044d23b68824147f121cef, 0x76161bedf406413885cd7504e34f753f, '2021-01-28 13:03:00', '2021-01-28 13:03:00'),
(0xa2b65943433a4fdfa31d2979656a6efa, 0x6b0a58cf057c4ea2aed41fd96b566d74, '2021-01-28 13:36:03', '2021-01-28 13:36:05'),
(0xb64609d6c1a64d4d81466ad9bcab7e27, 0xc3ce29268bed4010a7ca7d49a13d733a, '2021-01-28 13:36:05', '2021-01-28 13:36:08'),
(0x8e3a158550304012a656bfbb66019f60, 0x9c1dbb3039104378a28ee169a4bc8c17, '2021-01-28 13:36:08', '2021-01-28 13:36:09'),
(0x3ae691429fe543c0bfe3b1462a813b32, 0xab1ac155cad64eea85509da07ebdee8a, '2021-01-28 13:36:09', '2021-01-28 13:36:10'),
(0xceb99f5f2740493d8598a1f158206c0f, 0x2176279362554be68df6ecff656241bb, '2021-01-28 13:36:10', '2021-01-28 13:36:13'),
(0xec92fa6e17284d1c982b29148ed079d0, 0x4c310df532aa4d308f6572f8069f2e30, '2021-01-28 13:36:13', '2021-01-28 13:36:17'),
(0x96dd19eade3941c2b5bb836d3b5b5472, 0x9ffd9e0bedac42939c4b5c8d3d5ce17b, '2021-01-28 13:36:17', '2021-01-28 13:36:26'),
(0x2f72ed1bd9134c028ef511be6546b15d, 0xc3ce29268bed4010a7ca7d49a13d733a, '2021-01-28 13:36:26', '2021-01-28 13:41:36'),
(0xec0a57cfdfae4024b90f44d87ab82f56, 0x64d95300da7148ed89b835b0aaf9e6a4, '2021-01-28 13:41:36', '2021-01-28 13:41:54'),
(0x9fd5f482433d4b2087b95138c3e6a817, 0xc3ce29268bed4010a7ca7d49a13d733a, '2021-01-28 13:41:54', '2021-01-28 13:45:54'),
(0x93f23c970d5e441e9a377f57b09fc319, 0xdf9f4afd5499418b8cbd23c3ea10c3c5, '2021-01-28 13:45:54', '2021-01-28 13:47:12'),
(0x36869a7f2d2b4fb2859c12fe9f5278af, 0xc3ce29268bed4010a7ca7d49a13d733a, '2021-01-28 13:47:12', '2021-01-28 13:47:13'),
(0xaaa75beea78246f6b0f8ec27452348c1, 0x5030b89a475d4258b537a8aa9151d658, '2021-01-28 13:47:13', '2021-01-28 13:47:15'),
(0x765dbba2a8b546ca83c9d6bd9e2d5144, 0xc3ce29268bed4010a7ca7d49a13d733a, '2021-01-28 13:47:15', '2021-01-28 13:47:57'),
(0x7e7b1688b7974efa9128545dc0551655, 0x9ffd9e0bedac42939c4b5c8d3d5ce17b, '2021-01-28 13:47:57', '2021-01-28 13:47:57'),
(0x6c675133011d4d5f8c481098ed4a562c, 0xd56833f63bb146f2a78e71857796d0b3, '2021-01-28 13:48:07', '2021-01-28 13:48:08'),
(0xb0cd0a7bee8548cd97e5a60762b24274, 0x43dc13a8fef5438391334b942e516cb3, '2021-01-28 13:48:08', '2021-01-28 15:25:05'),
(0xf98878f621fd4afaa7f0dddd2a59963a, 0x43dc13a8fef5438391334b942e516cb3, '2021-01-28 15:25:24', '2021-01-28 16:18:07'),
(0x4de0f75e752f42b880d37ee0b9780c0a, 0x5d94f7f0616c427780d53ac6ba2dc050, '2021-03-07 12:17:52', '2021-03-07 12:17:53'),
(0xa47d2096bdd240dca817f1f2479a40fb, 0x24a5e171ac90493aa5c54afcff6cea69, '2021-03-07 12:17:53', '2021-03-07 12:18:02');
INSERT INTO `Focus` (`Guid`, `WindowGuid`, `Started`, `Stopped`) VALUES
(0x124e30dfa1c6415e82144c676b706ef7, 0x0667edddac684c02a69bfb37ba35a944, '2021-03-07 12:18:02', '2021-03-07 12:18:03'),
(0x2f48c4d52f784f2399e2306f29eeb1ee, 0x2fc7f703b1a04ef9bf4d866c8074f61b, '2021-03-07 12:18:03', '2021-03-07 12:18:07'),
(0x571268aff04241e08642009e983063df, 0x0667edddac684c02a69bfb37ba35a944, '2021-03-07 12:18:07', '2021-03-07 13:24:31'),
(0xf10c766d155b4a9f960ca758d4681649, 0x0667edddac684c02a69bfb37ba35a944, '2021-03-07 13:24:31', '2021-03-07 13:24:40'),
(0x23ac774d68f54e9b9d4a84df7cb1afd8, 0x68f43a4780474281ba16ecc5b77c4642, '2021-03-07 13:24:40', '2021-03-07 13:57:51'),
(0xa7b044b9f1bd40bbac974a48c51530af, 0x9d13dbdfe3f745908e62eb9f368cabcf, '2021-03-07 14:03:04', '2021-03-07 14:03:08'),
(0x222e83beeea24e14b3103a8ee1f8d048, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-07 14:03:08', '2021-03-07 14:03:16'),
(0xd2ed594d28df4524a9d1119ffe3a184f, 0x9d13dbdfe3f745908e62eb9f368cabcf, '2021-03-07 14:03:16', '2021-03-07 14:03:17'),
(0x9099dbccdf93484d8eba0fb14aee695e, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-07 14:03:17', '2021-03-07 14:19:03'),
(0x00cfc7e903584a599a8d3537f87eef0a, 0x03e01128fc6a4db58b16742d03b3c571, '2021-03-07 14:19:03', '2021-03-07 14:19:13'),
(0xa6073ea6f4524207a39d30b47dde14bf, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-07 14:19:13', '2021-03-07 14:19:14'),
(0x5941c0320b8949e7ad2e095ddccb9010, 0xc2d3cb6cbd07453b8453cb5d5ad3d091, '2021-03-07 14:19:14', '2021-03-07 14:19:27'),
(0x3d0356487d314dca99146c596a8375b3, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-07 14:19:27', '2021-03-07 14:55:27'),
(0x6532738ef0094545ba3993125d6dae42, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-07 14:55:27', '2021-03-07 16:44:48'),
(0x1f3be7765eab4be89b58bed1e6e50733, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-07 16:44:48', '2021-03-07 19:22:46'),
(0x0060a7cedfc346868e4dc960c4248466, 0xe9e91c2d1b2d4a43b9407e6c7c2a5543, '2021-03-07 19:22:46', '2021-03-07 19:23:08'),
(0xc786d7116ab940efb226f16e193e0cc8, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-07 19:23:08', '2021-03-07 20:33:32'),
(0x33210a67a21b4ee3b2281517949a70fc, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-07 20:33:32', '2021-03-08 09:31:57'),
(0x130eb38d71d5475291e8f85b3a50321a, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-08 09:31:57', '2021-03-08 11:52:17'),
(0xa7068d4183dd404fbc8b006b01a86b0b, 0x1bef22cab4344186a29699cd5c41a126, '2021-03-08 11:52:17', '2021-03-08 11:52:23'),
(0x862566e949034b14a51964451cf7d137, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-08 11:52:23', '2021-03-08 18:21:36'),
(0xea1ab92c55df40509d01e6b0628a8c9b, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-08 18:21:36', '2021-03-08 19:53:31'),
(0x7966d61970474912813d8532a847e96f, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-08 19:53:31', '2021-03-08 19:53:52'),
(0x2fcebdc350c9466888306c1e8a532f71, 0xaa083b802e024194869e9365b3294f27, '2021-03-08 20:41:58', '2021-03-08 20:41:59'),
(0x0b0f032bdb4f42259f93a5be769cf548, 0xacbcf2a606a844c69b06423c9129136b, '2021-03-08 20:41:59', '2021-03-08 20:42:01'),
(0xc65c3ebad7a94b35876bf9e3e2708772, 0xb8ce7c354e1d4bbdb8d96b9a8518a2bd, '2021-03-08 20:42:01', '2021-03-08 21:11:57');

-- --------------------------------------------------------

--
-- Table structure for table `Keystroke`
--

CREATE TABLE `Keystroke` (
  `Guid` binary(16) NOT NULL,
  `WindowId` int(11) NOT NULL,
  `Key` varchar(1) CHARACTER SET utf8 NOT NULL,
  `Timestamp` int(11) NOT NULL,
  `Flags` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

-- --------------------------------------------------------

--
-- Table structure for table `Module`
--

CREATE TABLE `Module` (
  `Id` int(11) NOT NULL,
  `PathHash` binary(20) NOT NULL,
  `Size` bigint(20) DEFAULT NULL,
  `ProductVersion` varchar(20) CHARACTER SET ascii DEFAULT NULL,
  `FileVersion` varchar(11) CHARACTER SET ascii DEFAULT NULL,
  `Description` varchar(250) CHARACTER SET utf8 DEFAULT NULL,
  `Icon` blob DEFAULT NULL COMMENT 'not used anywhere'
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Module`
--

INSERT INTO `Module` (`Id`, `PathHash`, `Size`, `ProductVersion`, `FileVersion`, `Description`, `Icon`) VALUES
(1, 0xea77b6c8a696b0030265e3d6c8a055d0a68da61a, 5308928, '3.0.5577.0', '3.0.3.0', 'File and archive manager', NULL),
(2, 0x869c1ea271cbe1ad0a6c54088c83eb651106467e, 4592136, '10.0.19041.488', '10.0.10.0', 'Windows Explorer', NULL),
(3, 0xc09780da58387d8466ae4a2c56a59dba04e35a44, 3117368, '10.0.19041.488', '10.0.10.0', 'Search application', NULL),
(4, 0x42cc0bdfb1291ece1de8f5aa7e431649f9c0e182, 165888, '10.0.19041.1', '10.0.10.0', 'Notepad', NULL),
(5, 0xfc30485185f0eed50f5768100fe2ba80d4174b63, 964264, '10.0.19041.1', '10.0.10.0', 'Task Manager', NULL),
(6, 0xf5200eafd3ad904629cbb0f87a78a3c7211081fe, 2882440, '85.0.564.70', '85.0.85.0', 'Microsoft Edge', NULL),
(7, 0x43d3a507fe02bd06662fc47111d93f6435519d1c, 1411072, '10.0.19041.488', '10.0.10.0', 'Microsoft Management Console', NULL),
(8, 0x05382cf797e88f1be60900e46cf41c24c942120c, 156104, '1.3.35.451', '1.3.1.3', 'Google Installer', NULL),
(9, 0x7463d773fb0443dccfb16d5e52709be90d95c110, 156104, '1.3.35.451', '1.3.1.3', 'Google Installer', NULL),
(10, 0xe0a1343df440a8ce94f9598c7edd73105f6891ec, 156104, '1.3.35.451', '1.3.1.3', 'Google Installer', NULL),
(11, 0x3e4d1a088c1f6d498c84f3c86de73ce49f82a104, 2169840, '86.0.4240.75', '86.0.86.0', 'Google Chrome', NULL),
(12, 0xdf6d74b828b5c70fa0de6683c74b60caf22f8cb0, 1652536, '10.0.19041.423', '10.0.10.0', 'Windows Shell Experience Host', NULL),
(13, 0xba375587a90a0775daa248cd429fd519eb98b2c1, 476648, '1.0.0.0', '1.0.1.0', 'Firefox Installer', NULL),
(14, 0xaead3483b5e3a557227b77554c4d4739fd53e90f, 599248, '81.0.1.0', '81.0.81.0', 'Firefox', NULL),
(15, 0x6fcded8bccda6c9528dee5bfff69d40ae3179266, 0, '10.0.19041.1', '10.0.10.0', 'Application Frame Host', NULL),
(16, 0x36c55a7413178170f48727ffcbfa1dd4328d7724, 110801864, '72.6.119.60948', '72.6.72.6', 'Messenger', NULL),
(17, 0x544877ba7a8ca2e3caa2d463a654badeff1f208b, 107368, '10.0.19041.423', '10.0.10.0', 'Pick an app', NULL),
(18, 0xf5200eafd3ad904629cbb0f87a78a3c7211081fe, 2914704, '86.0.622.38', '86.0.86.0', 'Microsoft Edge', NULL),
(19, 0x230bcf60db7d0cb4cd2c9b8ddc256c7653fa4e36, 82944, '10.0.19041.1', '10.0.10.0', 'Change Computer Settings', NULL),
(20, 0x869c1ea271cbe1ad0a6c54088c83eb651106467e, 4708328, '10.0.19041.746', '10.0.10.0', 'Windows Explorer', NULL),
(21, 0xdf6d74b828b5c70fa0de6683c74b60caf22f8cb0, 1657672, '10.0.19041.610', '10.0.10.0', 'Windows Shell Experience Host', NULL),
(22, 0x6fcded8bccda6c9528dee5bfff69d40ae3179266, 0, '10.0.19041.746', '10.0.10.0', 'Application Frame Host', NULL),
(23, 0xc09780da58387d8466ae4a2c56a59dba04e35a44, 3124536, '10.0.19041.546', '10.0.10.0', 'Search application', NULL),
(24, 0x43d3a507fe02bd06662fc47111d93f6435519d1c, 1411072, '10.0.19041.746', '10.0.10.0', 'Microsoft Management Console', NULL),
(25, 0x779f38c2348ad937e7e8a9e023205e3f98240c42, 8754120, '2.2.0.174', '2.2.2.2', 'ActivityMon Setup Wizard', NULL),
(26, 0xfc30485185f0eed50f5768100fe2ba80d4174b63, 964792, '10.0.19041.746', '10.0.10.0', 'Task Manager', NULL),
(27, 0xcf6c7b902759b2b0c63d3e620daab7eab64893e5, 8756680, '2.2.0.174', '2.2.2.2', 'ActivityMon Setup Wizard', NULL),
(28, 0xf5200eafd3ad904629cbb0f87a78a3c7211081fe, 3077536, '88.0.705.53', '88.0.88.0', 'Microsoft Edge', NULL),
(29, 0x7b5442fcd38b811731b0e31a4674ad9526cc002c, 751528, '16.8.30907.101', '16.8.16.8', 'Microsoft Visual Studio 2019', NULL),
(30, 0x1592b9e5ca3a746b5ee74113ea946f3ddb8cd7be, 2242664, '87.0.4280.141', '87.0.87.0', 'Google Chrome', NULL),
(31, 0x74775c5cda8ab046049b8e6b58b8275d9e85c09c, 8755656, '2.2.0.174', '2.2.2.2', 'ActivityMon Setup Wizard', NULL),
(32, 0x869c1ea271cbe1ad0a6c54088c83eb651106467e, 4704744, '10.0.19041.844', '10.0.10.0', 'Windows Explorer', NULL),
(33, 0x0a6f630edca2d0e2101b09d3969f4c0fcf309252, 8761800, '2.2.0.176', '2.2.2.2', 'ActivityMon Setup Wizard', NULL),
(34, 0x651b3e6a029a1dc8e757c1d6693d9201eea3b04f, 8786376, '2.2.0.176', '2.2.2.2', 'ActivityMon Setup Wizard', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `OS`
--

CREATE TABLE `OS` (
  `Id` tinyint(4) NOT NULL,
  `Name` varchar(10) CHARACTER SET ascii NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `OS`
--

INSERT INTO `OS` (`Id`, `Name`) VALUES
(1, 'win'),
(2, 'macosx');

-- --------------------------------------------------------

--
-- Table structure for table `OSArchitecture`
--

CREATE TABLE `OSArchitecture` (
  `Id` int(11) NOT NULL,
  `Name` varchar(10) CHARACTER SET ascii NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `OSArchitecture`
--

INSERT INTO `OSArchitecture` (`Id`, `Name`) VALUES
(1, 'x86'),
(2, 'Itanium'),
(3, 'x64'),
(4, 'arm64');

-- --------------------------------------------------------

--
-- Table structure for table `OSRole`
--

CREATE TABLE `OSRole` (
  `Id` tinyint(4) NOT NULL,
  `Name` varchar(10) CHARACTER SET ascii NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `OSRole`
--

INSERT INTO `OSRole` (`Id`, `Name`) VALUES
(1, 'wrk'),
(2, 'ser'),
(3, 'dc');

-- --------------------------------------------------------

--
-- Table structure for table `OSVersion`
--

CREATE TABLE `OSVersion` (
  `Id` int(11) NOT NULL,
  `Label` varchar(30) CHARACTER SET ascii NOT NULL,
  `OSId` tinyint(4) NOT NULL,
  `ArchitectureId` tinyint(4) NOT NULL,
  `RoleId` tinyint(4) NOT NULL,
  `Major` tinyint(4) NOT NULL,
  `Minor` tinyint(4) NOT NULL,
  `Build` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `OSVersion`
--

INSERT INTO `OSVersion` (`Id`, `Label`, `OSId`, `ArchitectureId`, `RoleId`, `Major`, `Minor`, `Build`) VALUES
(1, 'Windows 10, build 19041 (x64)', 1, 3, 1, 10, 0, 19041),
(2, 'Windows 10, build 19042 (x64)', 1, 3, 1, 10, 0, 19042);

-- --------------------------------------------------------

--
-- Table structure for table `Path`
--

CREATE TABLE `Path` (
  `Hash` binary(20) NOT NULL,
  `Full` text CHARACTER SET utf8 NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Path`
--

INSERT INTO `Path` (`Hash`, `Full`) VALUES
(0xea77b6c8a696b0030265e3d6c8a055d0a68da61a, 'C:\\Program Files\\Far Manager\\Far.exe'),
(0x869c1ea271cbe1ad0a6c54088c83eb651106467e, 'C:\\Windows\\explorer.exe'),
(0xc09780da58387d8466ae4a2c56a59dba04e35a44, 'C:\\Windows\\SystemApps\\Microsoft.Windows.Search_cw5n1h2txyewy\\SearchApp.exe'),
(0x42cc0bdfb1291ece1de8f5aa7e431649f9c0e182, 'C:\\Windows\\System32\\notepad.exe'),
(0xfc30485185f0eed50f5768100fe2ba80d4174b63, 'C:\\Windows\\System32\\Taskmgr.exe'),
(0xf5200eafd3ad904629cbb0f87a78a3c7211081fe, 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe'),
(0x43d3a507fe02bd06662fc47111d93f6435519d1c, 'C:\\Windows\\System32\\mmc.exe'),
(0x05382cf797e88f1be60900e46cf41c24c942120c, 'C:\\Users\\sviha\\AppData\\Local\\Temp\\GUME300.tmp\\GoogleUpdate.exe'),
(0x7463d773fb0443dccfb16d5e52709be90d95c110, 'C:\\Program Files (x86)\\Google\\Temp\\GUMF937.tmp\\GoogleUpdate.exe'),
(0xe0a1343df440a8ce94f9598c7edd73105f6891ec, 'C:\\Program Files (x86)\\Google\\Update\\GoogleUpdate.exe'),
(0x3e4d1a088c1f6d498c84f3c86de73ce49f82a104, 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe'),
(0xdf6d74b828b5c70fa0de6683c74b60caf22f8cb0, 'C:\\Windows\\SystemApps\\ShellExperienceHost_cw5n1h2txyewy\\ShellExperienceHost.exe'),
(0xba375587a90a0775daa248cd429fd519eb98b2c1, 'C:\\Users\\sviha\\AppData\\Local\\Temp\\7zS05E8127E\\setup-stub.exe'),
(0xaead3483b5e3a557227b77554c4d4739fd53e90f, 'C:\\Program Files\\Mozilla Firefox\\firefox.exe'),
(0x6fcded8bccda6c9528dee5bfff69d40ae3179266, 'C:\\Windows\\System32\\ApplicationFrameHost.exe'),
(0x36c55a7413178170f48727ffcbfa1dd4328d7724, 'C:\\Program Files\\WindowsApps\\FACEBOOK.317180B0BB486_720.6.119.0_x64__8xx8rvfyw5nnt\\app\\Messenger.exe'),
(0x544877ba7a8ca2e3caa2d463a654badeff1f208b, 'C:\\Windows\\System32\\OpenWith.exe'),
(0x230bcf60db7d0cb4cd2c9b8ddc256c7653fa4e36, 'C:\\Windows\\System32\\SystemPropertiesComputerName.exe'),
(0x779f38c2348ad937e7e8a9e023205e3f98240c42, 'C:\\Users\\sviha\\AppData\\Local\\Temp\\filEFD6.tmp\\SetupCloud32.exe'),
(0xcf6c7b902759b2b0c63d3e620daab7eab64893e5, 'C:\\Users\\sviha\\AppData\\Local\\Temp\\fil7D62.tmp\\SetupCloud32.exe'),
(0x7b5442fcd38b811731b0e31a4674ad9526cc002c, 'C:\\Program Files (x86)\\Microsoft Visual Studio\\2019\\Professional\\Common7\\IDE\\devenv.exe'),
(0x1592b9e5ca3a746b5ee74113ea946f3ddb8cd7be, 'C:\\Program Files (x86)\\Google\\Chrome\\Application\\chrome.exe'),
(0x74775c5cda8ab046049b8e6b58b8275d9e85c09c, 'C:\\Users\\sviha\\AppData\\Local\\Temp\\fil8CD3.tmp\\SetupCloud32.exe'),
(0x0a6f630edca2d0e2101b09d3969f4c0fcf309252, 'C:\\Users\\sviha\\AppData\\Local\\Temp\\filC3CE.tmp\\SetupCloud32.exe'),
(0x651b3e6a029a1dc8e757c1d6693d9201eea3b04f, 'C:\\Users\\sviha\\AppData\\Local\\Temp\\fil1D81.tmp\\SetupCloud32.exe');

-- --------------------------------------------------------

--
-- Table structure for table `Process`
--

CREATE TABLE `Process` (
  `Guid` binary(16) NOT NULL,
  `PID` int(11) UNSIGNED NOT NULL,
  `ServiceGuid` binary(16) NOT NULL,
  `ModuleId` int(11) DEFAULT NULL,
  `ModuleError` int(11) DEFAULT NULL,
  `SessionGuid` binary(16) DEFAULT NULL,
  `StartEventId` int(11) NOT NULL,
  `Started` datetime NOT NULL,
  `StopEventId` int(11) DEFAULT NULL,
  `Stopped` datetime DEFAULT NULL,
  `Modified` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Process`
--

INSERT INTO `Process` (`Guid`, `PID`, `ServiceGuid`, `ModuleId`, `ModuleError`, `SessionGuid`, `StartEventId`, `Started`, `StopEventId`, `Stopped`, `Modified`) VALUES
(0xf0d45efc5c4846ac8982dca7402e6568, 4844, 0xa45310079fb643d2bc66540389b482bf, 1, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-08 21:15:00', 0),
(0xf0cb946bcca545749f308287df11f189, 5312, 0xa45310079fb643d2bc66540389b482bf, 2, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-11 21:25:31', 0),
(0x787d68836b5a4f5ca45c8cb7a57b3394, 6152, 0xa45310079fb643d2bc66540389b482bf, 3, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-10 09:55:20', 0),
(0x15ae6bf9a1fc45febc35fb185d5f4891, 6740, 0xa45310079fb643d2bc66540389b482bf, 4, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 21:11:23', 2, '2020-10-11 21:18:01', 0),
(0x17eb69dce8c242cd80fe31416f7b955d, 9916, 0xa45310079fb643d2bc66540389b482bf, 5, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-09 16:20:37', 0),
(0xf487012d2a4642b2973ceb5aeac58bb7, 792, 0xa45310079fb643d2bc66540389b482bf, 6, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 21:49:24', 2, '2020-10-09 16:07:12', 0),
(0xa926b9785bd64c73839d760d67e292c6, 5756, 0xa45310079fb643d2bc66540389b482bf, 7, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-09 09:30:36', 0),
(0xea392a20eefb422a9b04ffd6c4220384, 7964, 0xa45310079fb643d2bc66540389b482bf, 8, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 09:57:43', 2, '2020-10-09 09:58:12', 0),
(0xb478adcc2f2a428f9c295f30c49381f4, 8812, 0xa45310079fb643d2bc66540389b482bf, 9, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 09:57:49', 2, '2020-10-09 09:58:11', 0),
(0xf89c00d8012441a2b1a07517f4c27d0e, 4294967295, 0xa45310079fb643d2bc66540389b482bf, NULL, 87, NULL, 0, '2020-10-09 09:57:53', 2, '2020-10-09 09:57:54', 1),
(0xe14360a59e6b4c92b76f8f0f338012b2, 2648, 0xa45310079fb643d2bc66540389b482bf, 10, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 09:57:54', 2, '2020-10-09 09:58:11', 0),
(0xf76bc811dd114dc49bf886c6186790de, 9320, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 09:58:11', 0, '2020-10-12 17:31:18', 0),
(0x1966456e4e5f470a8b2bf72bb2766ec5, 7368, 0xa45310079fb643d2bc66540389b482bf, 12, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-10 09:55:20', 0),
(0xf8708719d97541ddbaa85215210efda8, 8632, 0xa45310079fb643d2bc66540389b482bf, 13, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 0, '2020-10-09 10:37:42', 2, '2020-10-09 10:38:03', 0),
(0xdf4a2782fa824913b8742b98e8841912, 8984, 0xa45310079fb643d2bc66540389b482bf, 14, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 10:37:59', 0, '2020-10-10 17:05:20', 0),
(0x586bf14dbd564b58b26e0885e07301cc, 7344, 0xa45310079fb643d2bc66540389b482bf, 15, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-11 20:45:31', 0),
(0x4e813afe1958447ca003fec5e5b0da06, 10560, 0xa45310079fb643d2bc66540389b482bf, 16, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 16:06:43', 2, '2020-10-09 16:07:27', 0),
(0x8e58ef144790438285d9bca633794763, 12080, 0xa45310079fb643d2bc66540389b482bf, 17, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 16:06:57', 2, '2020-10-09 16:07:01', 0),
(0xf5419f93d8a443e19012d0c74e8e20b5, 12136, 0xa45310079fb643d2bc66540389b482bf, 6, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 16:07:14', 2, '2020-10-09 16:07:25', 0),
(0x545c77367da849c289fd6ddae59b78b4, 10072, 0xa45310079fb643d2bc66540389b482bf, 16, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 16:07:29', 0, '2020-10-10 17:25:20', 0),
(0x34c87e459fc348eca16b508a04202a52, 11132, 0xa45310079fb643d2bc66540389b482bf, 6, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-09 16:07:33', 2, '2020-10-09 16:08:40', 0),
(0xaf07cedf6ea64173a025c6fe90ad8b66, 4044, 0xa45310079fb643d2bc66540389b482bf, 18, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-10 17:20:30', 0, '2020-10-10 20:55:20', 0),
(0xf1f8b1f80c994c63a38220ded843af93, 14176, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-11 17:12:47', 2, '2020-10-11 17:13:03', 0),
(0xcc48d14765f74f08947fdea01ca34054, 11036, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-11 17:13:13', 2, '2020-10-11 17:13:22', 0),
(0x41c30c52c0094cee970a423779022f0c, 9844, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-11 21:16:51', 2, '2020-10-11 21:17:04', 0),
(0xd54f810643b843b097e6101a7d1c3426, 13992, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-11 21:17:14', 2, '2020-10-11 21:17:28', 0),
(0x703dd846e6214b66bfc2017e0f0bc1be, 6364, 0xa45310079fb643d2bc66540389b482bf, 2, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-12 15:31:18', 0),
(0xf97f138c406a45abb536abf4db8aa07e, 13952, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-12 11:36:49', 2, '2020-10-12 11:36:56', 0),
(0xfb541464807c4d7f9a4465efb8aec1bf, 6712, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-12 12:39:27', 2, '2020-10-12 12:39:41', 0),
(0x474cfe5fcfb04cc487b43d0e8d0549c0, 10568, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-12 12:39:42', 2, '2020-10-12 12:39:51', 0),
(0x34831d84ea39471ab9609e05d662e714, 10388, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-12 15:29:24', 2, '2020-10-12 15:29:39', 0),
(0x420604f6fa8644b3b014bc68b88044a2, 12560, 0xa45310079fb643d2bc66540389b482bf, 11, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-12 15:29:41', 2, '2020-10-12 15:29:53', 0),
(0x3bfafc25e46a470cbcf099cbf4e4e39b, 5696, 0x40e20a155ea8487199427f8b59c3b571, 2, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 17:57:14', 2, '2020-10-12 18:47:53', 0),
(0xa4e44d77c18f404a905bdf7e49aebecd, 7648, 0x40e20a155ea8487199427f8b59c3b571, 11, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 17:57:28', 2, '2020-10-12 18:47:52', 0),
(0x250b1d5c1e414ba494f6955070b4e887, 4294967295, 0x40e20a155ea8487199427f8b59c3b571, NULL, 87, NULL, 0, '2020-10-12 17:57:32', 2, '2020-10-12 17:57:33', 1),
(0x65217029392f486dac58cfec066de8ab, 6548, 0x40e20a155ea8487199427f8b59c3b571, 3, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 17:57:19', 0, '2020-10-12 18:07:14', 0),
(0xd6224ed729aa4d08b48ec8d246989f16, 8844, 0x40e20a155ea8487199427f8b59c3b571, 7, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 17:57:37', 0, '2020-10-12 18:07:14', 0),
(0xf6457e2981904b1e80b425396cf8dce4, 7252, 0x40e20a155ea8487199427f8b59c3b571, 5, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 18:03:52', 0, '2020-10-12 18:17:14', 0),
(0x474e734484714d749e3679fa487d43b3, 3420, 0x40e20a155ea8487199427f8b59c3b571, 16, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 18:38:30', 2, '2020-10-12 18:47:52', 0),
(0xbba0aaec49394737a79fd92b1585f71f, 1620, 0x40e20a155ea8487199427f8b59c3b571, 11, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 18:46:51', 2, '2020-10-12 18:46:54', 0),
(0x83a000b462bc4f30ba65020ad15f47f9, 2124, 0x40e20a155ea8487199427f8b59c3b571, 2, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 18:47:01', 2, '2020-10-12 18:47:52', 0),
(0x6c3e828e664848f695948b11118d8d65, 6328, 0x40e20a155ea8487199427f8b59c3b571, 11, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 18:47:05', 2, '2020-10-12 18:47:09', 0),
(0x052eed3f32a649f89d2f3d22143acbef, 5692, 0x40e20a155ea8487199427f8b59c3b571, 2, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 18:47:22', 2, '2020-10-12 18:47:52', 0),
(0x9e5188ec16d547f6bd9c961ba873698c, 7872, 0x40e20a155ea8487199427f8b59c3b571, 19, NULL, 0x205cf3aafbf6414b99168dd5a8462e8b, 0, '2020-10-12 18:47:28', 2, '2020-10-12 18:47:51', 0),
(0x1a62e6a355394204916f24711a9950d0, 5568, 0xca8da34b6e2a4d298ab0c4c0d5723abe, 2, NULL, 0x96638eec0f7a4330a3e4c3b2b2791210, 1, '2020-10-12 18:48:16', 0, '2020-10-12 18:58:08', 0),
(0xabdc009d91c44b109dc89b386b3dba5a, 6080, 0xca8da34b6e2a4d298ab0c4c0d5723abe, 11, NULL, 0x96638eec0f7a4330a3e4c3b2b2791210, 1, '2020-10-12 18:48:24', 0, '2020-10-14 09:20:50', 0),
(0x36ce1708268f4f9f80cdeaa0d8fc105d, 7972, 0xca8da34b6e2a4d298ab0c4c0d5723abe, 16, NULL, 0x96638eec0f7a4330a3e4c3b2b2791210, 1, '2020-10-12 18:48:26', 0, '2020-10-13 14:00:04', 0),
(0xc74acd592f314f74933edb8ec878dcbb, 4294967295, 0xca8da34b6e2a4d298ab0c4c0d5723abe, NULL, 87, NULL, 0, '2020-10-12 19:28:42', 2, '2020-10-12 19:28:42', 1),
(0xaa31d5ba2463493587f19a09ec847810, 5568, 0xaa1b2c392f39497d95637a77edac7270, 20, NULL, 0xa7dc056493bb46ed9307cf27d0021b22, 1, '2021-01-15 18:52:11', 3, '2021-01-15 18:52:37', 0),
(0x241a2ffcbdde4c96befd5365fe35701f, 6280, 0xaa1b2c392f39497d95637a77edac7270, 21, NULL, 0xa7dc056493bb46ed9307cf27d0021b22, 1, '2021-01-15 18:52:11', 3, '2021-01-15 18:52:37', 0),
(0x67699d28113f4aef84d810bc58756782, 4364, 0xaa1b2c392f39497d95637a77edac7270, 22, NULL, 0xa7dc056493bb46ed9307cf27d0021b22, 1, '2021-01-15 18:52:11', 3, '2021-01-15 18:52:37', 0),
(0xb58b6dec98de40de98a9cec1d546992b, 4294967295, 0xaa1b2c392f39497d95637a77edac7270, NULL, 87, NULL, 0, '2021-01-15 18:52:33', 2, '2021-01-15 18:52:33', 1),
(0x1b59c1c98151467996a93f9bdab55138, 4294967295, 0x52e31ad764544cd0a425a0462e367007, NULL, 87, NULL, 0, '2021-01-15 18:55:02', 2, '2021-01-15 18:55:03', 1),
(0xe91d3ef83b08464a8241551cd311fac0, 4364, 0x52e31ad764544cd0a425a0462e367007, 22, NULL, 0x79f39f5a6ddf4aac8325e5ce41eec168, 1, '2021-01-15 18:54:27', 0, '2021-01-15 19:04:28', 0),
(0xc8906ea579ad4724a90f386d6297ba1b, 3832, 0x52e31ad764544cd0a425a0462e367007, 20, NULL, 0x79f39f5a6ddf4aac8325e5ce41eec168, 1, '2021-01-15 18:54:27', 0, '2021-01-15 19:04:28', 0),
(0xa077a91d2d084baeaa36aed40a8ee6ba, 5568, 0x52e31ad764544cd0a425a0462e367007, 20, NULL, 0x79f39f5a6ddf4aac8325e5ce41eec168, 1, '2021-01-15 18:54:27', 0, '2021-01-15 19:04:28', 0),
(0xce891a4db48949ae9015815424c1a384, 5008, 0x52e31ad764544cd0a425a0462e367007, 23, NULL, 0x79f39f5a6ddf4aac8325e5ce41eec168, 1, '2021-01-15 18:54:27', 0, '2021-01-15 19:04:28', 0),
(0x6d161cc52de9412f803df0ce719d347c, 4004, 0x52e31ad764544cd0a425a0462e367007, 24, NULL, 0x79f39f5a6ddf4aac8325e5ce41eec168, 1, '2021-01-15 18:59:37', 0, '2021-01-15 19:04:28', 0),
(0x7f366c9f7e2a482eae8fdb46835c7d24, 6840, 0x9177c6436d3648429a8b5cc133335542, 25, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:06:21', 2, '2021-01-15 21:06:25', 0),
(0x17dbe6ad9aa648c18ba2750715748bbc, 5568, 0x9177c6436d3648429a8b5cc133335542, 20, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:06:21', 0, '2021-01-15 22:16:22', 0),
(0xe442b482722e43ffa852f274bd050f35, 6280, 0x9177c6436d3648429a8b5cc133335542, 21, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:06:21', 0, '2021-01-15 21:16:22', 0),
(0x0b20679c400a49899716318ee08e791f, 5008, 0x9177c6436d3648429a8b5cc133335542, 23, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:06:21', 0, '2021-01-15 21:16:22', 0),
(0xef17fe7e1d1444d58fcb0b0a2f00d7e2, 3832, 0x9177c6436d3648429a8b5cc133335542, 20, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:06:21', 0, '2021-01-15 23:06:22', 0),
(0xa00d2bb1f6a749daa74262787ad88330, 1524, 0x9177c6436d3648429a8b5cc133335542, 24, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:06:39', 0, '2021-01-15 21:16:22', 0),
(0x8378b4f4de5d4b04813bd280736c4a86, 5104, 0x9177c6436d3648429a8b5cc133335542, 4, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:06:55', 2, '2021-01-15 21:07:11', 0),
(0x6935acdb00bb4a58b2b84e2336b74bb0, 4708, 0x9177c6436d3648429a8b5cc133335542, 4, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:07:35', 2, '2021-01-15 22:09:58', 0),
(0xdf6e67900a8745c38a7d8cc1eeec25db, 4364, 0x9177c6436d3648429a8b5cc133335542, 22, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:06:21', 0, '2021-01-15 22:16:22', 0),
(0x2ac7d173b30c4acf9c6ffdc88ed1cdf4, 3492, 0x9177c6436d3648429a8b5cc133335542, 4, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 22:11:01', 0, '2021-01-15 22:16:22', 0),
(0xcb6cbc254ac0467fa9d7a3905976a2b9, 6232, 0x9177c6436d3648429a8b5cc133335542, 26, NULL, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 22:35:22', 0, '2021-01-15 23:06:22', 0),
(0x8ddcbc5bcd214dd688dfc2c9d1018849, 4528, 0xaed9d5a105a0445283be5db078e5e05d, 27, NULL, 0xf4198601e00544f0825399b4cc5bd609, 1, '2021-01-28 03:30:47', 2, '2021-01-28 03:30:49', 1),
(0xca9ec5d38869450bbd9a5a67589e4380, 1100, 0xaed9d5a105a0445283be5db078e5e05d, 20, NULL, 0xf4198601e00544f0825399b4cc5bd609, 1, '2021-01-28 03:30:47', 3, '2021-01-28 03:32:39', 1),
(0xbca24a8fbdf04e2baecf47dce7c99b60, 2024, 0xaed9d5a105a0445283be5db078e5e05d, 4, NULL, 0xf4198601e00544f0825399b4cc5bd609, 1, '2021-01-28 03:31:06', 2, '2021-01-28 03:31:13', 1),
(0x37cfdb04862a4f43a5f18694ed5dcf3f, 6432, 0xaed9d5a105a0445283be5db078e5e05d, 20, NULL, 0xf4198601e00544f0825399b4cc5bd609, 1, '2021-01-28 03:30:47', 3, '2021-01-28 03:32:39', 1),
(0x4a4455532c1b49e19650ce6799560e0d, 8048, 0xaed9d5a105a0445283be5db078e5e05d, 22, NULL, 0xf4198601e00544f0825399b4cc5bd609, 1, '2021-01-28 03:30:47', 3, '2021-01-28 03:32:39', 1),
(0x54544b6df3934a76a959456436119aba, 6272, 0xaed9d5a105a0445283be5db078e5e05d, 23, NULL, 0xf4198601e00544f0825399b4cc5bd609, 1, '2021-01-28 03:30:47', 3, '2021-01-28 03:32:39', 1),
(0x7bfb7e59bcde4df9aa9e8ee87b47482b, 4200, 0xaed9d5a105a0445283be5db078e5e05d, 24, NULL, 0xf4198601e00544f0825399b4cc5bd609, 1, '2021-01-28 03:32:33', 3, '2021-01-28 03:32:39', 1),
(0x9014c0db451a478ab0c1356c08ca86ba, 5148, 0x971a15f952174f638fd297cac26cd627, 4, NULL, 0x6cb6002ec46443d59c08b9b8623e795f, 1, '2021-01-28 03:33:51', 3, '2021-01-28 03:39:54', 1),
(0xad15734e2296488e97d3798254921eba, 5132, 0x971a15f952174f638fd297cac26cd627, 4, NULL, 0x6cb6002ec46443d59c08b9b8623e795f, 1, '2021-01-28 03:34:33', 2, '2021-01-28 03:34:37', 1),
(0xc2d4d0418c3d47ce8dc0bc34433bcc7f, 5416, 0x971a15f952174f638fd297cac26cd627, 26, NULL, 0x6cb6002ec46443d59c08b9b8623e795f, 1, '2021-01-28 03:34:39', 3, '2021-01-28 03:39:54', 1),
(0x75568f451cd041189c66f3a379e5ffe5, 4200, 0x971a15f952174f638fd297cac26cd627, 24, NULL, 0x6cb6002ec46443d59c08b9b8623e795f, 1, '2021-01-28 03:33:47', 3, '2021-01-28 03:39:54', 1),
(0xb5e8f73f895a438ba297d8b753bf0fd2, 4200, 0x7513b0cdb0d54b3d80a33902e3ca5ee8, 24, NULL, 0x15ab80a7ef3a418ebf31e4b6d63a1c0e, 1, '2021-01-28 03:40:12', 3, '2021-01-28 03:42:01', 1),
(0xc78c60b32a084b7398e311970a796a5f, 328, 0x7513b0cdb0d54b3d80a33902e3ca5ee8, 4, NULL, 0x15ab80a7ef3a418ebf31e4b6d63a1c0e, 1, '2021-01-28 03:40:17', 2, '2021-01-28 03:40:21', 1),
(0x51134a05099647f7b0c5a27a73285a24, 8468, 0x7513b0cdb0d54b3d80a33902e3ca5ee8, 4, NULL, 0x15ab80a7ef3a418ebf31e4b6d63a1c0e, 1, '2021-01-28 03:40:25', 2, '2021-01-28 03:41:25', 1),
(0xbc82b6d2c5a04c6c9db5f43f22c97a8d, 8484, 0x7513b0cdb0d54b3d80a33902e3ca5ee8, 4, NULL, 0x15ab80a7ef3a418ebf31e4b6d63a1c0e, 0, '2021-01-28 03:41:28', 3, '2021-01-28 03:42:01', 1),
(0x5d930731c1d74a77931508bca9f10946, 4200, 0x328f677b67cd485c835d6f33a215caf0, 24, NULL, 0x33cca06ff1f74474af4ec7e9068e8c97, 1, '2021-01-28 10:30:01', 3, '2021-01-28 10:36:03', 1),
(0x92bf9ae30d254a5292629ba1e0dbd197, 96, 0x328f677b67cd485c835d6f33a215caf0, 4, NULL, 0x33cca06ff1f74474af4ec7e9068e8c97, 1, '2021-01-28 10:30:07', 2, '2021-01-28 10:30:17', 1),
(0xde44ef2a42634a79876dde25cc154edc, 7560, 0x328f677b67cd485c835d6f33a215caf0, 4, NULL, 0x33cca06ff1f74474af4ec7e9068e8c97, 1, '2021-01-28 10:30:22', 3, '2021-01-28 10:36:03', 1),
(0x161a7443e7c040348fdcb8851370c867, 4200, 0xe8332678d1eb47ec89f0efc2f203fc89, 24, NULL, 0xdd508a54aec2462f9e000228e2864193, 1, '2021-01-28 10:38:46', 3, '2021-01-28 10:43:22', 1),
(0xcbde6ca97a9a416f8fa8b015bcaf2cbd, 4876, 0xe8332678d1eb47ec89f0efc2f203fc89, 4, NULL, 0xdd508a54aec2462f9e000228e2864193, 0, '2021-01-28 10:38:51', 2, '2021-01-28 10:39:09', 1),
(0x6f03c205f4af4b428131433b0f1481f1, 1100, 0xe8332678d1eb47ec89f0efc2f203fc89, 20, NULL, 0xdd508a54aec2462f9e000228e2864193, 1, '2021-01-28 10:38:46', 3, '2021-01-28 10:43:22', 1),
(0x159a9a9d92244e46a0352be6f0933b58, 4900, 0xe8332678d1eb47ec89f0efc2f203fc89, 4, NULL, 0xdd508a54aec2462f9e000228e2864193, 1, '2021-01-28 10:39:10', 2, '2021-01-28 10:43:01', 1),
(0x26cfc6de59f24b31a8a8432a2c9b284c, 3788, 0xe8332678d1eb47ec89f0efc2f203fc89, 4, NULL, 0xdd508a54aec2462f9e000228e2864193, 1, '2021-01-28 10:43:05', 3, '2021-01-28 10:43:22', 1),
(0xee4e4987072b498f95529ce3e22e0448, 1100, 0x8e0d934199a6441791a1ebc052ab496a, 20, NULL, 0xa41085db6a824b8587a8ca90545ceccd, 1, '2021-01-28 11:54:49', 3, '2021-01-28 11:58:04', 1),
(0x49bd737467d1433b86b27216da8478d7, 6432, 0x8e0d934199a6441791a1ebc052ab496a, 20, NULL, 0xa41085db6a824b8587a8ca90545ceccd, 1, '2021-01-28 11:54:49', 3, '2021-01-28 11:58:04', 1),
(0x161de9a2e17a4baeb82cb5aeafc06d5a, 6272, 0x8e0d934199a6441791a1ebc052ab496a, 23, NULL, 0xa41085db6a824b8587a8ca90545ceccd, 1, '2021-01-28 11:54:49', 3, '2021-01-28 11:58:04', 1),
(0x4c0d3478817f4ba7b225a3aec49bdc84, 380, 0x8e0d934199a6441791a1ebc052ab496a, 24, NULL, 0xa41085db6a824b8587a8ca90545ceccd, 1, '2021-01-28 11:54:59', 3, '2021-01-28 11:58:04', 1),
(0x79622a51bd344a5eb78ed56bad5eac89, 5404, 0x8e0d934199a6441791a1ebc052ab496a, 4, NULL, 0xa41085db6a824b8587a8ca90545ceccd, 1, '2021-01-28 11:55:11', 3, '2021-01-28 11:58:04', 1),
(0xcaa61ae65a1d4859a887d08a0d2c3410, 2328, 0x8e0d934199a6441791a1ebc052ab496a, 4, NULL, 0xa41085db6a824b8587a8ca90545ceccd, 0, '2021-01-28 11:55:25', 3, '2021-01-28 11:58:04', 1),
(0x19f87730bc9d4f5a9733504fb143c5d6, 2352, 0x8e0d934199a6441791a1ebc052ab496a, 26, NULL, 0xa41085db6a824b8587a8ca90545ceccd, 0, '2021-01-28 11:56:12', 2, '2021-01-28 11:57:30', 1),
(0x12354d88d17f46c68d00f7d205991b20, 6188, 0x8e0d934199a6441791a1ebc052ab496a, 4, NULL, 0xa41085db6a824b8587a8ca90545ceccd, 0, '2021-01-28 11:57:35', 2, '2021-01-28 11:57:37', 1),
(0x919194b00a3749208ae02948c6c0ec38, 7520, 0x8e0d934199a6441791a1ebc052ab496a, 4, NULL, 0xa41085db6a824b8587a8ca90545ceccd, 0, '2021-01-28 11:57:44', 3, '2021-01-28 11:58:04', 1),
(0x684c11f52a444aafb5027ff5a4c645d7, 6780, 0xd8b6f64a52264cb3879210553ae1ba94, 24, NULL, 0xf54864701d6047bb86e6c9591d16be3d, 1, '2021-01-28 11:59:20', 3, '2021-01-28 12:01:04', 1),
(0x77bc592004044230b631f9398abede71, 6452, 0xd8b6f64a52264cb3879210553ae1ba94, 20, NULL, 0xf54864701d6047bb86e6c9591d16be3d, 1, '2021-01-28 11:59:20', 3, '2021-01-28 12:01:04', 1),
(0xb22d40a651ad476ba1229d6f99f342dc, 10472, 0xd8b6f64a52264cb3879210553ae1ba94, 4, NULL, 0xf54864701d6047bb86e6c9591d16be3d, 0, '2021-01-28 11:59:33', 3, '2021-01-28 12:01:04', 1),
(0x64ee65ecdd28408da3768c4fda8fe7d0, 3208, 0xd8b6f64a52264cb3879210553ae1ba94, 4, NULL, 0xf54864701d6047bb86e6c9591d16be3d, 1, '2021-01-28 12:00:27', 3, '2021-01-28 12:01:04', 1),
(0x47d53f92fef349808b41adb66b2edd6c, 380, 0x75ce389f128549b194184eca2fe8c12b, 24, NULL, 0xa3b01ff3ecae48d782c3ca898764924a, 1, '2021-01-28 11:59:11', 3, '2021-01-28 12:15:14', 1),
(0xc535d308e631415a98f97e0fe0406428, 7520, 0x75ce389f128549b194184eca2fe8c12b, 4, NULL, 0xa3b01ff3ecae48d782c3ca898764924a, 1, '2021-01-28 11:59:11', 2, '2021-01-28 12:13:12', 1),
(0x2c826702392445cf96558cb10f7b3b9c, 8300, 0x75ce389f128549b194184eca2fe8c12b, 4, NULL, 0xa3b01ff3ecae48d782c3ca898764924a, 1, '2021-01-28 12:13:13', 3, '2021-01-28 12:15:14', 1),
(0xf286d2ee7e844964b661536ec28146ac, 2360, 0x75ce389f128549b194184eca2fe8c12b, 4, NULL, 0xa3b01ff3ecae48d782c3ca898764924a, 0, '2021-01-28 12:13:59', 2, '2021-01-28 12:14:01', 1),
(0x16312e7c1b9144cf808229c6304fbba1, 4372, 0x75ce389f128549b194184eca2fe8c12b, 26, NULL, 0xa3b01ff3ecae48d782c3ca898764924a, 1, '2021-01-28 12:14:15', 3, '2021-01-28 12:15:14', 1),
(0xa1afa7e0667c4e8289427506b7739840, 380, 0x6492103e6e114b758c544851bcf25321, 24, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 1, '2021-01-28 12:31:48', 3, '2021-01-28 12:35:16', 1),
(0x5e0e3c79dac84647981f76f0bb59c784, 1100, 0x6492103e6e114b758c544851bcf25321, 20, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 1, '2021-01-28 12:31:48', 3, '2021-01-28 12:35:16', 1),
(0x9931a6a494254af2b1b72b4dd7011169, 8492, 0x6492103e6e114b758c544851bcf25321, 4, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 1, '2021-01-28 12:31:53', 2, '2021-01-28 12:31:57', 1),
(0x079fb8cbee41482f8bb4cfdc7beb7c02, 7404, 0x6492103e6e114b758c544851bcf25321, 4, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 0, '2021-01-28 12:31:58', 2, '2021-01-28 12:32:01', 1),
(0x8eaeca05485d44378622319c2f7bb488, 4294967295, 0x6492103e6e114b758c544851bcf25321, NULL, 87, NULL, 0, '2021-01-28 12:32:03', 2, '2021-01-28 12:32:03', 1),
(0xd0c0d4bc03344e69beed13840ef290cb, 6432, 0x6492103e6e114b758c544851bcf25321, 20, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 1, '2021-01-28 12:31:48', 3, '2021-01-28 12:35:16', 1),
(0x4659dd9be0e74beeac8a7671cb4ca9ef, 2316, 0x6492103e6e114b758c544851bcf25321, 28, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 1, '2021-01-28 12:32:03', 3, '2021-01-28 12:35:16', 1),
(0x36248c82247d4b4ba85e54986bf25941, 8628, 0x6492103e6e114b758c544851bcf25321, 4, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 1, '2021-01-28 12:32:34', 2, '2021-01-28 12:35:01', 1),
(0x4a53c214329d4083b3d3d3fab53ce684, 6232, 0x6492103e6e114b758c544851bcf25321, 4, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 0, '2021-01-28 12:34:57', 2, '2021-01-28 12:35:01', 1),
(0xfa80335ae26f4490a493a47238114b98, 4008, 0x6492103e6e114b758c544851bcf25321, 21, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 0, '2021-01-28 12:35:00', 3, '2021-01-28 12:35:16', 1),
(0xa6603ab975694e68b89ec7796e65495f, 3524, 0x6492103e6e114b758c544851bcf25321, 4, NULL, 0xfaff14cc6abc4571830bf8c77cbf62eb, 0, '2021-01-28 12:35:03', 2, '2021-01-28 12:35:08', 1),
(0x963f70a51b344e81a98a67c8b2971308, 2580, 0x84d6afeb7dd14fd78ce8229d7ab1b9ed, 4, NULL, 0xc5e69acb152d4155848334912cd67e9f, 1, '2021-01-28 12:02:17', 3, '2021-01-28 12:03:57', 1),
(0xb8f07fb266fe404e8056891c75b586e5, 19336, 0x84d6afeb7dd14fd78ce8229d7ab1b9ed, 29, NULL, 0xc5e69acb152d4155848334912cd67e9f, 1, '2021-01-28 12:02:09', 3, '2021-01-28 12:03:57', 1),
(0xf77049c7d53a4375b671f7d9b2710416, 8684, 0x84d6afeb7dd14fd78ce8229d7ab1b9ed, 30, NULL, 0xc5e69acb152d4155848334912cd67e9f, 1, '2021-01-28 12:02:09', 3, '2021-01-28 12:03:57', 1),
(0xb410a4a4ddbe4c22ac7a2c7ae84ff184, 6780, 0x84d6afeb7dd14fd78ce8229d7ab1b9ed, 24, NULL, 0xc5e69acb152d4155848334912cd67e9f, 1, '2021-01-28 12:02:09', 3, '2021-01-28 12:03:57', 1),
(0x210da323a32d4174a5695780c87c943f, 6780, 0x6b6ec3895d4d4967a666478c9012488c, 24, NULL, 0x309c31c2af3f460c9a789322f5100ab2, 1, '2021-01-28 12:36:47', 3, '2021-01-28 12:37:40', 1),
(0x874e24ac8e1942c895bfb59bc7242141, 6452, 0x6b6ec3895d4d4967a666478c9012488c, 20, NULL, 0x309c31c2af3f460c9a789322f5100ab2, 1, '2021-01-28 12:36:47', 3, '2021-01-28 12:37:40', 1),
(0x82daefa3d4974250bab477e9fca02a1d, 14672, 0x6b6ec3895d4d4967a666478c9012488c, 4, NULL, 0x309c31c2af3f460c9a789322f5100ab2, 0, '2021-01-28 12:37:13', 3, '2021-01-28 12:37:40', 1),
(0x11a3eebfa1384c6381fec118ae063bd9, 6780, 0x54031dbd92634890bb4381debe8e349d, 24, NULL, 0x7a1b66affdb64112890739294116f477, 1, '2021-01-28 12:38:45', 3, '2021-01-28 12:41:35', 1),
(0x2874542bb7dd4154a0be2b214df080c2, 6780, 0x17a8ef91e4564944be91372a02bb3b63, 24, NULL, 0xc9eb95f9b4434f528bfdc1444081d833, 1, '2021-01-28 12:43:28', 3, '2021-01-28 12:44:03', 1),
(0xe39d9633645f49e39643517e9ee50c7d, 6452, 0x17a8ef91e4564944be91372a02bb3b63, 20, NULL, 0xc9eb95f9b4434f528bfdc1444081d833, 1, '2021-01-28 12:43:28', 3, '2021-01-28 12:44:03', 1),
(0xb9094caa0c29473bbb04b18a7f8cfc19, 7180, 0x17a8ef91e4564944be91372a02bb3b63, 4, NULL, 0xc9eb95f9b4434f528bfdc1444081d833, 0, '2021-01-28 12:43:32', 3, '2021-01-28 12:44:03', 1),
(0x7cbade68f86444fb9ab7f99386ac6502, 1100, 0x635ad7e9219542f78feb44afca9fd7d2, 20, NULL, 0x7f338d612a4146bb8a29e2ed3b96d672, 1, '2021-01-28 12:36:22', 0, '2021-01-28 12:56:22', 1),
(0x39d56c6d5e5e4bc09818f740a3dbdca3, 4372, 0x635ad7e9219542f78feb44afca9fd7d2, 26, NULL, 0x7f338d612a4146bb8a29e2ed3b96d672, 1, '2021-01-28 12:36:22', 0, '2021-01-28 13:16:22', 1),
(0xbead9cbc3a714956a0dd92b1aef57cfe, 19260, 0xe5ebe627474d4a9a843ca0c8b80bd600, 4, NULL, 0xfbd65b9c3e8345dcb1fb96eb527d3a49, 1, '2021-01-28 12:45:08', 2, '2021-01-28 12:49:06', 1),
(0xa837f524fdd94d6b830440b9a461aa9c, 6452, 0xe5ebe627474d4a9a843ca0c8b80bd600, 20, NULL, 0xfbd65b9c3e8345dcb1fb96eb527d3a49, 1, '2021-01-28 12:45:08', 3, '2021-01-28 12:53:11', 1),
(0x8cd4cb75e9224344b9ae9611d210025b, 19336, 0xe5ebe627474d4a9a843ca0c8b80bd600, 29, NULL, 0xfbd65b9c3e8345dcb1fb96eb527d3a49, 1, '2021-01-28 12:45:08', 3, '2021-01-28 12:53:11', 1),
(0x6e1a042be684410881d8709b1f1392ec, 6780, 0xe5ebe627474d4a9a843ca0c8b80bd600, 24, NULL, 0xfbd65b9c3e8345dcb1fb96eb527d3a49, 1, '2021-01-28 12:45:08', 3, '2021-01-28 12:53:11', 1),
(0x9dcd1a12b75a443e90f19409763f98be, 18016, 0xe5ebe627474d4a9a843ca0c8b80bd600, 26, NULL, 0xfbd65b9c3e8345dcb1fb96eb527d3a49, 1, '2021-01-28 12:45:08', 3, '2021-01-28 12:53:11', 1),
(0xbc3086d25a924f338dc4783ffe81a318, 6780, 0xac49d04af55e4679b2f1162a73d58050, 24, NULL, 0x15912c4669194de88efef5abd94ac224, 1, '2021-01-28 12:56:46', 3, '2021-01-28 12:57:45', 1),
(0xbcfb568981cc4edba83ea50a10515757, 19336, 0xac49d04af55e4679b2f1162a73d58050, 29, NULL, 0x15912c4669194de88efef5abd94ac224, 1, '2021-01-28 12:56:46', 3, '2021-01-28 12:57:45', 1),
(0x3b983370302c48c294d8a703e190b294, 19336, 0x5fea273996d248d3bb80d57c3a7d6ec8, 29, NULL, 0x4e96cc3e3592483b98a5d69fc3a6d70b, 1, '2021-01-28 12:58:50', 3, '2021-01-28 13:03:04', 1),
(0xb1177f6a64404703acdf6e3e7526bd84, 6780, 0x5fea273996d248d3bb80d57c3a7d6ec8, 24, NULL, 0x4e96cc3e3592483b98a5d69fc3a6d70b, 1, '2021-01-28 12:58:50', 3, '2021-01-28 13:03:04', 1),
(0xa120261d83d8459b92e092ac6ed65507, 7104, 0xfb0da1344eeb4d67bb3a157981cce1bd, 31, NULL, 0x260b561fe042426ea242a8d7adc6999e, 1, '2021-01-28 13:36:02', 2, '2021-01-28 13:36:05', 1),
(0x8f27ce39eb764446b9cb2a5459433288, 1100, 0xfb0da1344eeb4d67bb3a157981cce1bd, 20, NULL, 0x260b561fe042426ea242a8d7adc6999e, 1, '2021-01-28 13:36:02', 3, '2021-01-28 13:48:00', 1),
(0xe4eb098c61db4533a92c336080a6cc92, 8048, 0xfb0da1344eeb4d67bb3a157981cce1bd, 22, NULL, 0x260b561fe042426ea242a8d7adc6999e, 1, '2021-01-28 13:36:02', 0, '2021-01-28 13:46:02', 1),
(0x8453ccf3d6104d36bac625d8a7d20937, 6432, 0xfb0da1344eeb4d67bb3a157981cce1bd, 20, NULL, 0x260b561fe042426ea242a8d7adc6999e, 1, '2021-01-28 13:36:02', 3, '2021-01-28 13:48:00', 1),
(0xd7211c7827cb458f99d69b05fbdb2e20, 6272, 0xfb0da1344eeb4d67bb3a157981cce1bd, 23, NULL, 0x260b561fe042426ea242a8d7adc6999e, 1, '2021-01-28 13:36:02', 0, '2021-01-28 13:46:02', 1),
(0x543b5052e082458cad2e3020a9ee6fa5, 6416, 0xfb0da1344eeb4d67bb3a157981cce1bd, 24, NULL, 0x260b561fe042426ea242a8d7adc6999e, 1, '2021-01-28 13:36:13', 3, '2021-01-28 13:48:00', 1),
(0xb52d47f9322146c8b757bb7bb5f73a61, 5432, 0xfb0da1344eeb4d67bb3a157981cce1bd, 4, NULL, 0x260b561fe042426ea242a8d7adc6999e, 0, '2021-01-28 13:41:36', 2, '2021-01-28 13:41:55', 1),
(0x7b14d7b1bb48413b94548bce5f4e4bc7, 5352, 0xfb0da1344eeb4d67bb3a157981cce1bd, 4, NULL, 0x260b561fe042426ea242a8d7adc6999e, 1, '2021-01-28 13:47:12', 2, '2021-01-28 13:47:15', 1),
(0x300bf0457a604292bad4a4c27ea5b1bc, 6416, 0x58e031313387472c889d26f9aefe25b2, 24, NULL, 0x28c107f04dc94cb7b19365e386dc449a, 1, '2021-01-28 13:48:07', 0, '2021-01-28 16:18:07', 1),
(0x3cba7e88497949d3b9c965869283207c, 4294967295, 0x58e031313387472c889d26f9aefe25b2, NULL, 87, NULL, 0, '2021-01-28 15:25:03', 2, '2021-01-28 15:25:04', 1),
(0xa9fe2ab4b1c043dfaaa368034c6e49e5, 8256, 0x658821c647fb453798ab684531852d2c, 24, NULL, 0x925bd01da6df457c809df79c5b9a0e9e, 1, '2021-03-07 12:17:51', 0, '2021-03-07 12:27:51', 1),
(0x28b88e00fa6a48b1adc411dddb64c869, 4294967295, 0x658821c647fb453798ab684531852d2c, NULL, 87, NULL, 0, '2021-03-07 12:18:01', 2, '2021-03-07 12:18:01', 1),
(0x820a14c4e00446d39897c88232e0e259, 8208, 0x658821c647fb453798ab684531852d2c, 32, NULL, 0x925bd01da6df457c809df79c5b9a0e9e, 1, '2021-03-07 12:17:51', 0, '2021-03-07 13:27:51', 1),
(0x7426d631153d4747ad43fd29f8950c72, 8116, 0x658821c647fb453798ab684531852d2c, 4, NULL, 0x925bd01da6df457c809df79c5b9a0e9e, 0, '2021-03-07 12:18:03', 2, '2021-03-07 12:18:07', 1),
(0x29722be0053546ccb4b69729deed55fd, 7576, 0x658821c647fb453798ab684531852d2c, 4, NULL, 0x925bd01da6df457c809df79c5b9a0e9e, 1, '2021-03-07 13:24:40', 0, '2021-03-07 13:57:51', 1),
(0x7569494a234d4634b60e0557c3f1d4c6, 8848, 0xec8cd677ba4e4389a94119a1c7fcb574, 33, NULL, 0xd66d57725c1b45bab998e4f6ed23be82, 1, '2021-03-07 14:03:02', 2, '2021-03-07 14:03:17', 1),
(0x70e97f2e27154197bb4bdbf82ccaf7f0, 8208, 0xec8cd677ba4e4389a94119a1c7fcb574, 32, NULL, 0xd66d57725c1b45bab998e4f6ed23be82, 1, '2021-03-07 14:03:02', 0, '2021-03-08 19:53:52', 1),
(0xe1be4715a3f94612bfa21439a7b6b08a, 5232, 0xec8cd677ba4e4389a94119a1c7fcb574, 4, NULL, 0xd66d57725c1b45bab998e4f6ed23be82, 1, '2021-03-07 14:19:02', 2, '2021-03-07 14:19:13', 1),
(0xdc1b6fe6ea6445d2981ebf685513319f, 6672, 0xec8cd677ba4e4389a94119a1c7fcb574, 22, NULL, 0xd66d57725c1b45bab998e4f6ed23be82, 1, '2021-03-07 14:03:02', 0, '2021-03-07 14:23:02', 1),
(0xfee8810cf5a140bf8191972a058930ff, 4294967295, 0xec8cd677ba4e4389a94119a1c7fcb574, NULL, 87, NULL, 0, '2021-03-07 14:49:48', 2, '2021-03-07 14:49:48', 1),
(0x1470ebc56e4d4b2e954593964f51b0f7, 5820, 0xec8cd677ba4e4389a94119a1c7fcb574, 4, NULL, 0xd66d57725c1b45bab998e4f6ed23be82, 1, '2021-03-07 19:22:45', 2, '2021-03-07 19:23:07', 1),
(0x86e71bbb25e7407a9ba7b665122fa34b, 4896, 0xec8cd677ba4e4389a94119a1c7fcb574, 32, NULL, 0xd66d57725c1b45bab998e4f6ed23be82, 1, '2021-03-07 14:03:02', 0, '2021-03-08 11:53:52', 1),
(0xc9e222c23fbf47eb8f95c40544efd43f, 160, 0x407e704d3d1041b19fc1132f54b1e65a, 34, NULL, 0x1adb7db3f6ab416f8016190290022e90, 1, '2021-03-08 20:41:57', 2, '2021-03-08 20:41:59', 1),
(0xe3a7def971234b81a9ed7a0f98ae2f12, 4896, 0x407e704d3d1041b19fc1132f54b1e65a, 32, NULL, 0x1adb7db3f6ab416f8016190290022e90, 1, '2021-03-08 20:41:57', 0, '2021-03-08 20:51:57', 1),
(0x5cf9add9ad554deca019520aa2886067, 8208, 0x407e704d3d1041b19fc1132f54b1e65a, 32, NULL, 0x1adb7db3f6ab416f8016190290022e90, 1, '2021-03-08 20:41:57', 0, '2021-03-08 21:11:57', 1);

-- --------------------------------------------------------

--
-- Table structure for table `Screenshot`
--

CREATE TABLE `Screenshot` (
  `Id` int(11) NOT NULL,
  `Guid` binary(16) NOT NULL,
  `Timestamp` int(11) NOT NULL,
  `Desktop` int(11) NOT NULL,
  `SessionId` int(11) NOT NULL,
  `WindowId` int(11) DEFAULT NULL,
  `FileId` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

-- --------------------------------------------------------

--
-- Table structure for table `ScreenshotFile`
--

CREATE TABLE `ScreenshotFile` (
  `Id` int(11) NOT NULL,
  `Hash` binary(20) NOT NULL,
  `Format` int(11) NOT NULL,
  `Size` int(11) NOT NULL,
  `PathId` int(11) NOT NULL,
  `PreviewFormat` int(11) DEFAULT NULL,
  `PreviewData` blob DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

-- --------------------------------------------------------

--
-- Table structure for table `Service`
--

CREATE TABLE `Service` (
  `Guid` binary(16) NOT NULL,
  `ActivationGuid` binary(16) NOT NULL,
  `Version` int(11) DEFAULT NULL,
  `EnvironmentId` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Service`
--

INSERT INTO `Service` (`Guid`, `ActivationGuid`, `Version`, `EnvironmentId`) VALUES
(0xa45310079fb643d2bc66540389b482bf, 0x0cd9421204f6489e83296002334b0b32, 0, 1),
(0x40e20a155ea8487199427f8b59c3b571, 0x0cd9421204f6489e83296002334b0b32, 0, 1),
(0xca8da34b6e2a4d298ab0c4c0d5723abe, 0x0cd9421204f6489e83296002334b0b32, 0, 2),
(0x151dec9ff9244ce3b92eec050e842572, 0x3db2d5d875ee40c09c336aa1d1758ef1, 0, 3),
(0xaa1b2c392f39497d95637a77edac7270, 0x3db2d5d875ee40c09c336aa1d1758ef1, 0, 4),
(0x52e31ad764544cd0a425a0462e367007, 0x3db2d5d875ee40c09c336aa1d1758ef1, 0, 4),
(0x9177c6436d3648429a8b5cc133335542, 0x3db2d5d875ee40c09c336aa1d1758ef1, 0, 5),
(0xaed9d5a105a0445283be5db078e5e05d, 0x7195ab7e95f84975b253cdb896e3f173, 0, 6),
(0x971a15f952174f638fd297cac26cd627, 0x7195ab7e95f84975b253cdb896e3f173, 0, 6),
(0x7513b0cdb0d54b3d80a33902e3ca5ee8, 0x7195ab7e95f84975b253cdb896e3f173, 0, 6),
(0x328f677b67cd485c835d6f33a215caf0, 0x7195ab7e95f84975b253cdb896e3f173, 0, 6),
(0xe8332678d1eb47ec89f0efc2f203fc89, 0x7195ab7e95f84975b253cdb896e3f173, 0, 6),
(0x8e0d934199a6441791a1ebc052ab496a, 0x7195ab7e95f84975b253cdb896e3f173, 0, 7),
(0xd8b6f64a52264cb3879210553ae1ba94, 0x7195ab7e95f84975b253cdb896e3f173, 0, 8),
(0x75ce389f128549b194184eca2fe8c12b, 0x7195ab7e95f84975b253cdb896e3f173, 0, 7),
(0x6492103e6e114b758c544851bcf25321, 0x7195ab7e95f84975b253cdb896e3f173, 0, 7),
(0x84d6afeb7dd14fd78ce8229d7ab1b9ed, 0x7195ab7e95f84975b253cdb896e3f173, 0, 8),
(0x6b6ec3895d4d4967a666478c9012488c, 0x7195ab7e95f84975b253cdb896e3f173, 0, 8),
(0x54031dbd92634890bb4381debe8e349d, 0x7195ab7e95f84975b253cdb896e3f173, 0, 8),
(0x17a8ef91e4564944be91372a02bb3b63, 0x7195ab7e95f84975b253cdb896e3f173, 0, 8),
(0x635ad7e9219542f78feb44afca9fd7d2, 0x7195ab7e95f84975b253cdb896e3f173, 0, 7),
(0xe5ebe627474d4a9a843ca0c8b80bd600, 0x7195ab7e95f84975b253cdb896e3f173, 0, 8),
(0xac49d04af55e4679b2f1162a73d58050, 0x7195ab7e95f84975b253cdb896e3f173, 0, 8),
(0x5fea273996d248d3bb80d57c3a7d6ec8, 0x7195ab7e95f84975b253cdb896e3f173, 0, 8),
(0xfb0da1344eeb4d67bb3a157981cce1bd, 0x7195ab7e95f84975b253cdb896e3f173, 0, 9),
(0x58e031313387472c889d26f9aefe25b2, 0x7195ab7e95f84975b253cdb896e3f173, 0, 9),
(0x658821c647fb453798ab684531852d2c, 0x7195ab7e95f84975b253cdb896e3f173, 0, 10),
(0xec8cd677ba4e4389a94119a1c7fcb574, 0x7195ab7e95f84975b253cdb896e3f173, 0, 11),
(0x407e704d3d1041b19fc1132f54b1e65a, 0x7195ab7e95f84975b253cdb896e3f173, 0, 12);

-- --------------------------------------------------------

--
-- Table structure for table `ServiceBlock`
--

CREATE TABLE `ServiceBlock` (
  `Guid` binary(16) NOT NULL,
  `ServiceGuid` binary(16) NOT NULL,
  `StartEventId` int(11) NOT NULL,
  `Started` datetime NOT NULL,
  `StopEventId` int(11) DEFAULT NULL,
  `Stopped` datetime DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `ServiceBlock`
--

INSERT INTO `ServiceBlock` (`Guid`, `ServiceGuid`, `StartEventId`, `Started`, `StopEventId`, `Stopped`) VALUES
(0x0b9c622dcde3431ea623e4523c76039d, 0xa45310079fb643d2bc66540389b482bf, 1, '2020-10-08 19:24:58', 0, '2020-10-12 17:31:18'),
(0x3428d324f8c44d0a828813774808284c, 0x40e20a155ea8487199427f8b59c3b571, 1, '2020-10-12 17:57:14', 5, '2020-10-12 18:47:55'),
(0x2c933f9a692d44598f833e90068fece1, 0xca8da34b6e2a4d298ab0c4c0d5723abe, 1, '2020-10-12 18:48:07', 0, '2020-10-14 09:20:50'),
(0x99d6214aaa884138b14adfd7f9446d31, 0x151dec9ff9244ce3b92eec050e842572, 1, '2021-01-15 18:22:37', 0, '2021-01-15 18:32:38'),
(0x5af2d63d8e504bd4a78a39f3f5645154, 0xaa1b2c392f39497d95637a77edac7270, 1, '2021-01-15 18:52:11', 3, '2021-01-15 18:52:37'),
(0x085f8748aae040f3a3f448271f725808, 0x52e31ad764544cd0a425a0462e367007, 1, '2021-01-15 18:54:27', 0, '2021-01-15 19:04:28'),
(0x80026fa7766344dda2a1123899ddcacd, 0x9177c6436d3648429a8b5cc133335542, 1, '2021-01-15 21:06:21', 0, '2021-01-16 00:26:22'),
(0xe6db314dd3604d0791d9ea831c801d01, 0xaed9d5a105a0445283be5db078e5e05d, 1, '2021-01-28 03:30:47', 2, '2021-01-28 03:32:39'),
(0x0b5571e096f34da6b3f3e705f57c475d, 0x971a15f952174f638fd297cac26cd627, 1, '2021-01-28 03:33:47', 2, '2021-01-28 03:39:50'),
(0xb989ef3e91784fc2a0bc7085e268fc1d, 0x7513b0cdb0d54b3d80a33902e3ca5ee8, 1, '2021-01-28 03:40:12', 2, '2021-01-28 03:42:00'),
(0xfeffaf04dca94dc9a9468f4a70f2b1f3, 0x328f677b67cd485c835d6f33a215caf0, 1, '2021-01-28 10:30:01', 2, '2021-01-28 10:35:59'),
(0x6c1a9147f1334a4a94ed4ac1cc50db43, 0xe8332678d1eb47ec89f0efc2f203fc89, 1, '2021-01-28 10:38:46', 2, '2021-01-28 10:43:22'),
(0x6d11483e26924fa997e0947f2e234ea7, 0x8e0d934199a6441791a1ebc052ab496a, 1, '2021-01-28 11:54:49', 2, '2021-01-28 11:58:04'),
(0x3c0ce58f25494921a2672b2df3191465, 0xd8b6f64a52264cb3879210553ae1ba94, 1, '2021-01-28 11:59:20', 2, '2021-01-28 12:01:04'),
(0x66cab5c339004299b11352a3329b8f8c, 0x75ce389f128549b194184eca2fe8c12b, 1, '2021-01-28 11:59:11', 2, '2021-01-28 12:15:09'),
(0xe1bba8d6b5054e3da07bbfb7e7ef6983, 0x6492103e6e114b758c544851bcf25321, 1, '2021-01-28 12:31:48', 2, '2021-01-28 12:35:16'),
(0xaf311367a5de41c6b089da7c94715747, 0x84d6afeb7dd14fd78ce8229d7ab1b9ed, 1, '2021-01-28 12:02:09', 2, '2021-01-28 12:03:53'),
(0xb137fe56685b43a5814f52a28aff26c6, 0x6b6ec3895d4d4967a666478c9012488c, 1, '2021-01-28 12:36:47', 2, '2021-01-28 12:37:40'),
(0x3b486e9099fc49df8764009d5daeb6b2, 0x54031dbd92634890bb4381debe8e349d, 1, '2021-01-28 12:38:45', 2, '2021-01-28 12:41:31'),
(0x26db2a70f76c4976a44efc5179b6fb84, 0x17a8ef91e4564944be91372a02bb3b63, 1, '2021-01-28 12:43:28', 2, '2021-01-28 12:44:03'),
(0x641ba5f37e484bbab1472e29622c5af7, 0x635ad7e9219542f78feb44afca9fd7d2, 1, '2021-01-28 12:36:22', 0, '2021-01-28 13:16:22'),
(0x4c0f20d06a68418385b8aaf1e2a29218, 0xe5ebe627474d4a9a843ca0c8b80bd600, 1, '2021-01-28 12:45:08', 2, '2021-01-28 12:53:05'),
(0x472296d18d634d518b6b5a05313dcc37, 0xac49d04af55e4679b2f1162a73d58050, 1, '2021-01-28 12:56:46', 2, '2021-01-28 12:57:45'),
(0xcd15b325de8b4f95ad748f7c016de73e, 0x5fea273996d248d3bb80d57c3a7d6ec8, 1, '2021-01-28 12:58:50', 2, '2021-01-28 13:03:00'),
(0x23566de0343e49f5b93dd4b81e85e9c7, 0xfb0da1344eeb4d67bb3a157981cce1bd, 1, '2021-01-28 13:36:02', 2, '2021-01-28 13:48:00'),
(0x833e7e8a61c14efead21e42f825431f8, 0x58e031313387472c889d26f9aefe25b2, 1, '2021-01-28 13:48:07', 0, '2021-01-28 16:18:07'),
(0xfbce68e7b9ae4a52b6df4fd2126914ec, 0x658821c647fb453798ab684531852d2c, 1, '2021-03-07 12:17:51', 0, '2021-03-07 13:57:51'),
(0xfad810c14f5842b7a4c2eee0c4802373, 0xec8cd677ba4e4389a94119a1c7fcb574, 1, '2021-03-07 14:03:02', 0, '2021-03-08 19:53:52'),
(0x066981f26513499795405be2c9e1baca, 0x407e704d3d1041b19fc1132f54b1e65a, 1, '2021-03-08 20:41:57', 0, '2021-03-08 21:11:57');

-- --------------------------------------------------------

--
-- Table structure for table `Session`
--

CREATE TABLE `Session` (
  `Guid` binary(16) NOT NULL,
  `SessionId` int(11) NOT NULL,
  `UserId` int(11) DEFAULT NULL,
  `ServiceGuid` binary(16) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Session`
--

INSERT INTO `Session` (`Guid`, `SessionId`, `UserId`, `ServiceGuid`) VALUES
(0xc9c92f0ab0df40618e5310d60cf78755, 2, 1, 0xa45310079fb643d2bc66540389b482bf),
(0x205cf3aafbf6414b99168dd5a8462e8b, 2, 1, 0x40e20a155ea8487199427f8b59c3b571),
(0x96638eec0f7a4330a3e4c3b2b2791210, 2, 2, 0xca8da34b6e2a4d298ab0c4c0d5723abe),
(0x00e652b2432b48e9a25055bfd8d8d9fb, 1, 3, 0x151dec9ff9244ce3b92eec050e842572),
(0xa7dc056493bb46ed9307cf27d0021b22, 1, 3, 0xaa1b2c392f39497d95637a77edac7270),
(0x79f39f5a6ddf4aac8325e5ce41eec168, 1, 3, 0x52e31ad764544cd0a425a0462e367007),
(0xd24587a4406b4ac099f14b4f6f4e6197, 1, 3, 0x9177c6436d3648429a8b5cc133335542),
(0xf4198601e00544f0825399b4cc5bd609, 2, 1, 0xaed9d5a105a0445283be5db078e5e05d),
(0x6cb6002ec46443d59c08b9b8623e795f, 2, 1, 0x971a15f952174f638fd297cac26cd627),
(0x15ab80a7ef3a418ebf31e4b6d63a1c0e, 2, 1, 0x7513b0cdb0d54b3d80a33902e3ca5ee8),
(0x33cca06ff1f74474af4ec7e9068e8c97, 2, 1, 0x328f677b67cd485c835d6f33a215caf0),
(0xdd508a54aec2462f9e000228e2864193, 2, 1, 0xe8332678d1eb47ec89f0efc2f203fc89),
(0xa41085db6a824b8587a8ca90545ceccd, 2, 1, 0x8e0d934199a6441791a1ebc052ab496a),
(0xf54864701d6047bb86e6c9591d16be3d, 2, 4, 0xd8b6f64a52264cb3879210553ae1ba94),
(0xa3b01ff3ecae48d782c3ca898764924a, 2, 1, 0x75ce389f128549b194184eca2fe8c12b),
(0xfaff14cc6abc4571830bf8c77cbf62eb, 2, 1, 0x6492103e6e114b758c544851bcf25321),
(0xc5e69acb152d4155848334912cd67e9f, 2, 4, 0x84d6afeb7dd14fd78ce8229d7ab1b9ed),
(0x309c31c2af3f460c9a789322f5100ab2, 2, 4, 0x6b6ec3895d4d4967a666478c9012488c),
(0x7a1b66affdb64112890739294116f477, 2, 4, 0x54031dbd92634890bb4381debe8e349d),
(0xc9eb95f9b4434f528bfdc1444081d833, 2, 4, 0x17a8ef91e4564944be91372a02bb3b63),
(0x7f338d612a4146bb8a29e2ed3b96d672, 2, 1, 0x635ad7e9219542f78feb44afca9fd7d2),
(0xfbd65b9c3e8345dcb1fb96eb527d3a49, 2, 4, 0xe5ebe627474d4a9a843ca0c8b80bd600),
(0x15912c4669194de88efef5abd94ac224, 2, 4, 0xac49d04af55e4679b2f1162a73d58050),
(0x4e96cc3e3592483b98a5d69fc3a6d70b, 2, 4, 0x5fea273996d248d3bb80d57c3a7d6ec8),
(0x260b561fe042426ea242a8d7adc6999e, 2, 1, 0xfb0da1344eeb4d67bb3a157981cce1bd),
(0x28c107f04dc94cb7b19365e386dc449a, 2, 1, 0x58e031313387472c889d26f9aefe25b2),
(0x925bd01da6df457c809df79c5b9a0e9e, 2, 1, 0x658821c647fb453798ab684531852d2c),
(0xd66d57725c1b45bab998e4f6ed23be82, 2, 1, 0xec8cd677ba4e4389a94119a1c7fcb574),
(0x1adb7db3f6ab416f8016190290022e90, 2, 1, 0x407e704d3d1041b19fc1132f54b1e65a);

-- --------------------------------------------------------

--
-- Table structure for table `SessionBlock`
--

CREATE TABLE `SessionBlock` (
  `Guid` binary(16) NOT NULL,
  `SessionGuid` binary(16) NOT NULL,
  `StartEventId` int(11) NOT NULL,
  `Started` datetime NOT NULL,
  `StopEventId` int(11) DEFAULT NULL,
  `Stopped` datetime DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `SessionBlock`
--

INSERT INTO `SessionBlock` (`Guid`, `SessionGuid`, `StartEventId`, `Started`, `StopEventId`, `Stopped`) VALUES
(0xea3e7ec4da9a49408c89e62b55799d71, 0xc9c92f0ab0df40618e5310d60cf78755, 17, '2020-10-08 20:42:59', 16, '2020-10-09 09:23:39'),
(0x8f72aeac5c5045408348cac52e9e87ec, 0xc9c92f0ab0df40618e5310d60cf78755, 17, '2020-10-09 09:23:57', 16, '2020-10-09 17:38:13'),
(0x1011281ec6964137b2edadca93094c86, 0xc9c92f0ab0df40618e5310d60cf78755, 17, '2020-10-09 18:24:38', 16, '2020-10-10 08:38:20'),
(0x64acbdfbb4674b3e9efc8fb75cab7c4f, 0xc9c92f0ab0df40618e5310d60cf78755, 17, '2020-10-10 08:38:41', 16, '2020-10-11 17:11:32'),
(0x9b460441c3f94c18b5632ed993854ad4, 0xc9c92f0ab0df40618e5310d60cf78755, 17, '2020-10-11 17:11:54', 16, '2020-10-12 08:33:01'),
(0x8cfd8519141a457a9fba0f3641bab672, 0xc9c92f0ab0df40618e5310d60cf78755, 17, '2020-10-12 08:33:18', 0, '2020-10-12 17:31:18'),
(0x1023b0e41dcf4a11bb724d69a902691a, 0x205cf3aafbf6414b99168dd5a8462e8b, 1, '2020-10-12 17:57:14', 16, '2020-10-12 18:45:54'),
(0x7bc67faa170545bf8099b1ca8db5cf74, 0x205cf3aafbf6414b99168dd5a8462e8b, 17, '2020-10-12 18:46:04', 13, '2020-10-12 18:47:53'),
(0xb7c4debb9e2c431590cc9c59431472ee, 0x96638eec0f7a4330a3e4c3b2b2791210, 12, '2020-10-12 18:48:14', 16, '2020-10-12 22:29:07'),
(0x5fa6b8949dcb4bbca60712e5204793c0, 0x96638eec0f7a4330a3e4c3b2b2791210, 17, '2020-10-12 22:29:20', 16, '2021-01-16 02:38:43'),
(0x5d2790450fca459fb5c068ad498fc417, 0x00e652b2432b48e9a25055bfd8d8d9fb, 1, '2021-01-15 18:22:37', 0, '2021-01-15 18:32:38'),
(0x191873e45d8343da9b551e7a319a7aa4, 0xa7dc056493bb46ed9307cf27d0021b22, 1, '2021-01-15 18:52:11', 3, '2021-01-15 18:52:37'),
(0x49097fc5e3f34e84a0702bfb34f72126, 0x79f39f5a6ddf4aac8325e5ce41eec168, 1, '2021-01-15 18:54:27', 0, '2021-01-15 19:04:28'),
(0x42f0eeff3a12408e950a87e86fda025d, 0xd24587a4406b4ac099f14b4f6f4e6197, 1, '2021-01-15 21:06:21', 0, '2021-01-16 00:26:22'),
(0x97a50fa7213241afa9a4f59fb5d0e705, 0xf4198601e00544f0825399b4cc5bd609, 1, '2021-01-28 03:30:47', 2, '2021-01-28 03:32:39'),
(0x70b0be15714347f59ddcfd238ca3f2eb, 0x6cb6002ec46443d59c08b9b8623e795f, 1, '2021-01-28 03:33:47', 2, '2021-01-28 03:39:50'),
(0x0c527ba1899e4448a1809713c7c3ab65, 0x15ab80a7ef3a418ebf31e4b6d63a1c0e, 1, '2021-01-28 03:40:12', 2, '2021-01-28 03:42:00'),
(0x5324bab6906943d9a5945f8eab10cc91, 0x33cca06ff1f74474af4ec7e9068e8c97, 1, '2021-01-28 10:30:01', 2, '2021-01-28 10:35:59'),
(0x5fc39aeddbc34e3e914e77b908114293, 0xdd508a54aec2462f9e000228e2864193, 1, '2021-01-28 10:38:46', 2, '2021-01-28 10:43:22'),
(0xa520a3f1b022486f931aab7a48e288e0, 0xa41085db6a824b8587a8ca90545ceccd, 1, '2021-01-28 11:54:49', 2, '2021-01-28 11:58:04'),
(0xe4755eec3c484837bdeaa5e301788d2b, 0xf54864701d6047bb86e6c9591d16be3d, 1, '2021-01-28 11:59:20', 2, '2021-01-28 12:01:04'),
(0x1ca10e79ae334c8ba9dc0d1a946e4f25, 0xa3b01ff3ecae48d782c3ca898764924a, 1, '2021-01-28 11:59:11', 2, '2021-01-28 12:15:09'),
(0xaa6792e2348a43868fbd39cc30e8d0cc, 0xfaff14cc6abc4571830bf8c77cbf62eb, 1, '2021-01-28 12:31:48', 2, '2021-01-28 12:35:16'),
(0xd2b30ec8122f4501a6947c694cc0b30f, 0xc5e69acb152d4155848334912cd67e9f, 1, '2021-01-28 12:02:09', 2, '2021-01-28 12:03:53'),
(0x766ad7404c574c23a7e35a084f01a3e6, 0x309c31c2af3f460c9a789322f5100ab2, 1, '2021-01-28 12:36:47', 2, '2021-01-28 12:37:40'),
(0x11aa221cf353429e82c49ff2c1e81268, 0x7a1b66affdb64112890739294116f477, 1, '2021-01-28 12:38:45', 2, '2021-01-28 12:41:31'),
(0x95715e67083d4158a544632b79dfd4aa, 0xc9eb95f9b4434f528bfdc1444081d833, 1, '2021-01-28 12:43:28', 2, '2021-01-28 12:44:03'),
(0x695c450ce5a04e0e8fffcfb085ddaa2d, 0x7f338d612a4146bb8a29e2ed3b96d672, 1, '2021-01-28 12:36:22', 0, '2021-01-28 13:16:22'),
(0xe449f4e5ee034ec198d2eb3a285fb88f, 0xfbd65b9c3e8345dcb1fb96eb527d3a49, 1, '2021-01-28 12:45:08', 2, '2021-01-28 12:53:05'),
(0xad5c7534ce1e43a189ff0c5f6264a5e4, 0x15912c4669194de88efef5abd94ac224, 1, '2021-01-28 12:56:46', 2, '2021-01-28 12:57:45'),
(0xe1280c46a9e64feda0c321f8e7f6d768, 0x4e96cc3e3592483b98a5d69fc3a6d70b, 1, '2021-01-28 12:58:50', 2, '2021-01-28 13:03:00'),
(0x3ae9a0817fcd4bd1b5a2bd63c235b1d3, 0x260b561fe042426ea242a8d7adc6999e, 1, '2021-01-28 13:36:02', 2, '2021-01-28 13:48:00'),
(0xa7a59765723d46cd90427c8700df6410, 0x28c107f04dc94cb7b19365e386dc449a, 1, '2021-01-28 13:48:07', 16, '2021-01-28 15:25:05'),
(0x6c6e28576c9a4d47ba1caff78b0bb544, 0x28c107f04dc94cb7b19365e386dc449a, 17, '2021-01-28 15:25:24', 0, '2021-01-28 16:18:07'),
(0x1de9eaf8db3442b79d70b63d6b9893fe, 0x925bd01da6df457c809df79c5b9a0e9e, 1, '2021-03-07 12:17:51', 0, '2021-03-07 13:57:51'),
(0xe64f393863c446be980a81b9be3c8bfc, 0xd66d57725c1b45bab998e4f6ed23be82, 1, '2021-03-07 14:03:02', 0, '2021-03-08 19:53:52'),
(0xe7143cb09c884628be5b04cdd8e29bd8, 0x1adb7db3f6ab416f8016190290022e90, 1, '2021-03-08 20:41:57', 0, '2021-03-08 21:11:57');

-- --------------------------------------------------------

--
-- Table structure for table `SessionIdle`
--

CREATE TABLE `SessionIdle` (
  `Id` int(11) NOT NULL,
  `Guid` binary(16) NOT NULL,
  `SessionId` int(11) NOT NULL,
  `Start` int(11) NOT NULL,
  `End` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

-- --------------------------------------------------------

--
-- Table structure for table `Settings`
--

CREATE TABLE `Settings` (
  `Hash` binary(20) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

-- --------------------------------------------------------

--
-- Table structure for table `Site`
--

CREATE TABLE `Site` (
  `Hash` binary(20) NOT NULL,
  `Dns` varchar(100) CHARACTER SET ascii NOT NULL,
  `CategoryId` int(11) DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Site`
--

INSERT INTO `Site` (`Hash`, `Dns`, `CategoryId`) VALUES
(0xe0776d6a18e3cbb2db37c50d2dc771a5b7d9a5d6, 'sosej.cz', 1),
(0xa8be9033f6947de0b6af14fce75ecc3b2931dc21, 'instaluj.cz', 1),
(0x2494d1cb82c6fd499326e9a0e9ac593ce745554f, 'studna.cz', 1),
(0xe4e52e61f34dd099c07531da98743343fe43a67f, 'softmania.sk', 1),
(0xb2e071068fd2569fd9066343b6e05fd031191ca0, 'dwn.cz', 1),
(0x5a4963efcd79a2983a1a708aef73561c706bb9b5, 'slunecnice.cz', 1),
(0x66c39b679b2e8e71690fc41fcbb883b2f255f0c7, 'xvideos.com', 2),
(0x1699c7ad35d1f4e6291a4132382a96baec3cd01b, 'echo24.cz', 3),
(0x5b078ae6536d843dc4085af2dc42c81253c02c46, 'idnes.cz', 3),
(0xc2f98b4323af4a628acc21707a9a5788a649fe4b, 'novinky.cz', 3),
(0xc74f1e8b1aafa00b0becf744d76f6502c38bcfdc, 'xhamster.com', 2),
(0x7f4fec7be604eab2a71282aa70bf137c565ba370, 'invia.cz', 4),
(0x2d0405991b803668197a30c004b19fb3177fa231, 'blue-style.cz', 4),
(0xb1c8252de4e98a69d03bfa9916be8c9deb331aed, 'eximtours.cz', 4),
(0xb7c70898d90f5bb3a32353817e451b646b40299a, 'facebook.com', 5),
(0x465806fbb3547c258cfa20becfef6e08f41c233b, 'twitter.com', 5),
(0xc73943e9545a1149e6f9e42508ffae852b216524, 'lidovky.cz', 3),
(0x634866bd08c51ae791c0a9f14fbef13682115f2b, 'alza.cz', 6),
(0xb358bf33c4b994ed990b456c3d6dd8a27fa6896f, 'czc.cz', 6),
(0x627caa5f81fb6405655fca78df3e20ed2e848ef8, '5vorflug.de', 4),
(0xb6e48db837a651b6ec46cef5f842e5285188a52f, 'tui.com', 4),
(0x56cea5c2b408989ab067adcb787d0f99209bbe07, 'ebay.com', 6),
(0xcba7f6fdd5505257049271feace4ddd028dbaae2, 'download.com', 1),
(0xa31a4424ec1a4c4e803f6b4d7aba1e20a70f3502, 'respekt.cz', 3),
(0x459ee91d2c2d9045d63a0dbaaa20ffb519537d9e, 'reflex.cz', 3),
(0x1454183fc446bd03ee4d827170758dab6dfadeff, 'blesk.cz', 7),
(0xb2cf43f05ef46a4eabb79c0b40f3adc282be524c, 'ihned.cz', 3),
(0xfec388f3cd1fa41f5a99e528dd6f81864d75c715, 'bonprix.cz', 8),
(0x4497c587e9b41c04b10045e9c1e382d344bf7142, 'otto-shop.cz', 8),
(0xab64f1e6e57fa1c39db22503d35e0024fab34aaf, 'account.activitymon.com', NULL),
(0xbe058d58089e0529acae1549f12a48343aaea971, 'dev.activitymon.com', 24),
(0x149de592fd57b66cb29b1c769f4a34ef2bdf2192, 'rodicovska-kontrola.cz', 24),
(0x621867b153dbd7e872f1abece5a148af877ada5a, 'parental-control.cz', NULL),
(0x2bc6cd07004ef029dd46b9dc1ebca51cfa4d923d, 'activitymon.com', 24),
(0x47a2d6a0bad37bf7bbbf0ec4f3e4c967027f8695, 'activitymon.sk', NULL),
(0x74fdcce7215eaa42cc1771bf633c72e79b9297d6, 'activitymon.eu', NULL),
(0xaf8fd8010cd1f92fcb4db63a77a4c9f592bc9770, 'cloud.activitymon.com', NULL),
(0x752767534dd730dd0b73f44e18ce6120eb904f40, 'rsvihalek.savana-hosting.cz', NULL),
(0xbaea954b95731c68ae6e45bd1e252eb4560cdc45, 'google.com', 33),
(0xac440b6ce89887c968ec367bc1f58bf18f523788, 'dev.mysql.com', NULL),
(0x3f514383d902385f942391822be1409a21d1036c, 'sony.com', NULL),
(0x008bfb06e13a771c3ed2978ab813551c95ba6951, 'playstation.com', 28),
(0x6b657c093cd101b63061ef95585ef2d45d15766c, 'sofe.cz', 29),
(0xad4a3b2260cd11f11e7dae4938738db0d4f6c530, 'uoou.cz', 15),
(0x51b5021b561709dbd164562aac674680817da72d, 'webcontrol.savana.cz', NULL),
(0x666d491f8f55b56f0a954f20343c9736eea51fa9, 'w3schools.com', NULL),
(0x1c47c0935fb06c54999016d0e3ea1518ae6cd506, 'seznam.cz', NULL),
(0xa1ba3bf9e9559b806137886a62a789c9395cdc3e, 'armyweb.cz', NULL),
(0x6a79bab525cbcd48441755609fd0235874922804, 'toppornsites.com', NULL),
(0x5e1f4f7baf524cadb03dbbffde68dc8c1ef253e3, 'pornhub.com', NULL),
(0x444d00563fb36703d5d40ab0b24e57c041debb75, 'xnxx.com', NULL),
(0xa985127806ef42d1c4aee3410db94f58835e10fe, 'youporn.com', NULL),
(0x4736f173f7e5f3bfcad361c335401043cd33c313, 'youjizz.com', NULL),
(0xced8d0888c916bc86b3a0525ed1005caffb22db1, 'hclips.com', NULL),
(0xf8475fd11cebed37ac66ea4ce0b2bdd7c5c423f5, 'tajnyzralyflirt.com', NULL),
(0x12efce51c8de2213f993fbda04e979ac17a75f0d, 'porn.com', NULL),
(0x251fe3c41ac5c34de9620b48b05a3810d3a5886a, 'tnaflix.com', NULL),
(0xca35502391031f870b746e6a64b8d9e886e3b583, 'syndication.dynsrvtbg.com', NULL),
(0xc8cc0578260367275921a9f6ff59b51f54fdce5c, 'junbi-tracker.com', NULL),
(0xdb6c7201c6f29d43fedb1ac0dc0bdb169530cc50, 'sport.synottip.cz', NULL),
(0xf03ff6706fcded3fc3764487a3f0620ec5049b2b, 'tube8.com', NULL),
(0x37465874da949fa0c18f28d4d1725e211ebf65b9, 'spankbang.com', NULL),
(0xc87efa37c185a4a272cf90f61af5af5286216f0d, 'drtuber.com', NULL),
(0xffa02999ef808cd90ff690b401e973217f99b74e, 'vporn.com', NULL),
(0x11475cb3a0a9d3ef2d6e22c59dd3d15c29c57369, 'spankwire.com', NULL),
(0x5cacb4ee805dd23fe65ab3e1a61b94a6d38514e0, 'keezmovies.com', NULL),
(0xad2d01d9e484de7938842d041b7ca9f70830523a, 'nuvid.com', NULL),
(0x5979d06fafc608aa2acaaac1f40a47ee163ebc1a, 'sunporno.com', NULL),
(0x855bf5b784a4f525cb97f4714cfcefafff2f36d6, 'pornhd.com', NULL),
(0xb59b1e515e7b43fb8edd88b1142983964eabe557, 'porn300.com', NULL),
(0x2f8ff89f1c67303bbece73640826e3fa9d08d968, 'sexvid.xxx', NULL),
(0x691c42cf6c91143a908566813b031eff9d851b54, 'zbporn.com', NULL),
(0xda39a3ee5e6b4b0d3255bfef95601890afd80709, '', NULL),
(0xd075e7695a0d73bb397fbced3fcbc062ecec5036, 'cradver.livejasmin.com', NULL),
(0x7f259d02f352698ea5075c71dee6314fc77fa053, 'bobs-tube.com', NULL),
(0x04c86bdf5a834bf389c807f420d5ac596b87e8b2, 'xbabe.com', NULL),
(0xeb1b4c9c81fb3d06b58e33f5a65bff6268f25c73, 'porndroids.com', NULL),
(0x9f1a71e6254eb47098085862b03fdab8dc964a6f, 'tubsexer.com', NULL),
(0x19ce216e446af8c7edab367380e960d0a9ec3e83, 'befuck.com', NULL),
(0x58762cec91442ce7e8a75c525a37ec0d8825e075, 'masseurporn.com', NULL),
(0xbf9fa65f57eb8df1acab98b4ec7a085292b2056c, 'hdmovz.com', NULL),
(0xa8a86eb197b3e551f22b6a5b8fcd4fba0ab8ac9d, 'pornrox.com', NULL),
(0x894a35b819e2eff1c002ffba1657b645643dd055, 'pornid.xxx', NULL),
(0xdef85fbc74a8ede8044d078a5ce1f8e3067ec130, 'inxporn.com', NULL),
(0xf9634b73fbb45fd3c7db392284eac4eb568abd23, 'slutload.com', NULL),
(0x332970acddeec5a48d60cc6c7e51d55890cc9c1b, 'proporn.com', NULL),
(0x6e5b67d32bdd76b14e7fd5ee4ced150c02d61138, 'fakeporn.tv', NULL),
(0xe73b5ad023ca9facbf922d2f83e2f139cdb97004, 'pornhost.com', NULL),
(0x3be9e221ac25ff2ae45a271aef80a490b042b9bd, 'handjobhub.com', NULL),
(0x788facce961cdcb24acc78ff49c6898ea0f39891, 'tubev.sex', NULL),
(0x8302071917742780af17cb49bfcda92f1e125842, 'vpornvideos.com', NULL),
(0xcbe14c673eb715640aa63605094563994d6cb8e0, 'porn7.xxx', NULL),
(0xd06eec6e2b02966785c9d4084a5a5f19facddca9, '24porn.com', 2),
(0x65e1f648feda9f1b6df24295a983e13d2036b285, 'defloration.com', NULL),
(0xa6b7e987ff2587824a53871383bbd123f241c1f8, 'pornrabbit.com', NULL),
(0xa779a2ca5adcef382080da90c40366c4287abc13, 'fux.com', NULL),
(0x18c2e28076b6811abb15820764b50f6933ab051a, 'eroxia.com', NULL),
(0x07d06c252c94715c58b8c3046d9a7de0929d0e04, 'hdpornvideo.xxx', NULL),
(0x07696812b1bbc182c1e71ce42d7c2eacb55443fb, 'apetube.com', NULL),
(0x6d1773bdd86c6f148ce5af4df1a2a82389eb7dd0, 'metaporn.com', NULL),
(0x72c9e0ea19c34395a2a44c74ed6e818ecf7862b8, 'elephanttube.com', NULL),
(0x273f0b2cd8170a25141eb0de7c0ee907f093fc13, 'hotclips24.com', NULL),
(0x5f5bb09a7fac5d729b6f23cc349e9318b1ba5510, 'syndication.exosrv.com', NULL),
(0x46914586ca2d7ca8c92f98868fdbda2e5c82763b, 'synottip.cz', NULL),
(0x6ae8ae30f6aedc82be653559fb8806f243811aef, 'nu-bay.com', NULL),
(0xa9e1c158644400ed169d473204c665aace13931f, 'pornerbros.com', NULL),
(0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47, 'amateri.com', 16),
(0x588543da78b98a231bb698b8627d97c0525d3e96, 'videosdetravestis.net', 13),
(0x3937fe6db02ed48c6a82a1e72e14197abc3d8200, 'istripper.com', NULL),
(0x129135f3793642bcabd150df101da2602f574b02, 'fuck55.net', NULL),
(0x41215f64a99d3be1b95d65aaee80229ed6c3a410, 'beeg.porn', NULL),
(0xbd31bc35b8e0866a0192519e3c0e010346c8a3fc, 'tuberbit.com', NULL),
(0xcb5a8d09ae3f304f4a0ace056cc5c953cd4387f2, 'hdpornpictures.net', NULL),
(0x3b7c76d3c49db0a8fafa356ecbbeb4bea73abb87, 'fap18.net', NULL),
(0xc7de215793b354b925d6522aafc0c8c6150acb5c, 'tube.ac', NULL),
(0xf668c37edec1a84ae38a01b7b3512d7b4d1824e8, 'redtube.com', NULL),
(0x9904c77778fce6c9b1853b430ee8240114e1a67c, 'doublepimpssl.com', NULL),
(0x8f5feba04d0adbc1e1b29ded90792700f4e90307, 'cz.bongacams.com', NULL),
(0xaa2fcb2d5cd7e89f4896a3febdd42e334772bec7, 'gaytube.com', NULL),
(0x9ca05afb1a49f26fb59642305c481661f8b370bd, 'docs.microsoft.com', NULL),
(0x09308213c11f1713bc32ae06fb7911e67d4101a2, 'qustodio.com', 24),
(0xa311470405de5030c9ef52eaecb8068447ef82dc, 'fuqer.com', NULL),
(0x79490b96685d97bfa84d2908c5e2198727ab1782, 'pornxxxvideos.net', NULL),
(0x92074d6884e9ec8f33b747f29e1d8982b48d3dab, 'nic.cz', NULL),
(0x14f73059c6a8e45fc05d64a9e729c0a950d0b2a1, 'login.szn.cz', NULL),
(0x3d499ef80873694c4bab4099f1221c5d8ef880d6, 'jakpsatweb.cz', NULL),
(0xa99efc995084991f6d3a445039bf48928d79e343, 'last-minute.invia.cz', NULL),
(0x6e162fac370374d72ed936c741ef9077270ecc83, 'savana.cz', NULL),
(0x3ff46c6ec5aa775675bd365d4c63a56307be10d4, 'google.cz', 33),
(0x48c183b222ce1f7c34209d3e4948f514e2721b45, 'guidgenerator.com', NULL),
(0x0e0c78c72d4215bccbe4a8ad0c0234bfb9998b88, 'nas', NULL),
(0xb53daedb6059356f00bbe60118fd6ac9c478a91d, 'denikn.cz', NULL),
(0x22727750e00f24ae720782909fa10d813e0d0e6d, 'dolls69.me', NULL),
(0xf965e5402d5b43d90b90c9e10af7d9c275dcd485, 'galleries.private.com', NULL),
(0x108eb0b90f66af81a05e3c6b81cb8af44e365d48, 'private.com', NULL),
(0x45dc9990790f4bd7f363b30b0a9f659ce26faaa6, 'erotickerande.cz', NULL),
(0x1b274516ac601c1dacbf2501a87198adb0468b68, 'linkedin.com', 5),
(0x27d014b34d16558985b4ea42521402dd04fff424, 'teenaxual.com', NULL),
(0xa4035e890b721c1fa1daa3e706e59fc5b8ad43df, 'filesmonster.tv', NULL),
(0xffe5892dbe288e36275b732d8b8485a80235ee39, 'sortedxvideos.com', NULL),
(0x235c6957c7bdfc814fa0e083df2c68e2e60e8a1a, 'ps.popcash.net', NULL),
(0x3ed0bf2c24aadbff8fb789f932dd398e47a4c5db, 'ruzovyslon.cz', NULL),
(0xcda61f98fef8e1e8189d657ad4c072f327b90b46, 'girlsuhd.com', NULL),
(0x79e4b4482450ea460d3cd1829b0dab74dff2442a, 'view-source:https', NULL),
(0x8dac52625b040388b47af979e7d32e563710b7ad, 'archiv.ihned.cz', NULL),
(0x8dc54d1bb630b55d4e9d210318e15c2009685d9b, 'jsemholka.cz', NULL),
(0x3b895afc76b3158e5cab5dab889a0490248525bb, 'analytics.google.com', NULL),
(0xb53fdf0e22d4277d562da0513da0cb8bee7036de, 'vfn.cz', NULL),
(0x7dd0214ff1bf3c61545994ecef971388b582406b, 'php.net', NULL),
(0x62d7ec0b2e7da550061d2c283b15b668dd53a8a4, 'asian-porn-best.com', NULL),
(0xbbb0b5afa188f5783658b2a4f67fb23e656aacf3, 'youwatchporn.com', 2),
(0x5093c55b629c33277250d9bc2fb3f74da8a75897, 'bornate.info', NULL),
(0x13513c1a7f3b2e4f4ce7adc075a58c311c380534, 'thethandarinhec.info', NULL),
(0x6e88f8c901f8b210d8a4634ba5411990ec6220f7, 'realwifetube.com', NULL),
(0x971c419dd609331343dee105fffd0f4608dc0bf2, 'file', NULL),
(0xd1f6640035aec67523e309483c73e0aaa9ee6caf, 'stackoverflow.com', NULL),
(0x2c3c807b9ed7772aaf3c52ba1791e8bc1fd3851b, 'firmy.cz', NULL),
(0x96503ba23c2bf82efa5f3d3dac9aecb615f0fdda, 'defenddigitalme.com', NULL),
(0xe55466b30615a0cfd4a35ce44d6d7e65b22152b9, 'hosting.blueboard.cz', NULL),
(0xb241f6d38669a3c1651cde4ef8a5be1c37d21503, 'travian.com', NULL),
(0xe6094fa4ef11d0b7bc018b622bf904b499a8a47c, 'wbb.forum.travian.com', NULL),
(0xc49cb75a0af2b654da9b8a7fcb7f572b8156e040, 'sreality.cz', NULL),
(0xa41325d981c12bc096137a66f550534ea544e6b1, 'forbes.cz', NULL),
(0x7c9df1b3d359da471e96f22fb815a784f2876df5, 'euro.cz', 3),
(0x658887e67468a7e0149b4efa56c04e066cabbd80, 'video.aktualne.cz', NULL),
(0xa848481d1d071808649709ef8d14015f48329ac4, 'forum24.cz', 3),
(0x6b909bc1a9377ffb803ef7c3be5994c6b807ee3b, 'code.kiwi.com', NULL),
(0x496c8c6c7ca114d8c58c4c71f087652700d61f64, 'atomer.cz', NULL),
(0xf1a10408e5000603634069ae1cc396f3640e9984, 'iplocation.net', NULL),
(0x2f2d1f49884bf6dbf6b0a382bd91308a97076bc4, 'frankbold.org', NULL),
(0x0182af2951cb2291d5833d4f268293c3e68b32c4, 'mobilmania.cz', NULL),
(0xee88383142da014d4875bc1d74db572a0611a304, 'googleadservices.com', NULL),
(0x9e5702b3b2ceb80d6cad45c2c9a4a1a2f3da9355, 'hotel.invia.cz', NULL),
(0xc43b840d4dd29886b50e32520c632a34a46b2bca, 'play.google.com', NULL),
(0x0d30f357aab52e6f288eb308fd7c33cd70ba951b, 'click.e.ea.com', NULL),
(0x31bb7bf5f14a701de5976f8c6dd1ef7a54e32a13, 'ea.com', NULL),
(0xc0fc7f1afcf4c771aff7c422e3a143740d78e0ce, 'dm.sputnik.cz', NULL),
(0x717d013c60ba0f926195c0c0584abc81ed341252, 'cz.sputniknews.com', NULL),
(0xe015522c5c08ddb9a2358bae3c31bdd4939b7412, 'parlamentnilisty.cz', 27),
(0xb859669b8328eaceec8425244cef979659dff6fc, 'eobuv.cz', 11),
(0xbf9e791b0259cabfeef5184f6f65088ef8b9dc38, 'parental-control.org', NULL),
(0x01dcdf8c54d7fc6a66a07c12c52c557f5997f901, 'ib.fio.cz', 17),
(0x51d827e847e72d4ad1e7de43b7315b6577f0288a, 'csob.cz', 12),
(0x5ee42463a7932fd0ecd976bee21a99a8288ba14e, 'csobpb.cz', 12),
(0xdcd7f8f47fe944f55bc69462a91288628a820d4c, 'csobpremium.cz', 12),
(0x45594fbced25c49680cc548b126ab919c99a1dea, 'slovnik.seznam.cz', NULL),
(0x4e02b830d415c6bce5f46b1fc14d4004d5fd47bc, 'e15.cz', 3),
(0xa6a2fa3d5b6db29ef9a38ac79d87ffdc325cee12, 'zive.cz', NULL),
(0x0d6bdff016c23e201b5739424fa226ac3e8740fb, 'doupe.zive.cz', NULL),
(0x35fecafbacf21d647a32f27d985aa11e021c2ac7, 'digiarena.e15.cz', NULL),
(0xbefc806a33aba9c8c1fa0b2f9164202f726a4651, 'csas.cz', 12),
(0x68db09d1de86d3c75167ee0b2cc953e040789811, 'stoplusjednicka.cz', NULL),
(0x3b8aa8bea5908fb563e057976cfa7ede8aed735d, 'denik.cz', 3),
(0x99e9351df90ad6a0630f63ca472426d61b1e617d, 'games.tiscali.cz', NULL),
(0xb783cab713e6549ed306c059ef0e63c00c561570, 'aplikace.seznam.cz', NULL),
(0x229b3e93e10169a4a5a5ebca06b1ff8eeaca2512, 'volnamista.cz', NULL),
(0x293d5779b23ed3971d05d7c312d6b0ec1fb42365, 'lide.cz', NULL),
(0x6292f0a9d981e7ae618dbc4bfdbef934f77909d9, 'zbozi.cz', NULL),
(0x3bd5fb3f0d9f7e7f5f7eaa52dc45bce6154aedbb, 'pavel.kozar.cz', NULL),
(0x8e2eeb74b82cc233b27cad5ef4ef42e4614432b5, 'hry.cz', NULL),
(0x4c8f13b130944216d6ca4941e866eb15a4b6c661, 'k9vidz.com', NULL),
(0x0abf5e69338523e754e4037a6ccac7ef843b3885, 'animalsporn.net', 20),
(0x2434128d0af0a33b3c864c66de3f476c08ff146f, 'zoosexfarm.com', NULL),
(0x9413331408f95ab78aa7b690e1e1da256150f724, 'zoo-hardcore.com', NULL),
(0x9438a9d7ce82abd0ce71823f723f06dbd809326c, 'dogofcum.com', NULL),
(0x8b52c869581e174f193567e407dbec885373a57c, 'animalincum.com', NULL),
(0xbaf822d55e5feda9c29a39c94ce3b6f2927bbc71, 'sexmix.net', NULL),
(0x9abf1ab8cfb71922585f83e86d5c11b5261a1231, 'horse-cum.net', NULL),
(0xd3baed6b4ec22c339feea0860047f7c49a9c5029, 'sexmotors.com', NULL),
(0xbfb0ed7614d686b6a1d3f8c1f70bab7ede5001cf, 'pu.trafficshop.com', NULL),
(0x5813dc5c59d33a5a7c8286c566ad25bfc59d3035, 'pornohaha.com', NULL),
(0x4e5febe3ac5bfdd07fd88a4c1733913541aabe8d, 'animalforsex.com', NULL),
(0x96ce3b0e37107448c93e45cc6a4bf0a389f69f72, 'pcworld.com', NULL),
(0xab30b0a68b877a808cc106a762a63655f0b7e01b, 'fucktonite.com', NULL),
(0xa8b32d95f8443e70299a0f82b592c15c75ba43ef, 'secure.hustler.com', NULL),
(0x140a196a842c3ba80d0aeffd50431c9273e0d4ab, 'hustler.com', NULL),
(0xc98dfec8128b2daa031bc08f836b1eb3e8e22fc5, 'cartoonporno.xxx', 21),
(0xe13b2a90bf864183a5ee1bf879ae41813eca623b, 'godaddy.com', NULL),
(0xc7cd9159e9c179541497162e307ce75aff4c2a43, 'reddit.com', NULL),
(0xfe98ff0b1ec98a55011de691e8e148f6731b42dd, 'pasted.co', NULL),
(0x0779412bf70be26f25130ec621a9824d641b7d98, 'stileproject.com', 2),
(0x8a0566c3967fc6a7f8dc7bba014a286cded78031, 'cartoontube.com', 21),
(0xe596b78363b748661a60c1f7cfcc5c3b4c0135db, 'pamela.runtnc.net', NULL),
(0xe10f5bfc1177feae4e42baa0b97a8d087b813e80, 'akcniceny.cz', NULL),
(0xc8c868fe34d480e4877d5ca0af582822cb2c4857, 'hqhost.net', NULL),
(0x5bc2fe10729311c5cd2e3de8ce4a4a2513aecdfa, 'google-cz.findyounewtechhere.website', NULL),
(0x33cdcc4ea566adc6eb224ada809b30283e9874a2, 'mediadiscovery.net', NULL),
(0x024d57a23bc31c14b7badbb6587eeb7058c0ed03, 'a4w.cc', NULL),
(0x8f3d81731d623a2a8bd2914cda57c96192938088, 'affaire18.com', NULL),
(0x983f1b136152652b3614c82866068390a148360d, 'nazory.pravda.sk', NULL),
(0x15697ce532661e517ae38beebb75a092c4b5844c, 'sme.sk', NULL),
(0x9d7e2bb58043db328c6f7f7fbdecce1257228fe9, 'hnonline.sk', 3),
(0x1af2dc71ffb4f78a0f48ae8d49c54a8e1656d910, 'noveslovo.sk', 3),
(0x2739e1987ab7b90f8088bac10ce6a5686508652d, 'bratislavskenoviny.sk', 3),
(0x440bcf2f80cd9f09ed51892fc7962f4600309be1, 'poliklinika-budejovicka.cz', 26),
(0x27ed7ecab80a68650d31ea2c572a87452e16230c, 'aeronet.cz', 27),
(0x1865702ebd7b81e31d8a55457b821535b98547cd, 'xbox.com', 28),
(0x9b2d9c6e6fabe31afc9fb580a1647f71757d9180, 'eset.com', NULL),
(0xc69ad6abeed0399a3590d964129c2bed139e0ceb, 'oreilly.com', NULL),
(0x5a77fb2d14e858254e1a15ccb1f4f65e6a949574, 'finance.cz', NULL),
(0xf52d92b55d1e5fa6d968ba67011e8876e81bc62f, 'cnews.cz', NULL),
(0xaff8f8edffb4f4dfab1a1891c0a911d57ff7256a, 'edna.cz', NULL),
(0x365b6acf492a655a9d7f5b47d140050712e004a0, 'isport.cz', NULL),
(0xc7e8002d7bfc352b89607467cfa4406945bf20f4, 'tyden.cz', 3),
(0x279904033e4e83fb0832f74bd26fe6ac31b656d9, 'pctuning.tyden.cz', NULL),
(0xa695e0ef8dc2e58fe3e3490c3f2b3c6db107b25e, 'jakbytlepsi.cz', NULL),
(0xd1c1f306c553a9d5db943b84a28d39db4629b1e4, 'moneta.cz', NULL),
(0x4214893f5fa8240f2cafbe976047ff9038d47ee1, 'bezpecnost.csas.cz', 17),
(0x1a41038b92437057ff12ce371a558d490d8dca98, 'softpedia.com', 1),
(0x4b60ea0dad0d43718b034a09ae6f62f723552a8d, 'stahuj.cz', 1),
(0xd5fdb42b14d8e4fd1d68f425e453801bee3c082b, 'mokry.cz', NULL),
(0xd6fbb358624b1dfc94206b2a3902a47c01e7a2d6, 'prazskereality.cz', NULL),
(0xe7d2f96fe2ede8cacb7968ac1510278fec4457a1, 'pravda.sk', 3),
(0x24acea412ef514003126b32ec6f9641015d3632b, 'lexus.cz', NULL),
(0x2e538bdabbf7981c4b00a668872c198c0eb94861, 'dads-banging-teens.com', NULL),
(0x43a6dd8ac139ebefe886fa7081f7f37aa356d93b, 'mfcr.cz', NULL),
(0x66dcbadb1d0bdca1c7b76b97b34f6994fdbca1bd, 'mvcr.cz', NULL),
(0xedf68f296519d265f1a3dbdd8952ca47c9f8edfe, 'mzcr.cz', NULL),
(0x26acd935ee4b696f34325c3d769a71c1a1256e88, 'mzv.cz', 15),
(0xaa4fa45ec2545e765ace9a48edec3d029cc819ef, 'mkcr.cz', NULL),
(0x5a242c5afa4fee72a6c69705d1a6723acf7fb0f1, 'sberbankcz.cz', 12),
(0x680508c89585bc8fa48af00f979fc57bdfd17cb7, 'camsympa.com', NULL),
(0xb08e80d842266c60b1a6aebae54dcfbe53b96a1a, 'netangels.ru', NULL),
(0xbda2ba2449b72f45ae55bcc2deadb7af50ce8ae3, 'ccnetwork.com', NULL),
(0x6a893957b96448c134bb3162ddbc8852427a95d1, 'domainmarket.com', NULL),
(0xd877b28350b13c0b725a4572ae9ab25384c6c541, 'eum8.com', NULL),
(0x3d6c2b8fe633576dc94f908ff67de440817748d9, 'vip.3luol.club', NULL),
(0x39c4db8a8834026b06c9da1cf86b631e296e384f, 'usd.dauid-iep.com', NULL),
(0x385c49844a429dc045fd83faf186a37a546c27ad, 'adultmmogame.com', NULL),
(0xfa6a9acc34abd4590b95d861bf35510e1e812109, 'zoot.cz', 6),
(0xa96ccf5cb5a6829428b4d029bda7bb0e0d9a6740, 'astratex.cz', NULL),
(0xc7f432d2b0019f620be694d30b799d83410967bd, 'ltx.cz', NULL),
(0x9bc413f0a5e0561cfda721a87c352f4337a3851f, 'mapy.cz', NULL),
(0x640b4c1869c823b29d6923b07493b4240a7b9869, 'kudyznudy.cz', NULL),
(0xa0e64d22b7bf5a129a0dff0b966c009756ea6977, 'akce.aeroweb.cz', NULL),
(0xa51e6983e7e6bf6f411664e0830a5f7eb3660485, 'aeroweb.cz', NULL),
(0x4894387e2a884c2f5823bef1b64aae36195057c8, 'vk.com', 5),
(0x3a6825e15ad54e2ec3a8f096748260c0fad83738, 'zdravotniregistr.cz', NULL),
(0x8706ac50e14c75885c9a25e75827b93961df311f, 'punishbang.com', NULL),
(0x15896e66dae78cbfb5dc7d2e8ab4deb49a74545a, 'kink.com', NULL),
(0xd9f7b48e17f665c201b18ff62a6d685f7f5c8e76, 'rb.cz', NULL),
(0xc2663f47574498c45bfcf80e7b8232b84e15fd58, 'bezrealitky.cz', NULL),
(0x1a50db0b406b4d3a88ff513c4ef4b68079824e4e, 'azareta6.webnode.cz', NULL),
(0x14391482374d1998d6f0e4458a82c5782c7eb76a, 'azasnic.webnode.cz', NULL),
(0x06252e37318dc5e20c03ed8c995d6ee4963a721e, 'instagram.com', 5),
(0xed8ec2b4397e7fdfbf1f65fc698691f79ad7a918, 'sony.cz', NULL),
(0x7598dbff4d5a528481dd9cd981cbdcaf64ee8b1a, 'perverz.cz', NULL),
(0xcbfbaa778510c19a940ce3e5208360a0a03e991d, 'nintendo.com', NULL),
(0x0e3ff35cfd78ce400dca258217273812a0bcb3ad, 'msi13.msn.com', NULL),
(0x000db143c437c881c1287c0a0c2e7b7a0e88ff3a, 'msn.com', NULL),
(0x2f5bf4c8e9ff1478738af00af07acf4ac79b1e25, 'bing.com', 33),
(0x7c95da8de958794a170d9faf8db3734a1ccbebe3, 'ashemaletube.com', 13),
(0xa3275e12b05211c2304170de44394470530810cf, 'conversecz.com', NULL),
(0x7f75bafadcb5a5f8df37e6a95bdfeb15b99cfc81, 'pervers.cz', NULL),
(0x8ae916f8f7e9d65aa1b713e1dc36aeac6f06660d, 'sk1.sk', 3),
(0x39ec0818d3c44d03f9089c050e1f9db17c0b81ad, 'bestxxxsites.com', NULL),
(0x6feaaea728e6533b8c2b8bd348de8f366bb5ea33, 'parental-control.com', NULL),
(0x7dc0abba515de94f35cd56e81d82350ba72934f3, 'spotrebitele.dtest.cz', NULL),
(0x1374a5e1a3e6dc1949bc78f72321c3e4e7e7cbcf, 'dtest.cz', NULL),
(0x1478c028a16709cb32d8b1a69ccca032ca1d9ef5, 'pos', NULL),
(0xf80f50c564291942557447d1177ff1800af2eaec, 'postn', NULL),
(0x9b466094ec991a03cb95c489c19c4d75635f0ae5, 'post', NULL),
(0xa5d87fe13983da5f917c7f1ab7b2f744a4df34e8, 'postovne', NULL),
(0x4a20e7e1d6791044d75026acc3db7325dd76fe14, 'postovnezd', NULL),
(0x92734e61a73cdd9b39bdbaeffd4852eea821b08a, 'postovnezdarna', NULL),
(0x84980c1d0df4941f5e3a798c9d7c309256087896, 'postovnezdarma', NULL),
(0x6de02d566a5d1bc81de8ccffa33bd4745878d1a8, 'postovnezdarma.cz', NULL),
(0x86496404489a85912e2c8548c6d1066ba02845e7, 'cat.nl.eu.criteo.com', NULL),
(0x759730a97e4373f3a0ee12805db065e3a4a649a5, 'google', NULL),
(0x26acb6ee97aa119c045a415f89a1dd42537de4af, '2.mirnews24.com', NULL),
(0x732d18e71a6837417bb852aed581cf2f89d58dbe, 'forum', NULL),
(0x6c567a4f6771fdb8ca15cfaff0ee020a5ff6676b, 'forum24', NULL),
(0x7f4b57a2887dae50bdc2eaffe642aeac1aa7d854, 'download3k.com', NULL),
(0xa2a55e68a147ddb026454c38213bc01a3979f52c, 'downloads', NULL),
(0x446dd777c1c9accc7ba4ca2929e60315f6bf0973, 'downloads.sk', NULL),
(0xf8c84a668c5990f50aee7604b745f8e6dc0db00b, 'downloads.zoznam.sk', NULL),
(0x7dd30f0a95d522bfc058be4e75847f8b6df9f76b, 'mod', NULL),
(0x02cac011a3afca6727414a4636746f1c335aea0d, 'mobi', NULL),
(0xeb144b6bcd02424efd5facb7a65ede65231b83ae, 'mobiledi', NULL),
(0xba4b645fb1407ad41c3366733295405d49fd461b, 'mobiledit', NULL),
(0x6b330ac4547bf62e6105d08352f82090c4b1233e, 'mobiledit.c', NULL),
(0x3ee57b4507506d647a8856c04265400b9415720f, 'mobiledit.com', NULL),
(0xb09d773d451f4f62dab964beaadd7286dae05c72, 'secure.shareit.com', NULL),
(0x088f403a4ba2b3fc9b6a40627433652553b0356c, 'amateri.cz', 16),
(0x81448fe273247b533b9f018e96c158cab7901247, 'select', NULL),
(0x22b20a306d2e726aa9752c154bd69decb2ee27ec, 'andypola.cz', 11),
(0xf198a659087e5a340890da1c5de122543ab5c95b, 'comodo.com', NULL),
(0x8a421c3892893ccb77eb2405b06147fac44cb824, 'gitlab.qarea.org', NULL),
(0xef70a17048f2838b101cc05b4cc6aacd3e7c4242, 'como', NULL),
(0x26d7623c22fe4a7e6054e217e93671e10f45619b, 'codeproject.com', NULL),
(0xa17c606646cdb9d37c9b733dda39a33096eff096, 'downloads.activitymon.com', NULL),
(0x81792866ef999f9038b2d28cebc2478fc459e1d7, 'support.google.com', NULL),
(0xc3437dbc7c1255d3a21d444d86ebf2e9234c22bd, 'https', NULL),
(0x2736fab291f04e69b62d490c3c09361f5b82461a, 'login', NULL),
(0x54f8df6e136036d272ff4a0a5cdab7a707e494e6, 'coi', NULL),
(0x4ab48e23171689a03899166adc89cfe2d6ab823c, 'coi.cz', NULL),
(0x1965100561417a31af846662858c39fe53039b49, 'hansryska.cz', NULL),
(0x47fe0a5ee8d75893f73b65c2f57318f0cadded15, 'strakaastraka.cz', NULL),
(0x1a2955b9f19042490c489acced2cab2370cfc9fc, 'iwwasap.cz', NULL),
(0x6d66acf33d494e53b06314b76be2a6d125cc5ab0, 'mys', NULL),
(0x1190244f89f5d3823f0042c1e6647c2ad2f60a25, 'mysqltutorial.org', NULL),
(0x8b08693e6295edb0937c918462942c3a511f980d, 'modernilekar.cz', NULL),
(0x95cb0bfd2977c761298d9624e4b4d4c72a39974a, 'y', NULL),
(0xac54f47aeda52ba7d22f2dc7a032f999319ef638, 'thesilaneguardlb.com', NULL),
(0x9e7847fd3d1053beceae4a3cbad022a9eb0eed53, 'cz.thesilaneguardlb.com', NULL),
(0x363eb224f6ff8d3c5163a8805222acbf939a65b3, 'su', NULL),
(0x8451ba8a14d79753d34cb33b51ba46b4b025eb81, 'super', NULL),
(0xa81e77ac71ebff98d36ebd597fefc019fbb26b36, 'super.cz', 7),
(0x80ed4a435d2b5e4fea6d915cf6124af7ffc2d3cf, 'tvnoviny.sk', 3),
(0xaff024fe4ab0fece4091de044c58c9ae4233383a, 'w', NULL),
(0xc50267b906a652f2142cfab006e215c9f6fdc8a0, 'www', NULL),
(0x34c6fceca75e456f25e7e99531e2425c6c1de443, 'dev', NULL),
(0xc4f708458e47bce9031657d2e044286b97b1e865, 'dev.act', NULL),
(0x42500a717a6b49a86ec74f7c6546252eb11c6855, 'dev.activity', NULL),
(0xae98a118e11dc944fb21203977a9875c05f37449, 'dev.activitymon', NULL),
(0xe3d8ed21011784522cec38c59bd87411895b42ea, 'jizdnirady.cz', NULL),
(0xfcca13f8478fdd29cca7903c375eac6732c3a9cd, 'amsbus.cz', NULL),
(0x1d3289eca229b22bd7001f1858cc4225718f8520, 'wwwa', NULL),
(0x4d4bc6ae54782c56b59e67a019939f9f08502a89, 'phpmyadmin.rsvihalek.savana-hosting.cz', NULL),
(0x060885aad935a54bea4978a67f0edac8aaa47a12, 'edesex.com', NULL),
(0x7d0b8f38c0cc9c606eeb8271e9c09227dcdde18c, 'your-lifeandsex.com', NULL),
(0xc0d7713bd3eadb832a8ae3dd4518e99c9a9f9800, 'equabanking.cz', 17),
(0x3c9093e2b52013b9aa772532add32de22a5f618d, 'fio.cz', 12),
(0xfed652cd39a18a3891ba1ab97f0afb8c0a3fac96, 'mzsql', NULL),
(0x6b0d31c0d563223024da45691584643ac78c96e8, 'm', NULL),
(0x4b79cea82e6ae26d968bedf70d29c3a23a246f05, 'ipi', NULL),
(0xfeeb9d2b4edd52a3e3c7b2253fd621a329649de0, 'ipicture', NULL),
(0x9cb9e6e863b395c0bff9b0be8e3617d1a62fa44c, 'filecluster.com', NULL),
(0xd0d83858ad31f1828892c7b902593b7c18a3a8a3, 'filr', NULL),
(0xb150347c72d0abe232e8adba6aa0d78055971fd2, 'filetime', NULL),
(0xfa319406b69d6f75ffb172a7d61f1d1ab4b9dd6d, 'comparefiletime', NULL),
(0xf794b0e7b321edcf1e030f69deeb1b3c1d3c39fd, 'systemtimetofiletime', NULL),
(0x4eaddd83a3221965b4df86b6e5c69adaa66882cd, 'pri', NULL),
(0xdf39b4caf493869772ff3a0f95cca6a9ae7934dc, 'printf', NULL),
(0x83b7ebf4237c11d88b90aca19fb44f46e6891df4, 'coledatetime', NULL),
(0xa8608c6415b2cc5eb92a9c6131ae2441ba2bea0f, 'amateurwifefuck.com', NULL),
(0x54fd1711209fb1c0781092374132c66e79e2241b, 'g', NULL),
(0xb695a5e942d27b0ac8e4170eb26d8106f1d9633c, 'getpro', NULL),
(0xdae7c313750ac36a91556943806ac5c8c3150b83, 'getprocess', NULL),
(0x311c05359b79c88873862be1905fc88be4d70730, 'getprocesssessio', NULL),
(0xb889130a756fa912a3dc31283bddf7b32814fad9, 'getprocesssessionid', NULL),
(0xef6dc4f731af25483550c79b07dca5cfad352f94, 'msdn.microsoft.com', NULL),
(0x8ec7ac9688f035e7c5bd601d6125a3994ef82cbf, 'win10pcap.org', NULL),
(0x3a562693b0b11bd8ddc1dd06a67578f284deac3e, 'windw', NULL),
(0x320ad267d8d969f285eda5c184f5455bd29c8c95, 'window', NULL),
(0x24dfcb9f209d32252af20b92ec6de3f68459a33b, 'brianbondy.com', NULL),
(0xc3010080d6e08df0c84c57f8ac1dbbb2ba6eba12, 'windo', NULL),
(0xab378b80a8a4aafabac7db7ae169f25796e65994, 'windows', NULL),
(0xdfe6a9c7c1a5867f3084ec73a219da75643eef5a, 'icloud.com', NULL),
(0x11300e824c4d0ada7670f7ab2a35a5d304255a44, 'invi', NULL),
(0xd554d69f55b9dcfb44daa2f525fd55af64537d18, 'invia', NULL),
(0xeb5c12657ceb4d1d8b051fb5d1faf3381ea7dc0a, 'fpdf.org', NULL),
(0x29deadf2a8260f0c1bd9469784f3cb1fc1c01af4, 'lsag', NULL),
(0x6341cdde4c49929c0e16886efee37d901ba9d439, 'lsaget', NULL),
(0x82a443c46227f84e53561f2dba40954c0b1004eb, 'lsagetlogon', NULL),
(0xc0f42400a53a4a82bc9d46ac59159cb3ce9cab28, 'lsagetlogo', NULL),
(0xe05deb92b2707de68c12c301a229dfc026b4a323, 'lsages', NULL),
(0x1073d61a1933077940523d11e845bafe90223a4e, 'lsage', NULL),
(0x1bf5ed095f52d52ea0f9077794d169588fefe7ed, 'lsagets', NULL),
(0xe89227d1eddc78a312d0340f11de97cf9998aa75, 'lsagetsess', NULL),
(0x96264b9e797a404911b638c1ac3f40ca64d7865d, 'lsagetses', NULL),
(0xaa33e71ed7cddcc84fa9063c44620f961e61d499, 'lsa', NULL),
(0x0983734a711c0db3d32f6264c8d817d676cc56e2, 'lsagetlo', NULL),
(0x02fc9c52fc72bbff8355d7310f50ce225133da9b, 'acti', NULL),
(0xa42fc3f1ed4a6033cdcd569dbfc124deae039d3c, 'activitymon.cz', 31),
(0xb233aae18ebbfef7cef239192a0d5680e7b2e598, 'wtsquerysessioninformationw', NULL),
(0x993449cb0b67f0022d44c645e83943b0dbf01eb5, 'txxx.com', NULL),
(0x215a956168f77421253e947c2436371d56aa7ea1, 'fa', NULL),
(0x138c4434ce6b0de777e96966217455e122753986, 'zou', NULL),
(0xc41975d1dae1cc69b16ad8892b8c77164e84ca39, 'yo', NULL),
(0xd7e222c8d7ba68d8030080bd470ae2b2f2cbc06d, 'youtube.com', NULL),
(0x5f6093185359fd124f2c4eefcf085822ea0b510c, 'ib.airbank.cz', 17),
(0xde740f90f540b99783f0d940f7130377691f119a, 'apple.com', NULL),
(0xd0be2dc421be4fcd0172e5afceea3970e2f3d940, 'apple', NULL),
(0xb0afeb998c8dfee694f7805f82dbc8d52ff4547b, 'm4v', NULL),
(0xc85910227d718afd0e53d2ee43761eb273da729a, 'filmora.wondershare.com', NULL),
(0x9a76a857ad399b492ba01879d0fa2d717e4430b2, 'ho', NULL),
(0xa80b27bfc1a56ff28e7333e081a246409b4fca14, 'drfone.wondershare.com', NULL),
(0xbdace8ea0fdf180932ac090e63afa99f650400ca, 'onedrive.live.com', NULL),
(0x42a0d3068dfe7945d084813fd66eb69745020815, 'im', NULL),
(0x031cb09da6d251a8cf798fec87281a9a9cbfe43d, 'imovie', NULL),
(0x8e36c27137aeb0b4d1d97d056c6bd21e397ec06b, '3dsecure.gpwebpay.com', NULL),
(0x6b1e571ad409097544986f9969d02d06608b2017, 'mpi.gpwebpay.com', NULL),
(0x3201a23ff9691f1f02c264d6df177143cc7e5dc6, 'cap.attempts.securecode.com', NULL),
(0x5369cc859bee1182eba5fb56ffaf79bb2c159887, 'realcity.cz', NULL),
(0x30c9cda01997871eeb9f1269dafb38f6a3a3c325, 'rr3.fandom.com', NULL),
(0x39c57240520a2a6ed38c401d83b4046c4ded5c93, 'answers.ea.com', NULL),
(0xd389a14670fa81c6ebc362f646c5e1e84c5a4e02, 'androidforums.com', NULL),
(0xd9e5c62742748c6d455d056b14f71262cc5c6cc4, 'cnb', NULL),
(0xb9c814f586447d1242c73e26514d0489abbfe0de, 'cnb.cz', NULL),
(0xd3f74ce43a0935266cf9f729e9bf0036a2169810, 'vac', NULL),
(0x97618139194e6b2f12ccc5b127a1d833b7e8f856, 'slovnik', NULL),
(0x55c681171c3274c49c8c48149dd44339d3028ec2, 'cha', NULL),
(0xcbdb0cc7f3f5b4be81a75fa7242590e3e9882e1e, 'charles', NULL),
(0xbe36d834ee22a6b38020dc3890930a0c8cd28755, 'adweek.com', NULL),
(0x006839d264a38b7f58e5c8130447528bf4b7aee1, 'samsung', NULL),
(0x5475d3c866b5cbe245e2ec649f165112ede2e0cf, 'forum.xda-developers.com', NULL),
(0x6ccc1963ecd3c01660211d2852a6ed27bb792530, 'bey', NULL),
(0x6d5cdc7713b997f5296502390b1304c9ad6fe9b8, 'beza', NULL),
(0x84a516841ba77a5b4648de2cd0dfcb30ea46dbb4, 'c', NULL),
(0x3cc1d5a427a45820b04fe30f78a972b784952460, 'settings', NULL),
(0x7a38d8cbd20d9932ba948efaa364bb62651d5ad4, 'v', NULL),
(0xfadd56ec452f32494dcac8d1adde33d451bf70c7, 'vo', NULL),
(0x9f3ae7303af2bc3a8adb73e3ad8a5b7616217e5b, 'svi', NULL),
(0xd14ff3ef36fde0977459a3a892eeaad9ff06ea3f, 'svihalek2', NULL),
(0xe2d897d2b0f5fe03629a4e00da5900219f32e49c, 'svihalek', NULL),
(0x589e942e00a7dd64a273deb5041c7ce469f2bad7, 'ct', NULL),
(0x86f7e437faa5a7fce15d1ddcb9eaeaea377667b8, 'a', NULL),
(0x233e8b1a2006b46649a087c951ade7c7c8ebb6b0, 'activ', NULL),
(0x2c43e294fe0fe52758ee6e20cedd08b0ec307779, 'activitymon', NULL),
(0xe04227249fdfdd11253d2eef9789589a54d09a93, 'nc', NULL),
(0x297a8e172ccbf92c5eeb1ef1ae4cd2f5a4592dc7, 'ncr', NULL),
(0x88890a57e332265bdda997e12c4bd7fb3cb9e3df, 'ncr.com', NULL),
(0x65a7da8f45e5a2f3931f4d650cb1ecb17b805231, 'ko', NULL),
(0x68133f4942c465281dbbd08dfcd3fa273a9eeeef, 'kon', NULL),
(0x4cf65c2765977901b23d38baecd478adde73d3ff, 'konta', NULL),
(0xa340333e48a86b31fc64da4d70b7135eedb8b3e9, 'kontak', NULL),
(0xc7f588235eb4d781000efad2e6ace6c60b7a63ef, 'kontakt', NULL),
(0x829d27d2690675bc68bd11bed37cdeffcc64fada, '0pdf', NULL),
(0x5a6d54953ed6d32003be4caa12c221c34741ba4d, '02.pdf', NULL),
(0xd6b21ce6421c29f0502a9e9b727d7b2877632001, '01.pdf', NULL),
(0x035bff5c3888d75ca9be52dd424ff57a4eb59622, 'airbank.cz', 12),
(0x7ee59d81cf39d25f6409c57d020626c1434bbddd, 'mojedatovaschranka.cz', 15),
(0xf80912b1603c93fba4cd3cf20dbc5792240394cb, 'moje0', NULL),
(0xc0193976b15ede95dbd6125b84e25b4865fe3991, 'mojeo2.cz', NULL),
(0x55092d83c0c0b113e671fc126a55ec78040f1ed4, 'moje.o2.cz', NULL),
(0x9292996f7f7fa3d9157d61a8f91b66402009a292, 'gate.gopay.cz', NULL),
(0x33e9505d12942e8259a3c96fb6f88ed325b95797, 'te', NULL),
(0xd6466e27a5ad2cb41d852c0c280aaafd3a06ba24, 'telev', NULL),
(0x058b1b11b2d930d3708feac39b2f823c20fcbaad, 'tvp.ceskatelevize.cz', NULL),
(0x526472e87484a6e5cbddc84f4c4c21c477919045, 'gmail.com', NULL),
(0xf342d062d58e16deea146a947a64832db88c3e6e, 'ned', NULL),
(0xf0ccafe657e0727800c9aeaae5093bac8b83a2e0, 'nedoro', NULL),
(0xc9eae2c2bfa0ef2d790ae4c15dc3896aca9e5636, 'rozhlas', NULL),
(0xc4d7a570a98f0666c94d967368287c021907cce5, 'rozhlaso', NULL),
(0xe60c5f115c3ba3d96c41295412784512c4f0d93e, 'rozhlas.cz', NULL),
(0x8381313e7b2818868c53b539a8e7c39417a303e7, 'skrtilek.cz', NULL),
(0x6f667b18ed336ba90f8873ee13b5533e98348333, 'binhong.wordpress.com', NULL),
(0x5f78f88afb22016275f8c4b1350c6e6c8e774256, 'odeslan?', NULL),
(0x27b9a4fb9c2ddc067dab2d687fc54a52ddd7b90a, '40c?tiny', NULL),
(0x2d14ab97cc3dc294c51c0d6814f4ea45f4b4e312, ';', NULL),
(0xe030de850325d30cee5d0fc91e1c6242c680b9f9, 'krasnejsiprsa.cz', NULL),
(0x8c3c21f41efe2d736096d7485d09125677ffa7da, 'ic', NULL),
(0xff58594ff80bdb3b712514846f85a18eb83f73c3, 'avast.com', 23),
(0xc0b137fe2d792459f26ff763cce44574a5b5ab03, 'welcome', NULL),
(0xf170b1bf39804f864862b232d55ff7ca4e38f400, 'accounts.google.com', NULL),
(0xa6b6ea31c49a8e944efe9ecbc072a26903a1461a, 'roma', NULL),
(0xa7207d810283316720d56ed0782a65f6ea6cd5a3, 'roman.s', NULL),
(0x0e765241a0835990a8f76c7c79f4934aaea8262e, 'gmsi', NULL),
(0xd41fc059154357d444178f7ac77df1f0ed6b9df7, 'gmai', NULL),
(0xa9f4ac60fe89fdd02172caa905ee7e8480fd54e9, 'gmail.co', NULL),
(0xb1fcd00894298cb4fcf3a18bde5a4c6fb903f620, '???', NULL),
(0xce590478542dc31ca46fdb03fd9d738312895654, '????????', NULL),
(0x815f39b864f97845039c1b93b951eb2d149167d4, '???????????', NULL),
(0xbc98c951ea25665ad1ef073def053abf77ef2488, '??????', NULL),
(0xf80dce0a1fc1d20cedc0b3e8658738d3234b8f9f, '?????????', NULL),
(0xd83afca58503372cfd3ee7e834951ea824ee9b58, '??????????', NULL),
(0x53a0acfad59379b3e050338bf9f23cfc172ee787, '_', NULL),
(0x5a0dc96971fd50c9a21bb63cdbe01ed7b91a5b24, 'mozilla.org', NULL),
(0x9feb8a8d922dd8462f4d39d9a85c6ae9d0ab5a67, 'mobil', NULL),
(0x27d5482eebd075de44389774fce28c69f45c8a75, 'h', NULL),
(0x80f6b1db5d2c25e15a77836728a708218a092cbc, 'ht', NULL),
(0x77b5f8e343a90f6f597751021fb8b7a08fe83083, 'http', NULL),
(0x5e942a2261672f81ad3519b878a9265eb44fdeba, 'acc', NULL),
(0x750e25058ed56191867cb989beb2530c92625bad, 'accoun', NULL),
(0xca20728d35f00c3a4c21b1fc8b0086b59f89df2d, 'account', NULL),
(0x1b6dab4518af9b2f0c58f09e19b0f2da79f78135, 'deactivitymon.com', NULL),
(0x292e58d313ac9474590eb00b90cc74ee4263b707, 'devactivitymon.com', NULL),
(0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40, 'restpaloucek.cz', NULL),
(0x50ff8d618689e132e35b05254a0a05177c2dc451, 'bitdefender.com', NULL),
(0x1989e3dba454827b9f1939a5a411cd65e240de27, 'obrat', NULL),
(0xdc63cc3474960576683ca95ffb148f19368f424e, 'chalupari-zahradkari.cz', NULL),
(0xbc65cc84eca78f31b502dc3e82b16ead3107aed7, '121297898_2743913152549921_3102290536682295946_n.png', NULL),
(0x6e675c102f9197f3428f8bc6907b641acc70e43a, '$winreagent', NULL),
(0x7a81af3e591ac713f81ea1efe93dcf36157d8376, 'o', NULL),
(0xdaca73fd8efefacf6c9e2a70fc77a055a5d1084c, 'obje', NULL),
(0xc6d2dea0b1cc83f45a971ca9fb578485f76c58a0, 'objevi', NULL),
(0x6837c6c2824bf8df56cd6c212597838c60a5b312, 'l.facebook.com', NULL),
(0xba3aed88e2e55db3d9daa30c0f975ece02915caf, 'botovo.cz', NULL),
(0x9da7f482c51d870378c4761406b009123ab577e8, '121268070_2743289912612245_5349516613626328598_o.jpg', NULL),
(0x5efb4ac2212f109ebc889dc2a735f791dfc4119a, 'na', NULL),
(0x0077e42d70d9b1e7c5acacb361a4f57943511dee, '121303555_2613908128922162_5969728867081102015_n.jpg', NULL),
(0x86c3ca8b140117de670af2511d2af8eed915b159, '121303133_3380965351950037_2977274318564554963_o.jpg', NULL),
(0x987b18732a9b59a9b1639b04b680983a081aae0b, '121524723_1864671513675418_4100271945137375907_n.jpg', NULL),
(0x516b9783fca517eecbd1d064da2d165310b19759, 'p', NULL),
(0x42ee94c176f83f52dac3232607f805855db2e28e, 'pratele', NULL),
(0xfef23ac0ffc59b2b2e43cb345848eec3cf0c90b8, 'pratele,', NULL),
(0xd205122590dddf9adca9a07accdfb87a1142ca2c, 'seznamzpravy.cz', NULL),
(0x844d4bc730dd848f678ec6376d890d5ca915b71b, 'innovastoma.cz', NULL),
(0x72ccf9723a0e199147589ad7a90e54f41ad1abfb, 'cooljobs.eu', NULL),
(0x2e4a3747418a6da627fb2222179aafaa34eb8cc6, 'zac', NULL),
(0xc0ea2c7e25b9117b9692a862308b7e9b341294e8, 'shemale.ac', NULL),
(0x01c0a9ad3daf840bdc9236c054208f1c2c98dca6, 'root.cz', NULL),
(0x240d4a02450f4a59822d6b6463e23f1df37aa4f0, 'netf', NULL),
(0x710fa1c5f7fb5454dea23e55e1a0b43908929400, 'netfli', NULL),
(0x0ca5178ae2a79fd2af8663fc0ed979455b1462f0, 'new-tab-page', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `SiteCategory`
--

CREATE TABLE `SiteCategory` (
  `Id` int(11) NOT NULL,
  `Name` varchar(20) CHARACTER SET ascii NOT NULL,
  `Label` varchar(50) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL,
  `ParentId` int(11) DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `SiteCategory`
--

INSERT INTO `SiteCategory` (`Id`, `Name`, `Label`, `ParentId`) VALUES
(1, 'download', 'Download Server', NULL),
(2, 'porno', 'Porno', NULL),
(3, 'news', 'News', NULL),
(4, 'travel', 'Travel', NULL),
(5, 'social', 'Social Media', NULL),
(6, 'eshop', 'E-shops', NULL),
(7, 'news-bulvar', 'Bulvar', 3),
(8, 'eshop-clothing', 'E-shop Clothing', 6);

-- --------------------------------------------------------

--
-- Table structure for table `TempApps`
--

CREATE TABLE `TempApps` (
  `SessionGuid` binary(16) NOT NULL,
  `ModuleId` int(11) NOT NULL DEFAULT 0,
  `Started` datetime NOT NULL,
  `Stopped` datetime NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8;

--
-- Dumping data for table `TempApps`
--

INSERT INTO `TempApps` (`SessionGuid`, `ModuleId`, `Started`, `Stopped`) VALUES
(0x00000000000000000000000000000000, 0, '2020-10-09 09:57:53', '2020-10-09 09:57:54');

-- --------------------------------------------------------

--
-- Table structure for table `Url`
--

CREATE TABLE `Url` (
  `Hash` binary(20) NOT NULL,
  `String` varchar(1024) CHARACTER SET utf8 NOT NULL,
  `SiteHash` binary(20) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Url`
--

INSERT INTO `Url` (`Hash`, `String`, `SiteHash`) VALUES
(0x16642458615502916cda26005dca208418a2e7d0, 'https://www.echo24.cz', 0x1699c7ad35d1f4e6291a4132382a96baec3cd01b),
(0xca38f69ff904faf80ba94cf5676e011a59b8d232, 'https://www.avast.com/cs-cz/index', 0xff58594ff80bdb3b712514846f85a18eb83f73c3),
(0x9cb9a2120f91dc8bb790b581ad04172075b98f73, 'https://www.avast.com/cs-cz/index#pc', 0xff58594ff80bdb3b712514846f85a18eb83f73c3),
(0x8090cbac4dae1e4d0ecfb8e4deaabb9ff13671ad, 'https://www.ncr.com', 0x88890a57e332265bdda997e12c4bd7fb3cb9e3df),
(0x182fc9451fb28bfa969a0d1d563b1b61a9ec98b2, 'https://www.bonprix.cz', 0xfec388f3cd1fa41f5a99e528dd6f81864d75c715),
(0x640190cc90ae52dab2c03c9e395ad05967de80ba, 'https://www.bonprix.cz/kategorie/zena/', 0xfec388f3cd1fa41f5a99e528dd6f81864d75c715),
(0xfb4c3c41093ae2f30cbfac1bc5f37afe79c58c7e, 'https://www.bonprix.cz/kategorie/zena-pradlo/', 0xfec388f3cd1fa41f5a99e528dd6f81864d75c715),
(0x3ee35a1840fef3935954536f257bb09ec4968061, 'https://www.bonprix.cz/produkt/hladka-podprsenka-rova-943009/', 0xfec388f3cd1fa41f5a99e528dd6f81864d75c715),
(0x5651291678fe7991927a7ab974bbd6c41db72950, 'https://www.bonprix.cz/kategorie/zena-pradlo-kalhotky/', 0xfec388f3cd1fa41f5a99e528dd6f81864d75c715),
(0x1a327c5e8073520c25f3b77d9f1ce4c444cecb18, 'https://www.bonprix.cz/produkt/kalhotky-string-beovo-modro-svtle-edy-melir-rova-938823/', 0xfec388f3cd1fa41f5a99e528dd6f81864d75c715),
(0x8d12b19af4f68e4e52f0bbb5b834c460709d7073, 'https://www.bonprix.cz/produkt/string-microtouch-4-ks-v-baleni-erna-922504/', 0xfec388f3cd1fa41f5a99e528dd6f81864d75c715),
(0x8bc9e0932a1eb341014d9720565abad1a39900c0, 'https://www.bing.com/search?q=google+chrome+download&cvid=773247acafdb45649c459cf015b95abe&FORM=ANNTA1&PC=U531', 0x2f5bf4c8e9ff1478738af00af07acf4ac79b1e25),
(0x60d38748b3b361f9343b04d399b3a03d4b94c423, 'https://www.google.com/chrome/', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x67d331b5fbd91d607e8c1a54ef18f33d731c67d7, 'https://www.google.com/chrome/thank-you.html?statcb=1&installdataindex=empty&defaultbrowser=0', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x00353c9e55a4553a98750295f125f7a7c27ffac2, 'chrome://welcome', 0xc0b137fe2d792459f26ff763cce44574a5b5ab03),
(0x3858e84ccaccab32c5aa0dc13539886084d03d8f, 'accounts.google.com/signin/chrome/sync?ssp=1&continue=https%3A%2F%2Fwww.google.com%2F', 0xf170b1bf39804f864862b232d55ff7ca4e38f400),
(0xba96f72e2f253e7f0b448588f26c89fc05794fa4, 'accounts.google.com/signin/chrome/sync/identifier?ssp=1&continue=https%3A%2F%2Fwww.google.com%2F&flowName=GlifDesktopChromeSync', 0xf170b1bf39804f864862b232d55ff7ca4e38f400),
(0xa6b6ea31c49a8e944efe9ecbc072a26903a1461a, 'roma', 0xa6b6ea31c49a8e944efe9ecbc072a26903a1461a),
(0xa7207d810283316720d56ed0782a65f6ea6cd5a3, 'roman.s', 0xa7207d810283316720d56ed0782a65f6ea6cd5a3),
(0xa8bbacb7a8f759d336305048946e3f3ab3dfeffe, 'roman.svihalek@', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(0x072b90e137d9168633b2e8d65ed4385bc9e45897, 'roman.svihalek@gmsi', 0x0e765241a0835990a8f76c7c79f4934aaea8262e),
(0xb8065fd5bc100c81f528adcdd55ab4c115ce39ff, 'roman.svihalek@gmai', 0xd41fc059154357d444178f7ac77df1f0ed6b9df7),
(0x36cb194ab8ae947799bb42e86c55e5fa1dc9cffe, 'roman.svihalek@gmail.co', 0xa9f4ac60fe89fdd02172caa905ee7e8480fd54e9),
(0x9bdb8fa1ab1ad8a8c9a36025fbc2412164af9623, 'roman.svihalek@gmail.com', 0x526472e87484a6e5cbddc84f4c4c21c477919045),
(0xb1fcd00894298cb4fcf3a18bde5a4c6fb903f620, '•••', 0xb1fcd00894298cb4fcf3a18bde5a4c6fb903f620),
(0xce590478542dc31ca46fdb03fd9d738312895654, '••••••••', 0xce590478542dc31ca46fdb03fd9d738312895654),
(0x815f39b864f97845039c1b93b951eb2d149167d4, '•••••••••••', 0x815f39b864f97845039c1b93b951eb2d149167d4),
(0xbc98c951ea25665ad1ef073def053abf77ef2488, '••••••', 0xbc98c951ea25665ad1ef073def053abf77ef2488),
(0xf80dce0a1fc1d20cedc0b3e8658738d3234b8f9f, '•••••••••', 0xf80dce0a1fc1d20cedc0b3e8658738d3234b8f9f),
(0xd83afca58503372cfd3ee7e834951ea824ee9b58, '••••••••••', 0xd83afca58503372cfd3ee7e834951ea824ee9b58),
(0x03e41dfd234a90d4109b3d6960794bb4f7fb5fe4, 'amateri.com/cs/', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 'amateri.com/cs/chat/232891/muzi-v-damskem#chat-entered', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x7c95da8de958794a170d9faf8db3734a1ccbebe3, 'ashemaletube.com', 0x7c95da8de958794a170d9faf8db3734a1ccbebe3),
(0xb24d0dc1ddf59b378f5ec4dfccfe8c717a9eae11, 'ashemaletube.com/videos/586816/dolce-trans-viene-sodomizzato-neroizzato-da-cazzone-ner/', 0x7c95da8de958794a170d9faf8db3734a1ccbebe3),
(0x1699c7ad35d1f4e6291a4132382a96baec3cd01b, 'echo24.cz', 0x1699c7ad35d1f4e6291a4132382a96baec3cd01b),
(0xb7c70898d90f5bb3a32353817e451b646b40299a, 'facebook.com', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, '\n', 0x53a0acfad59379b3e050338bf9f23cfc172ee787),
(0x8bfb58c3490bc766ec49e339ede759cca92a7153, 'amateri.com/cs/vzkazy/', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x81a7e72e81354044839479a56a26131ed3cb8a10, 'amateri.com/cs/lide/2252000/anal_lover_', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x2e80be1d2a4eba2df65ebdfa842dd35cd6b5a725, 'https://www.bing.com/search?q=firefox+download&qs=SS&pq=fire&sc=8-4&cvid=FA49A9AA4C6946E29D32889AFFDE4251&FORM=QBRE&sp=1', 0x2f5bf4c8e9ff1478738af00af07acf4ac79b1e25),
(0x172f02c6e18277237f16fc9c60152dd2b9752861, 'https://www.mozilla.org/en-US/firefox/new/', 0x5a0dc96971fd50c9a21bb63cdbe01ed7b91a5b24),
(0xcf243dded33df95ed154bd85d925dbee7db064dc, 'https://www.mozilla.org/en-US/firefox/download/thanks/', 0x5a0dc96971fd50c9a21bb63cdbe01ed7b91a5b24),
(0x7a3f3c66380fde73a139e1e429e483357d85fbf3, 'amateri.com/cs/chat/?msg=2', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x5c83974ab9e0d09f461609bdf31d75d00823e0b6, 'www.mozilla.org/', 0x5a0dc96971fd50c9a21bb63cdbe01ed7b91a5b24),
(0x6c7434866afa8929c7c9c5241e45c7c2431cf3ed, 'www.mobil', 0x9feb8a8d922dd8462f4d39d9a85c6ae9d0ab5a67),
(0x55196a4732229c913da2001b34c26359b46667e0, 'www.mobiledit.c', 0x84a516841ba77a5b4648de2cd0dfcb30ea46dbb4),
(0xd462124582a0b58ad5acc01ac4c62a9dcd7f03bc, 'www.mobiledit.com', 0x3ee57b4507506d647a8856c04265400b9415720f),
(0x24d4ec79b78fabda82a291643c56c92df7ca3d74, 'https://www.mobiledit.com', 0x3ee57b4507506d647a8856c04265400b9415720f),
(0x2cc63bd4bde64f6d77f28ed017bd9e3c3f2bfa8e, 'https://www.mobiledit.com/downloads', 0x3ee57b4507506d647a8856c04265400b9415720f),
(0x138eb583ebfb443985c0866725b58f8dbfb607d6, 'https://www.mobiledit.com/newsletter', 0x3ee57b4507506d647a8856c04265400b9415720f),
(0xf91681f5fe5fea57d49dea2050fad46cff3cc65e, 'https://www.mozilla.org/en-US/privacy/firefox/', 0x5a0dc96971fd50c9a21bb63cdbe01ed7b91a5b24),
(0x27d5482eebd075de44389774fce28c69f45c8a75, 'h', 0x27d5482eebd075de44389774fce28c69f45c8a75),
(0x80f6b1db5d2c25e15a77836728a708218a092cbc, 'ht', 0x80f6b1db5d2c25e15a77836728a708218a092cbc),
(0x77b5f8e343a90f6f597751021fb8b7a08fe83083, 'http', 0x77b5f8e343a90f6f597751021fb8b7a08fe83083),
(0xf939f03112fe1e980f484e1313a516e9b653f137, 'https:', 0xc3437dbc7c1255d3a21d444d86ebf2e9234c22bd),
(0xa9a13761cc52db0d4b141d7eb3a53ce6feaa4927, 'https://', 0xc3437dbc7c1255d3a21d444d86ebf2e9234c22bd),
(0x467e8a264a42b7cc416d9fc596f93cf09ff6b9ce, 'https://acc', 0x5e942a2261672f81ad3519b878a9265eb44fdeba),
(0xad769eb0a53c8f9a853622a930d93d4e54f73d98, 'https://accoun', 0x750e25058ed56191867cb989beb2530c92625bad),
(0xd72f4f567473390f535a9dc232ebac02e931313e, 'https://account.', 0xca20728d35f00c3a4c21b1fc8b0086b59f89df2d),
(0x215bbd7b92e9cdd113e476f43ad8cbf3f08b266f, 'https://account.activ', 0x233e8b1a2006b46649a087c951ade7c7c8ebb6b0),
(0xd8ea11a5495373013a18729ccb56d7ba0746e131, 'https://account.activitymon', 0x2c43e294fe0fe52758ee6e20cedd08b0ec307779),
(0x28a7c42d0bd51287a42874366b3aa471d2e4dd74, 'https://account.activitymon.com', 0xab64f1e6e57fa1c39db22503d35e0024fab34aaf),
(0x8251318f3c040d6c2a20a9e12c1eef0e3ffaf821, 'https://account.activitymon.com/cs/ucet', 0xab64f1e6e57fa1c39db22503d35e0024fab34aaf),
(0xf8dc2a45bb504af994c68e9c2ec41dd93d4ebb29, 'https://account.activitymon.com/cs/uvod', 0xab64f1e6e57fa1c39db22503d35e0024fab34aaf),
(0x7504d5a63b1b48100492aa8e16b592f169839236, 'https://account.activitymon.com/cs/administrace', 0xab64f1e6e57fa1c39db22503d35e0024fab34aaf),
(0x41263d332d3f938fb8bc0379000f9cb56794c393, 'https://account.activitymon.com/cs/aktivity', 0xab64f1e6e57fa1c39db22503d35e0024fab34aaf),
(0x3765e90c8db2513de7f679ac3ec6ade608fa058d, 'https://account.activitymon.com/page.php?path=aktivity/aplikace', 0xab64f1e6e57fa1c39db22503d35e0024fab34aaf),
(0x7e781440b798aec61fadf26f5bed9f5a356fe2e1, 'https://account.activitymon.com/cs/ucet/odhlasit', 0xab64f1e6e57fa1c39db22503d35e0024fab34aaf),
(0xfb18ec15b20c8d6cc421f544fff919eecaad342e, 'https://deactivitymon.com/cs/ucet/odhlasit', 0x1b6dab4518af9b2f0c58f09e19b0f2da79f78135),
(0x27a6bf12a69ee9307536d32b6912369fc88e1b92, 'https://devactivitymon.com/cs/ucet/odhlasit', 0x292e58d313ac9474590eb00b90cc74ee4263b707),
(0x97de1ef9a036b648a92107584082cd88869e518c, 'https://dev.activitymon.com/cs/ucet/odhlasi', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0x09dfcf8f68fd6480491aeb7880912a115ef83f9e, 'https://dev.activitymon.com/cs/uce', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0xfeaa8f1fb0f38e7eb5936c5a92d7fed38f9bdfd5, 'https://dev.activitymon.com/', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0xf6807db26338045e9c5846e382e7bce7c7ceecc4, 'https://dev.activitymon.com', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0x7c1a51deb0c178653d73ec19d2fc2f4b37454154, 'https://dev.activitymon.com/cs/ucet', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0x15dc90198e7f29b34fc270f0a7df71ad8cf31425, 'https://dev.activitymon.com/cs/uvod', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0xe11f126d82c5c5360898b57ecf2d07efbd47742a, 'https://dev.activitymon.com/cs/aktivity', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0x4d394d21df06f0cb9ede40c1d8c3ba1df992a594, 'https://dev.activitymon.com/cs/aktivity/aplikace', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0xc424feb4bb6cf0f398ac1430e2420f825417ec06, 'https://dev.activitymon.com/cs/aktivity/webove-stranky', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0x01fc8edc3425b35594d013cdb14b8502c4c297c2, 'https://dev.activitymon.com/cs/aktivity/nastaveni', 0xbe058d58089e0529acae1549f12a48343aaea971),
(0x41abb9436358efd99045d6c154763fc3f5f4166f, 'ashemaletube.com/videos/586737/daddy-and-his-tranny-teen/', 0x7c95da8de958794a170d9faf8db3734a1ccbebe3),
(0xc49cb75a0af2b654da9b8a7fcb7f572b8156e040, 'sreality.cz', 0xc49cb75a0af2b654da9b8a7fcb7f572b8156e040),
(0xebfd184df14e01e4fe8d5e5c24fe1fdcc911034b, 'sreality.cz/hledani/byty', 0xc49cb75a0af2b654da9b8a7fcb7f572b8156e040),
(0x23f1fe1a871fe6fce8c8ee48c571a361a353368f, 'sreality.cz/hledani/prodej/byty/trebic', 0xc49cb75a0af2b654da9b8a7fcb7f572b8156e040),
(0x594f00d85ad4e3c082483a67f59d17c2e874363d, 'google.com/search?q=restaurace+na+paloucku&oq=restaurace+na+paloucku&aqs=chrome..69i57j0l4j0i22i30l3.5039j0j7&sourceid=chrome&ie=UTF-8', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40, 'restpaloucek.cz', 0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40),
(0x234a9b311195916ce2aec17c956bbc9fbc54bd89, 'restpaloucek.cz/fotogalerie-2/', 0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40),
(0x071926ee02cdbc40017e0aef105cfd9ed441e145, 'facebook.com/CT24.cz/photos/a.417745659008/10159247533879009/?type=3&comment_id=10159247549054009&notif_id=1602246498506516&notif_t=feedback_reaction_generic&ref=notif', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x42ea9a5df705d7a56e282184ae8a2db7c5268850, 'ashemaletube.com/videos/586510/blonde-ts-girl-ride-cock/', 0x7c95da8de958794a170d9faf8db3734a1ccbebe3),
(0x282750109dcd4efc506d593a39aab8be795b0d78, 'https://www.facebook.com/login/native_sso?app_id=1931350367173590&token=Abiljy7GOajWw45zsNP-jZrbaUUJzu5vIS1sbi48Qp1Kj3FMigIaeXQlxP2MnZMMFoAC13513o-azQ', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xd164d17979e3001e5f4d44a81cbbff740b91321b, 'https://www.facebook.com/login.php?next=https%3A%2F%2Fwww.facebook.com%2Flogin%2Fnative_sso%3Fapp_id%3D1931350367173590%26token%3DAbiljy7GOajWw45zsNP-jZrbaUUJzu5vIS1sbi48Qp1Kj3FMigIaeXQlxP2MnZMMFoAC13513o-azQ', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x7798c965b81b5ec22b4f2a7d1da068f8ed71e722, 'https://www.facebook.com/login/native_sso?app_id=1931350367173590&token=AbjifhW1zRixH3Nd9OhjulTUni9sz289rBOp9NhPw0vk4CnM7vh2UIaf9WDseo0opQrv3mroyqPutA', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x2d08a06a1301d87b2aa2f2c185a6774d46fa376b, 'https://www.facebook.com/login.php?next=https%3A%2F%2Fwww.facebook.com%2Flogin%2Fnative_sso%3Fapp_id%3D1931350367173590%26token%3DAbjifhW1zRixH3Nd9OhjulTUni9sz289rBOp9NhPw0vk4CnM7vh2UIaf9WDseo0opQrv3mroyqPutA', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x08a7379dd5aab2abe758a08c2e3cace47fb2d125, 'amateri.com/cs/lide/2264920/IvankaB', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0xde1aa439e757c55e63e063f3e4c408811120eafb, 'facebook.com/search/top/?q=jiri%20ovcacek', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x8f1831e6d4ff6183bd3365aec4a88924c7ae6626, 'facebook.com/jiri.ovcacek.96', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x416c44a464ab9ee694f9362ddd336a304f42aa9e, 'facebook.com/photo?fbid=3413265065392433&set=a.122890421096597', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x10c8f782bf75470cd4ba0d22d3811e29c1bb4bbd, 'facebook.com/jiri.ovcacek.568', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x8ee1f86e3a97f62036b4d860849ff1f30bc662f1, 'facebook.com/search/top?q=jiri%20ovcacek', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xf779ed6b28cd4a2e5f2875b8df190696cbf31ef0, 'facebook.com/jiri.ovcacek1979', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xbef98909510f401cc30b550a790b2fc4b5c6e351, 'https://www.mobiledit.com/products', 0x3ee57b4507506d647a8856c04265400b9415720f),
(0x6ee75bcca56af96f316746dfc6c7f73b40ca3c1b, 'www.ashemaletube.com', 0x7c95da8de958794a170d9faf8db3734a1ccbebe3),
(0x50ff8d618689e132e35b05254a0a05177c2dc451, 'bitdefender.com', 0x50ff8d618689e132e35b05254a0a05177c2dc451),
(0x1989e3dba454827b9f1939a5a411cd65e240de27, 'obrat', 0x1989e3dba454827b9f1939a5a411cd65e240de27),
(0x104dea5fd32786d8fe97c2db41d9e1ee8adb33a3, 'facebook.com/search/top/?q=jana%20spatova', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xc3fcb411004cfe2b4b2ace7d421d03bc52ba0cfe, 'facebook.com/jana.spatova.3', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x6f75e93fb5c4eaa96b70aff6fb07520dd460a4d4, 'facebook.com/jana.spatova.3/friends', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x74e85709b78f413c2a0ea7a12fe843dbf4c51b59, 'l.facebook.com/l.php?u=https%3A%2F%2Fwww.respekt.cz%2Fkomentare%2Fmilos-zeman-je-cynik%3Ffbclid%3DIwAR04I8Xd-w6b9TV1-2DlQk89hRUkgNGrhKU3bxOUwtXu7vj0JcgI2zcMxGc&h=AT1_i5ZPLCLwIj_2MIBFIzFe34czzJB4siwcOrHqlMTbGwONWPQWGJ7Udkqbcn9aBnPCSlpRVwH5tz8cjxULhzkkm4qvJqT-HGTYL3J9RoQU4qZhjaVZaTo2ZEf-whXiDg&__tn__=H-R&c[0]=AT019s5YN8w1XVmZzoQdM-30AcbuM6vjp-bIJovPX-7jUgC7BsFppI4gkky7ByrPI__YfmzkPEl-orWBaJCdJ1jo4hipogC5LB_f_n_1X6ftJgG3UVQukeoJP6vtwdveJ0PGnXvoiYSyuVTe1AKNqn8KJJQhk_fPULbvWr4B3CvD_HfwQ-QusIGk2dz0WN-6wlg89lk3y5XbTyZozBFxLAA', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xb48215b0f71090c0ffecde4d6242b90f636b2be1, 'respekt.cz/komentare/milos-zeman-je-cynik?fbclid=IwAR04I8Xd-w6b9TV1-2DlQk89hRUkgNGrhKU3bxOUwtXu7vj0JcgI2zcMxGc', 0xa31a4424ec1a4c4e803f6b4d7aba1e20a70f3502),
(0x8d816e6173325b0048617024b12dfcd725d8ba68, 'facebook.com/watch?v=320045392432890', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x45fec29e2eac112b0af5a66b411c8f9219640e97, 'facebook.com/DVTV.cz/videos/1133583463683903', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xb12f28465a8c097d6a6a1bfa36c10f3543106b02, 'facebook.com/watch/search/?q=roman%20švihálek', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xee102f90ef2dacae66b09105b691ee02f1683fc7, 'https://chalupari-zahradkari.cz/zajimavosti/par-koupi-opustenou-vez-a-premeni-ji-na-specialni-prazdninovy-dum/?utm_source=www.seznam.cz&utm_medium=sekce-z-internetu#dop_ab_variant=0&dop_req_id=Zy2NOzzQSGq-202010101521&dop_source_zone_name=hpfeed.sznhp.box', 0xdc63cc3474960576683ca95ffb148f19368f424e),
(0x764bf1528b0b12bfe07ef8331c37a6261f6829ab, 'facebook.com/paralelnilisty/photos/a.1924027894538455/2743913149216588/', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xbc65cc84eca78f31b502dc3e82b16ead3107aed7, '121297898_2743913152549921_3102290536682295946_n.png', 0xbc65cc84eca78f31b502dc3e82b16ead3107aed7),
(0x576996c0524aeee3d5d15850561d1f3308a65488, '$WinREAgent', 0x6e675c102f9197f3428f8bc6907b641acc70e43a),
(0x08a914cde05039694ef0194d9ee79ff9a79dde33, 'O', 0x7a81af3e591ac713f81ea1efe93dcf36157d8376),
(0x468af5d11984bcf361c0047696b35ed0f0d2cd3e, 'Obje', 0xdaca73fd8efefacf6c9e2a70fc77a055a5d1084c),
(0xf88ae1f31455f02e867f9efcfa730d7b1856b197, 'Objevi', 0xc6d2dea0b1cc83f45a971ca9fb578485f76c58a0),
(0x22b20a306d2e726aa9752c154bd69decb2ee27ec, 'andypola.cz', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x044747b524abb3b35de71bb14b259805ce061316, 'andypola.cz/Kožené-lodičky%2C-otevřená-špička-a-pata.-Krémové.-aGABRIELAALMENDRA.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x013a27cce3a4d382cc92b3beb825824442c1667c, 'https://www.andypola.cz/Ko%C5%BEen%C3%A9-vysok%C3%A9-lemovan%C3%A9-lodi%C4%8Dky.-Modr%C3%A9-marine.-aAFRICAMARINO.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x21e72c0b7d2c5baad0c22b897e94b15236393e35, 'andypola.cz/nadmerna_obuv.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x53edff428ffefe429722e3bcb9cfa464c29fd232, 'andypola.cz/trasované-páskové-sandály%2C-podpatek.-Béové.-aAM5483SOFTBEIGE.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x9f409354152cad7b5a4f799fe4714eb15ab8b0dd, 'andypola.cz/Kožené-elegantní-lodičky-černé.-aAURORANEGRO.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x905bd96c82d1ab8cc75bf6e37b80d95d894733b9, 'andypola.cz/Kožené-elegantní-lodičky-červené.-aAURORAROJO.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x249ad6913e5a863da217e37ae332117037aaf69c, 'andypola.cz/Vysoké-kozačky-mušketýrky.-Šedý-semiš.-aAM4142ANTEGRIS.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0xdcaa00eb10cdadaee1edc0c1e23510576cfa7c49, 'andypola.cz/Vysoké-lodičky.-Vzorek-hadí-kůže.-Černé.-aAM5472SNAKENEGRO.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0xab94191f0b5dbcd77397abe970b66c7eb9d430fc, 'facebook.com/photo/?fbid=10207982428436383&set=a.1420621733389&notif_id=1602442908330838&notif_t=feedback_reaction_generic&ref=notif', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xc6b9e7fedee5eecb0dfd428680fc073cfcd7290d, 'andypola.cz/Lodičky-T-bar-s-ozdobou-na-špičce.-Stříbrné.-aAM5313SOFTPLATA.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x14312524623b62126f74d9af80dfcfa3e15cc231, 'andypola.cz/Semišové-pantofle-mules.-Černá.-aAM5443ANTENEGRO.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0xd9bba836440b69b4fec6ac77c532270c28604c38, 'andypola.cz/Semišové-vysoké-lodičky%2C-černá-špička.-Červené.-aAM5390ANTEROJO.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x18b8405e9eba7c3d3e0268c2ea093990f37a361f, 'andypola.cz/Vysoké-semišové-kozačky-na-podpatku.-Tmavě-béžové%2C-popelavé.-aAM4118ANTETIERRA.html', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x8a54f8fc23b9109e47cd9e2e1d4647f5b6edad09, 'andypola.cz/nadmerna_obuv.html&numart=15&orden=falta_des&offset=54', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x496337d6a0cd667078633e1a000ab2d53f60aab7, 'andypola.cz/nadmerna_obuv.html&numart=15&orden=falta_des&offset=58', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0x5f30d6fc00979ada03558709eedb53a56866a60a, 'facebook.com/groups/1197610853621973/?notif_id=1602448462868077&notif_t=group_r2j_approved&ref=notif', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x15a9234a7e832165a4484ff51a9b13da5001799e, 'facebook.com/groups/1197610853621973/user/100002158183794/', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xb6c50d1714dc9f8a59df48da37699b3ba2087048, 'amateri.com/cs/lide/1898827/MatureCD', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x0ea21a25fc90b390de4928e918604fc847ccc4d2, 'amateri.com/cs/lide/2144463/ilovechick', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x904fee03fb50aa099e66ab2577c82e6ef76e4f5d, 'l.facebook.com/l.php?u=https%3A%2F%2Fwww.botovo.cz%2Fpancuchy-enrika-100den.html%3Futm_source%3Dfacebook.com%26utm_medium%3Dcpc%26utm_campaign%3Ddpa%2520-%25202%2520fotky%2520-%2520oktober%25202020%26utm_content%3Dcarousel%2520-%2520vas%2520satnik%2520sa%2520nevie%2520dockat%26utm_term%3Dr%2520-%2520vc%2520atc%252010%2520day%2520exl%2520purchase%2520-%2520opt%2520pur%2520-%2520roas%26fbclid%3DIwAR1fdL9GlRGLKi-iDkLo29u9slV0W9OHxEhNAV_szAmcpYRDFeoErYLXYKs&h=AT0D23pSUVjSTCTekptrnpATRa6riV3vaw62nx2-kN_C9Zi2goOTNWPI7N0PBFLfU2tJeRVjXd9_-nBSGDoFU7NQOXBdLW6xFEf16-aVrZVSUPWff46pWeuh4hHEqch6lUk&__tn__=H%2CW1H-R&c[0]=AT3-rh7LchJ6V9oIKCdD_zBhWmQaJH6STub2XVo-FOB7Fd0BnuUkjqHehowEoCo-Aa_O0QSzUqsNB2aDefaE-o7lcXBOZFwUb3NRgTtpdqn-XPVucw8-2FUNDVTJ6a3S9y0hfnYsgqYUjlIMIn_HOLXwvBFWsET23tn9fd0COW68qpkI4MKfp8c_wU2WI_EKCUE7ig_1TB09tQWtLLUC8UgF8hyaRcJ8mrtMdwcLwNMJWY9PSmbLsl1xKC_hBat33G808RcKo1SP6tLGxnh1t2IP6ZQOcBgPKLv3', 0x6837c6c2824bf8df56cd6c212597838c60a5b312),
(0xac843e4443f9a0aeba173a85e83b1b1e6efcdc17, 'botovo.cz/pancuchy-enrika-100den.html?utm_source=facebook.com&utm_medium=cpc&utm_campaign=dpa%20-%202%20fotky%20-%20oktober%202020&utm_content=carousel%20-%20vas%20satnik%20sa%20nevie%20dockat&utm_term=r%20-%20vc%20atc%2010%20day%20exl%20purchase%20-%20opt%20pur%20-%20roas&fbclid=IwAR1fdL9GlRGLKi-iDkLo29u9slV0W9OHxEhNAV_szAmcpYRDFeoErYLXYKs', 0xba3aed88e2e55db3d9daa30c0f975ece02915caf),
(0x5edc4c41a5bf348806bbf840163f2836674326f2, 'facebook.com/photo?fbid=174460927609651&set=gm.3235895899793448', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x9da7f482c51d870378c4761406b009123ab577e8, '121268070_2743289912612245_5349516613626328598_o.jpg', 0x9da7f482c51d870378c4761406b009123ab577e8),
(0x8429026b799cc9ccabc9b945213231aa1daed5e5, 'restpaloucek.cz/jidelnilistek/', 0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40),
(0xb9ca290c3a276106658cf6ef87ce7912e037ffa3, 'restpaloucek.cz/napojovy-listek/', 0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40),
(0xc63e88b692405504a6c3fa56711af6564e617401, 'google.com/search?q=restaurace+na+paloucku&oq=resta&aqs=chrome.1.69i57j69i59j35i39j0i433l4j0.4761j0j7&sourceid=chrome&ie=UTF-8', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x150cf2b1e7fccafe7e82130dffeea395f485daa6, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0xb7932c03def90e7a718927cb22c9dc1daa8ac121, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipOO3C7QerlL-nB6UZLjdmG1lXxC9a1ckm4L_H7y&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x66c8507c96f07762298c9ee18b3c0099cca9ecae, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipNOYLVOQNQqsh552ye_qS66e-7SmlifYKBYosaJ&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0xebaafff716e52c6caf958023eeed01c8a1d132e8, 'facebook.com/search/top/?q=milan%20bendl', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x4a6f2ba1a6abb11b5c13ac08231403e9b8ff1c23, 'facebook.com/search/people/?q=milan%20bendl&f=AbqmnM_7LWH_3CsXtZ0rSeAGpPoqdNHEon8_FBSL5WiBV2gRKiccrMMd_Yc25JrAkh1nu7ktkC-KCCrLnLVf7616qnQPtwcXykqpgx0JNq_RaOWobOzWgE9aIVlRLevvVlE', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xfce842b01b6991ceba1ab2955d97649e5ccd6efb, 'facebook.com/milan.bendl.50', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xb5321707f473c945824759814142535d48562b34, 'facebook.com/milan.bendl.50/friends', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x835b8d534c121d548d493feb9ee92efa3ef6b2ab, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipPzrxh8THL1WEG-ID80Fargg8CdN4WDHkVchkob&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x412471a254df7b6babcc44c13bf6c8741fa0b699, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipNfM6y5r_gq7guA4CFGG7qTlJCRrIQvaEgTBVaD&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x9904155ed7c87eaa9a10614a087145ea76fd8943, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipP-G4xiJWR8j1Vxp7_zQdAn_QQNkvhn2sGu-H70&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x333ea24d331c45cd733cfdfb1728d660998a855f, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipNDSIVs7P7iyarIgzXHKJ61zK3eIMzdAKNRyKzI&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0xeaf89722cd2646f4a813c46e6599e18a5f47cf5f, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipPXFJp2D2rMXYZUgBrsumeke7dm1swN33RbPAly&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x1e4164e17d5d39e509b6fcba445f12caf56812b7, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipNeQxeW1A8IXjUHThYBbr8ivaqcGgtQ1ZYW6xt7&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0xb3f4e3208af7abe4d02d777d960b84d158366195, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipNTshBNW4xTqdTnIklhX2idDfXu79FwUjy7zYWO&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x3e5e48e79c69c378bb6abc0ef8edcd5e67177a67, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipNRrNNkoY8IUEgZtGPDIouFcZYktMz5B3AMWoQ&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0xdefb0024cb38013c2a67b52beaaa165578fc5170, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipMr8hBSvOro5XXpRjNzoiITAdFH2Ew4X4t42BeC&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x68adbae2b43e0837aa398aa3f0be5b784fdd90a8, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipORy4FZPTegap-XDoJ0PJDUAqARqcZoLvP73UqE&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x388991b7907cfbd0b043f84d975e279ad15370ce, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipObtS8GHnm0w3SgEdNmwgy2TMrOddyL7Dtqpvjl&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x18632da3a2467429e652145dbc2cc211a9fc7285, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipNJbiemuxUrPeBhV-u03127zDFL06UTVs4zKeIu&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x3d6e9b807bb5cb578cd0e39be184407756c2762f, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipMt7Q8iwcMR-ivTFXLSH0cPnedTzHdTb03g-Qpu&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0xfff1b90b95718d40872702fa879dbd519f2ec416, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipPQqvd-MJzvgvD5a2BZQCmlNWAhD7i5QbJ8HygC&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x2bb0ce25e9e5e8941a83164d6254876ed6e730e1, 'facebook.com/search/top/?q=anna%20kerndlova', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xcadf3b9062ee7169bd2260abb500d13f44d37fc3, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipMcsEab4dEfTMsXDh1nK5n3sD2clDHVNoVQtxCk&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x0d154fd5c1c84e7170c1a336a35c31a47c50b99c, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipMrJya7R5i1WEnzOr-coCivS2TI_Jo02xkCQ5w9&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0xa01f6e7b39fc8bc0cddc981359153c28878ced6b, 'google.com/maps/uv?pb=!1s0x470b947ba96c1045%3A0x1d2521ee1bdd0065!3m1!7e115!4shttps%3A%2F%2Flh5.googleusercontent.com%2Fp%2FAF1QipOCOsLE8RBVA7tYA7xG4O9BLSUs9FgMIYN5-asT%3Dw266-h200-k-no!5srestaurace%20na%20paloucku%20-%20Hledat%20Googlem!15sCgIgAQ&imagekey=!1e10!2sAF1QipNfzodlbusBR6PBIDhY7Yab0aorRwdPz7sw8k8K&hl=cs&sa=X&ved=2ahUKEwiPueKKv63sAhXTesAKHaqaCmwQoiowDHoECBQQAw', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x8c2369383aeced5b4113956f13f84fffb3ce325b, 'facebook.com/profile.php?id=100008440410232', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x9dc14da897967ceabe4c1e429f2f52ebb6e29abb, 'amateri.com/cs/lide/1945068/TSStefany', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x9a1eb74bdac20cf3588dd3d07bfca49fa5d8b830, 'facebook.com/sramkova.kata', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x399441c2aa746870bf9998c037b22ecd24e2fa7a, 'facebook.com/photo?fbid=2865862296757668&set=a.161214093889182', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x2e403b4f57ce62174729a277f5a1847c73843b40, 'facebook.com/tereza.sramkova.71', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xde02fbabc7ced1fb96f6766c6b16956ef69723e3, 'amateri.com/cs/lide/1349591/asdwq', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0xf4b9af149574be69612ce272788da90d59d6f7f3, 'amateri.com/cs/lide/2249694/AsilaQueer', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x5de5ba6e907da9f698bc3c99d94b90b8462ec6e6, 'facebook.com/search/top/?q=na%20paloucku', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xb394bed40ced9d1bce4dd0a49f89d073f467016b, 'facebook.com/restauracenapaloucku', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xfbf1328a9e0ecc60cd64dd36c5a416cd21e952ad, 'facebook.com/barbora.brlicova/videos/10219449519042171', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xf44d964ed767aa23307a9769d9e3538dad923d49, 'facebook.com/watch', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x8bc7242a15f7010b75af053601edf6ff7a1bcc6b, 'facebook.com/watch/saved', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x0bc7749a1ea7eecfcf3b3f493c1cf2e08e53946d, 'Na', 0x5efb4ac2212f109ebc889dc2a735f791dfc4119a),
(0x0077e42d70d9b1e7c5acacb361a4f57943511dee, '121303555_2613908128922162_5969728867081102015_n.jpg', 0x0077e42d70d9b1e7c5acacb361a4f57943511dee),
(0x86c3ca8b140117de670af2511d2af8eed915b159, '121303133_3380965351950037_2977274318564554963_o.jpg', 0x86c3ca8b140117de670af2511d2af8eed915b159),
(0xe52c3325544c4444097022333b27deef0ba3c217, 'amateri.com/cs/lide/1890907/Just_a_boy', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x7432c98218eb414e9115d24769cf2ee98c31d5c5, 'amateri.com/cs/lide/1285337/202', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x63914f4102d639b9c92fcbaa52312d8f83271c7e, 'facebook.com/bestiesusmevem/photos/a.1028315563977688/1864671510342085/', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x987b18732a9b59a9b1639b04b680983a081aae0b, '121524723_1864671513675418_4100271945137375907_n.jpg', 0x987b18732a9b59a9b1639b04b680983a081aae0b),
(0x1cfe1bfc6e514c9999435ac82bec3922f2bf08ab, 'amateri.com/cs/lide/1944535/Mercedese77', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0x399b37864956c5b516dc16fdfa815cb71d829571, 'amateri.com/cs/alba/2457761/mix', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0xc42566d7343008aecda74b714f6639347cedf00f, 'czc.cz/huawei-watch-gt-2-pro-nebula-gray/297503/produkt?utm_source=facebook&utm_medium=cpc&utm_campaign=huawei-watch-gt-2-pro-09-2020-zajmy-nf&fbclid=IwAR1jTLqlxKxFD7OXdLE9ZcsqMO0tJRPLQB-8Cx5kk4W-k4U8iYA3VkaAUNQ', 0xb358bf33c4b994ed990b456c3d6dd8a27fa6896f),
(0x16ba93d12ad8adb24eee5b181c5c71a6e36f5dc0, 'facebook.com/groups/1197610853621973/', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x48f24e0398e1f79e76d8650b304c280676bdb20a, 'facebook.com/groups/1197610853621973/user/100012725230080/', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xb19bc5bc712fc7be51df71173b4472559fecc02d, 'facebook.com/hanula.freedom', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x3e6fa6fa6e14fb9797a294a59ad0058721a88cd1, 'ashemaletube.com/videos/best-recent/3/', 0x7c95da8de958794a170d9faf8db3734a1ccbebe3),
(0x9bf6e9fb70c9a6c4d65bb4c74574a8fe00035201, 'amateri.com/cs/lide/1608219/triolinkaTS', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0xfaab684620b0ed4c209b0bc86035ce06d9d808b0, 'amateri.com/cs/lide/2013232/blade23', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0xd6f01864ba785834ebc854cce1dc6d09c8119981, 'amateri.com/cs/chat/232891/muzi-v-damskem#conversation', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0xd4c10a7476fc5a88b7b378a6037b51f069c62f87, 'andypola.cz/baleriny-nazouvaky-damske-nadmerne-podmerne-velikosti.html&numart=15&orden=orden&offset=5', 0x22b20a306d2e726aa9752c154bd69decb2ee27ec),
(0xb32df3bd4a042f271722e919ab19cf8731e2c88f, 'ashemaletube.com/videos/575582/anyone-know-her-name/', 0x7c95da8de958794a170d9faf8db3734a1ccbebe3),
(0x3c4fd307aff9b74700d3eece2a7b89942cd95cfb, 'about:blank', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(0xce1b90ff7bf3b0ee6b0fa54bcf4cd8cf55fe766d, 'l.facebook.com/l.php?u=https%3A%2F%2Fwww.idnes.cz%2Fzpravy%2Fmediahub%2Fmartin-reznicek-udalosti-komentare.A201013_085418_mediahub_jpl%3Ffbclid%3DIwAR1cpCztjwNbb2jP1Wk0n-GEPztFU9JR0jt6SWSpHI8XCCWQVAk6wi0O7-w&h=AT1pf2fHTe1UmnWEjcsztc1qVenb_YohYWJA5Sm0-_goik4a124c_nqZHCiY-byIcOANjMctcffmQSeaLRR3EUs1LbmeWNnx4GXskc4ceKOeTxGC5EFDmPETVwqEAuInLw&__tn__=%2CmH-R&c[0]=AT3udvI8qvg-cU2uT-FK4ovXEgFjjZ1StO_yOQZa6UVJS9L62XZgbfYbuZo4HWpqwPolKWwqcRHaLhjZFR00FFT4WyXvNUFBywpohLuFVOuzd_37_rrbDfiUOhK8rPZ9I6BLA3f9SNre1bcwaxGFj4BRoJybebMLwInNymF7evTuZdxzFdAHLMJx_jJQJg3yLz0E8-nM_g_-F5UGzuxPyJU', 0x6837c6c2824bf8df56cd6c212597838c60a5b312),
(0xfebfd7f9c7c9c534abff60dc407d3ce63e578fb2, 'idnes.cz/zpravy/mediahub/martin-reznicek-udalosti-komentare.A201013_085418_mediahub_jpl?', 0x5b078ae6536d843dc4085af2dc42c81253c02c46),
(0xf2a5c8fc9ba617f31106dfedee0da1702ebc0f07, 'l.facebook.com/l.php?u=https%3A%2F%2Fwww.reflex.cz%2Fclanek%2Fkomentare%2F103394%2Fdelame-maximum-pro-to-aby-zemrelo-1000-mrtvych-babisova-husakovstina-odhalila-premierovu-bezradnost.html%3Ffbclid%3DIwAR2iymbfC33a6EAdwC8kG9kBaZIIZuH13K1DOf8GPzS9Jr0zAHcLpZNPGG8&h=AT3fRwb6H9ZNN8aqfteMJmSe0Et40c_qWo7aMoLAb06Uj_fQk7L9G5ah33Qee0ezmdiTY7nry101pX9OuWt2dhHAy_8odphCgBvO8PaEwFWvHDdKKbiJgt3nSsEne2o1xw&__tn__=%2CmH-R&c[0]=AT0j4nPM_JHZRVTYh0_widIdYDQyXDsTfwyCFI0il8TYaf5myEcgU4KwophdgE1Sf7wKxn3FfOYgUuTqAFcHKrEuoutP0BPQOsTQUMQfXBybb5aZrYdlZY5uP548OVYeCuyvEBCuBM24xB8PZAFcKVnxrp1s-0Sfl9TCnurYXNsOb7sorNqwdmU4imXXhdYPy1EgSkKjvhJs9msmrAt7NPORobM6-QKxFg5EuIYu6S7qUbvy', 0x6837c6c2824bf8df56cd6c212597838c60a5b312),
(0x8e97e5fd54b9ed410b7d9783762caf7ed21eced4, 'reflex.cz/clanek/komentare/103394/delame-maximum-pro-to-aby-zemrelo-1000-mrtvych-babisova-husakovstina-odhalila-premierovu-bezradnost.html?fbclid=IwAR2iymbfC33a6EAdwC8kG9kBaZIIZuH13K1DOf8GPzS9Jr0zAHcLpZNPGG8', 0x459ee91d2c2d9045d63a0dbaaa20ffb519537d9e),
(0x511993d3c99719e38a6779073019dacd7178ddb9, 'P', 0x516b9783fca517eecbd1d064da2d165310b19759),
(0xe07cb0424b42ce5375e6acaef8791b7caa1bbfdf, 'Pratele', 0x42ee94c176f83f52dac3232607f805855db2e28e),
(0xa3d6e7f532220ba3870c4c5636ef5a4f4b4cc426, 'Pratele,', 0xfef23ac0ffc59b2b2e43cb345848eec3cf0c90b8),
(0x226e33efb200bf60a14f6741be168cc885e553c1, 'google.com/search?q=osforensics&oq=osforensics&aqs=chrome..69i57j0l2j0i30l5.2431j0j7&sourceid=chrome&ie=UTF-8', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x67eff0eb97b128030a50eddb8faed9930d3ac6e3, 'google.com/search?q=dvtv+pohlreich&oq=dvtv+pohlreich&aqs=chrome..69i57j0i22i30.4431j0j7&sourceid=chrome&ie=UTF-8', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x63b21617542c04c778901b9cfe8aa5d957b13d2a, 'video.aktualne.cz/dvtv/pohlreich-mozna-skoncim-na-situaci-ve-state-jsem-rezignoval/r~5b5e2c260ccd11eb8972ac1f6b220ee8/', 0x658887e67468a7e0149b4efa56c04e066cabbd80),
(0xcbbf38d75ad227a369d449d849c3aad64a55ef94, 'l.facebook.com/l.php?u=https%3A%2F%2Fwww.seznamzpravy.cz%2Fclanek%2Fprymula-zavrel-republiku-zemanovi-se-chysta-vyjimka-pro-jeho-slavnost-123940%3Ffbclid%3DIwAR3ZAbOsbBv8JLJr_jgYZWFoXREs2ZzzP8laK6_4wu3FNqHBHdbaXY2zN9M%23utm_source%3Dfacebook%26utm_medium%3Dsharebt%26utm_campaign%3Dtop&h=AT3hWRGY2vbcSC-oBdVL0wxYSew2S-rUlwjStzAVWMV4FhMISNM8LK9hP_SsiTXc5p83Z44Tb7hrm-DRRs5M52OoYKHBuQGWPhg3OGGxTOIC627uhs1JKk89ThPv-pGnRg&__tn__=%2CmH-R&c[0]=AT1h0xJxfQU5S2KQ3RdL7IIEwVzxT3ID2MWwTji5irh9PjRQchbJCFfDsjy5WGz4oDZy7GykOJ9wuAGFmZoJv_PjGWDXDlOiYy93EInND4LNSfoeLKasApH_EtR87PG_E_X6Pt0cskkNn5aMPeq_JIriduQwWdUd38WqkDMw_cTQms8AJhBzJ435hENrb5pbfsW0lgNeq0fEBmwPJjFFizwS4osl9kxu1jPHnALG54h6BUg4C6az', 0x6837c6c2824bf8df56cd6c212597838c60a5b312),
(0xce8d6b18c57515d647a7cc1c55dab37332435f93, 'seznamzpravy.cz/clanek/prymula-zavrel-republiku-zemanovi-se-chysta-vyjimka-pro-jeho-slavnost-123940?fbclid=IwAR3ZAbOsbBv8JLJr_jgYZWFoXREs2ZzzP8laK6_4wu3FNqHBHdbaXY2zN9M#utm_source=facebook&utm_medium=sharebt&utm_campaign=top', 0xd205122590dddf9adca9a07accdfb87a1142ca2c),
(0x7473662d7f5a340bf55e5df69a06f18b6bf8c2a0, 'google.com/search?q=innova+stoma&oq=innova+stoma&aqs=chrome..69i57j35i39j0l6.2511j0j7&sourceid=chrome&ie=UTF-8', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x844d4bc730dd848f678ec6376d890d5ca915b71b, 'innovastoma.cz', 0x844d4bc730dd848f678ec6376d890d5ca915b71b),
(0x9beda3a834701ef71bc14bd9158f937f617ad233, 'amateri.com/cs/lide/1766970/Lucinka-TS', 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47),
(0xd7eb5c8537cd440127aab9e0c849d9b2f385c080, 'facebook.com/photo/?fbid=1328679677475164&set=gm.1212825155757079', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x230ca5b0a175b53ee536705a85736de46df9db1a, 'facebook.com/groups/1087768914929371/', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x39e372a9f8c38a6f9a60ee8252ee530bcb25ac42, 'facebook.com/search/top/?q=kačka%20limburská', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x2b2d0f367a795db526639957ef2353844b082420, 'facebook.com/photo?fbid=2948350265191950&set=basw.AbqMjlUyZpJsZ8t4eqpc-SE7tkWEoqz94eQ6aipwqEPQ868O3tYrCM4qRGEvOcxADusJ965GpB6URh1-wQs_QVrWSEN-QI0bpXPaw4WRga-Z0YhspVdtu_nxJ9ixR_hwf7SQHBtHQj5ym2KDrfBzjNZLdcU1FSi6EG_pKxMvCKKiLw', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x44469c8e6a8ce12b2e627b535a18e0d19a05e89d, 'cooljobs.eu/en/22230?fbclid=IwAR1o-f54EI1pt_0deL_KCOWZHG6bgU4csRYQg6-ZHALtMK-B4L_rDmPRIBE', 0x72ccf9723a0e199147589ad7a90e54f41ad1abfb),
(0xda75f8a0b609b09b8ed1c1dc274e2908a0e46ff6, 'Zac', 0x2e4a3747418a6da627fb2222179aafaa34eb8cc6),
(0x3b8cb9e7220530d21a74e9f1935af122390c5bac, 'facebook.com/hanula.freedom/friends', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x420142fc6e82ba27caae0371fecda6feec752208, 'facebook.com/jan.kuchar.7982', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x476d88d2be83d176a2bfcba780052504ebb4169a, 'facebook.com/karolina.kunclova', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x842b183458ff92a7b494973e4b098e1d8011c941, 'facebook.com/photo.php?fbid=2781456841958505&set=pb.100002826495033.-2207520000..&type=3', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0xc0ea2c7e25b9117b9692a862308b7e9b341294e8, 'shemale.ac', 0xc0ea2c7e25b9117b9692a862308b7e9b341294e8),
(0xa88543c3d80372c16947750ebb0e07b8583d8881, 'facebook.com/RomanSvihalek/posts/10207989637216598?comment_id=10207989751179447&notif_id=1602617639701223&notif_t=feed_comment&ref=notif', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x93e67f4152acf8211e7153704c9a652487c6f86d, 'facebook.com/groups/1197610853621973/user/100038862342474/', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x610f6dedd1133686031dbce65e831cb8918f2934, 'facebook.com/charlottka.mayerova/videos/2253599511450507/', 0xb7c70898d90f5bb3a32353817e451b646b40299a),
(0x01c0a9ad3daf840bdc9236c054208f1c2c98dca6, 'root.cz', 0x01c0a9ad3daf840bdc9236c054208f1c2c98dca6),
(0x02708d0c0a7d557b1bacfe51dc551ef8016d3654, 'google.com/search?q=roman+paukner&oq=roman+paukner&aqs=chrome..69i57.2735j0j4&sourceid=chrome&ie=UTF-8', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x1b90bb3c7108d16143ec67e2986d74fe9965ad8d, 'google.com/search?q=roman+paukner&sxsrf=ALeKk00zm_scsBzo2NNYP7Nm_Qn62R7Log:1602624026582&source=lnms&tbm=isch&sa=X&ved=2ahUKEwib5L_ev7LsAhX-D2MBHWcoCQYQ_AUoAXoECAsQAw&biw=2102&bih=1343', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x984d5209f3e45cb985a4bd1a0b03636cd9d995de, 'Netf', 0x240d4a02450f4a59822d6b6463e23f1df37aa4f0),
(0x04ace8a477590951e7a6f6aced3f17ce8c51bf24, 'Netfli', 0x710fa1c5f7fb5454dea23e55e1a0b43908929400),
(0xb3bd1ba7b9502b1e36493d1022425a553e50c80f, 'https://www.activitymon.com/en/download/employee-surveillance', 0x2bc6cd07004ef029dd46b9dc1ebca51cfa4d923d),
(0xfa3357e8b465fed70041dc47e39ec9eac974e62d, 'chrome://new-tab-page/', 0x0ca5178ae2a79fd2af8663fc0ed979455b1462f0),
(0x6b982bbec32997016b53629e0b988b4e870d0bb7, 'https://www.google.com/search?q=GetLogicalDrives&rlz=1C1GCEU_enCZ925CZ926&oq=GetLogicalDrives&aqs=chrome..69i57j0l4j0i30l5.1199j1j7&sourceid=chrome&ie=UTF-8', 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45),
(0x12b20e8e1f2bc69839950e92ff3658a4ab5c455e, 'https://docs.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-getlogicaldrives', 0x9ca05afb1a49f26fb59642305c481661f8b370bd);

-- --------------------------------------------------------

--
-- Table structure for table `User`
--

CREATE TABLE `User` (
  `Id` int(11) NOT NULL,
  `Name` varchar(50) CHARACTER SET utf8 COLLATE utf8_unicode_ci NOT NULL,
  `DomainId` int(11) DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `User`
--

INSERT INTO `User` (`Id`, `Name`, `DomainId`) VALUES
(1, 'sviha', 2),
(2, 'sviha', 3),
(3, 'sviha', 4),
(4, 'svihalek', 5);

-- --------------------------------------------------------

--
-- Table structure for table `WebInfo`
--

CREATE TABLE `WebInfo` (
  `Guid` binary(16) NOT NULL,
  `WindowGuid` binary(16) NOT NULL,
  `UrlHash` binary(20) NOT NULL,
  `CaptionHash` binary(20) DEFAULT NULL,
  `Started` datetime NOT NULL,
  `Stopped` datetime DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `WebInfo`
--

INSERT INTO `WebInfo` (`Guid`, `WindowGuid`, `UrlHash`, `CaptionHash`, `Started`, `Stopped`) VALUES
(0x22561c63d0a04af8b4579298437adb23, 0x81fee9c292ee41249d33dc501d805e66, 0x16642458615502916cda26005dca208418a2e7d0, 0x77e5cf5b13505580b5c66733614541641d71d665, '2020-10-08 21:49:39', '2020-10-08 21:49:40'),
(0x87aa93b022e442c4a1056a4947543f5c, 0x81fee9c292ee41249d33dc501d805e66, 0x16642458615502916cda26005dca208418a2e7d0, 0x505d820a541ba6c81497c382f64d3b482ad562e9, '2020-10-08 21:49:40', '2020-10-08 21:49:47'),
(0xb77ec16c4ad842ed91e2ba3e889e2bb1, 0x81fee9c292ee41249d33dc501d805e66, 0xca38f69ff904faf80ba94cf5676e011a59b8d232, 0x9824c263d156a1d4242022da738dc2869ca7bcc1, '2020-10-08 21:49:54', '2020-10-08 21:49:55'),
(0x0e4ef36f57d642c7aa051573ddb2cbb0, 0x81fee9c292ee41249d33dc501d805e66, 0x9cb9a2120f91dc8bb790b581ad04172075b98f73, 0x9824c263d156a1d4242022da738dc2869ca7bcc1, '2020-10-08 21:49:55', '2020-10-08 21:50:07'),
(0xdec9d1fae6fe4ab388239043e4f702a5, 0x81fee9c292ee41249d33dc501d805e66, 0x8090cbac4dae1e4d0ecfb8e4deaabb9ff13671ad, 0xce4f37dc981816f68669d0f7923330f58366b9c0, '2020-10-08 21:50:34', '2020-10-08 22:26:39'),
(0x01647f843f7546a99b5deef84d5a358a, 0x75b7e61c300748999e49595634c9bbfd, 0x9cb9a2120f91dc8bb790b581ad04172075b98f73, 0xfc07b705c1b41c0ccd38dd3e2cd1363882204fc0, '2020-10-08 22:26:39', '2020-10-09 09:23:36'),
(0x7adc76d7e62a4a9586e2af81a0867730, 0x81fee9c292ee41249d33dc501d805e66, 0x9cb9a2120f91dc8bb790b581ad04172075b98f73, 0xfc07b705c1b41c0ccd38dd3e2cd1363882204fc0, '2020-10-09 09:23:58', '2020-10-09 09:24:09'),
(0x24fc1b79c13f4446abee8f0f6635fa37, 0x81fee9c292ee41249d33dc501d805e66, 0x8090cbac4dae1e4d0ecfb8e4deaabb9ff13671ad, 0xce4f37dc981816f68669d0f7923330f58366b9c0, '2020-10-09 09:24:09', '2020-10-09 09:24:10'),
(0x6a5313e4b2ff4ef896f172a73acd1729, 0x1ff55c9ca85e468990db64f6a8fcb7cd, 0x9cb9a2120f91dc8bb790b581ad04172075b98f73, 0xfc07b705c1b41c0ccd38dd3e2cd1363882204fc0, '2020-10-09 09:24:10', '2020-10-09 09:24:17'),
(0x847e25bdc1a34cbe9c19144c1e309d56, 0x81fee9c292ee41249d33dc501d805e66, 0x9cb9a2120f91dc8bb790b581ad04172075b98f73, 0xfc07b705c1b41c0ccd38dd3e2cd1363882204fc0, '2020-10-09 09:46:23', '2020-10-09 09:46:34'),
(0xd611a3e0b2054076802add85b18a64ab, 0x81fee9c292ee41249d33dc501d805e66, 0x182fc9451fb28bfa969a0d1d563b1b61a9ec98b2, 0xc80dc21f8a06d126f16735bc0309eff13de72e9c, '2020-10-09 09:46:43', '2020-10-09 09:46:56'),
(0x4054510e96884fdcac9bbf869b1df456, 0x81fee9c292ee41249d33dc501d805e66, 0x640190cc90ae52dab2c03c9e395ad05967de80ba, 0xa6b265131097344a6396e3b389041d5a428b0c6b, '2020-10-09 09:46:56', '2020-10-09 09:46:58'),
(0xa0a4c943bc864a018fe1a8a37e0379fe, 0x81fee9c292ee41249d33dc501d805e66, 0xfb4c3c41093ae2f30cbfac1bc5f37afe79c58c7e, 0x894ce5714c59affa15e734b22c55b2d9c078e978, '2020-10-09 09:46:58', '2020-10-09 09:47:30'),
(0x42fcc82b87d945f1b76848b7bb3109a2, 0x81fee9c292ee41249d33dc501d805e66, 0xfb4c3c41093ae2f30cbfac1bc5f37afe79c58c7e, 0xe4795f2abdf48c752bad6f9aee576e4bf04379ff, '2020-10-09 09:47:30', '2020-10-09 09:47:30'),
(0x116a0f0b64a14371b92fbf3311549691, 0x81fee9c292ee41249d33dc501d805e66, 0x3ee35a1840fef3935954536f257bb09ec4968061, 0x2d9437b7b05d570995ca783f629bb064e1120554, '2020-10-09 09:47:30', '2020-10-09 09:48:12'),
(0x8eb15e1ab7024639b3d18917f63e24d2, 0x81fee9c292ee41249d33dc501d805e66, 0xfb4c3c41093ae2f30cbfac1bc5f37afe79c58c7e, 0xe4795f2abdf48c752bad6f9aee576e4bf04379ff, '2020-10-09 09:48:12', '2020-10-09 09:48:22'),
(0x24f327b21a35436fb614dc13014965cd, 0x81fee9c292ee41249d33dc501d805e66, 0x5651291678fe7991927a7ab974bbd6c41db72950, 0x1fb215f0546e863d608633a06d99e9ee2625bd3b, '2020-10-09 09:48:22', '2020-10-09 09:50:43'),
(0x37957783cddb47e59dec102551e3dc1c, 0x81fee9c292ee41249d33dc501d805e66, 0x5651291678fe7991927a7ab974bbd6c41db72950, 0x75f02956d6a9962369dde7f96d8577b06fa26b15, '2020-10-09 09:50:43', '2020-10-09 09:50:45'),
(0xfff5cdf572c6449c8be58d253922a093, 0x81fee9c292ee41249d33dc501d805e66, 0x1a327c5e8073520c25f3b77d9f1ce4c444cecb18, 0x1c8c7ee7f28c4e7375746f1926cf88c379d193eb, '2020-10-09 09:50:45', '2020-10-09 09:55:37'),
(0xba8336e109dd459494249a3324dd3b30, 0x81fee9c292ee41249d33dc501d805e66, 0x5651291678fe7991927a7ab974bbd6c41db72950, 0x75f02956d6a9962369dde7f96d8577b06fa26b15, '2020-10-09 09:55:37', '2020-10-09 09:55:53'),
(0xd898686bb77a4e33bc9c4104b55efb54, 0x81fee9c292ee41249d33dc501d805e66, 0x8d12b19af4f68e4e52f0bbb5b834c460709d7073, 0xdb32891b40bcccf633850190dd3569b85bf32f78, '2020-10-09 09:55:53', '2020-10-09 09:55:56'),
(0x7e2938f0e00246949d1b21c493ce92b6, 0x81fee9c292ee41249d33dc501d805e66, 0x5651291678fe7991927a7ab974bbd6c41db72950, 0x75f02956d6a9962369dde7f96d8577b06fa26b15, '2020-10-09 09:55:56', '2020-10-09 09:56:06'),
(0x4b6036cc16b94cc0810094c00ab74c80, 0x81fee9c292ee41249d33dc501d805e66, 0x5651291678fe7991927a7ab974bbd6c41db72950, 0xa554bb4e85e4cab9d8bf728cf35eece147d5d818, '2020-10-09 09:56:06', '2020-10-09 09:56:08'),
(0x40fe5298cb4a497bb42f945b7a9c7020, 0x81fee9c292ee41249d33dc501d805e66, 0x8d12b19af4f68e4e52f0bbb5b834c460709d7073, 0x08f09000fc79fc3cade9e8d9a9c1f862af218c89, '2020-10-09 09:56:08', '2020-10-09 09:56:24'),
(0x75ea4f4f306c4213bf92b9c7aa4508e1, 0x81fee9c292ee41249d33dc501d805e66, 0x8d12b19af4f68e4e52f0bbb5b834c460709d7073, 0x08f09000fc79fc3cade9e8d9a9c1f862af218c89, '2020-10-09 09:56:32', '2020-10-09 09:56:45'),
(0xc0f96e5735974a43a907379b591d0073, 0x81fee9c292ee41249d33dc501d805e66, 0x8bc9e0932a1eb341014d9720565abad1a39900c0, 0x19661d3d7246094fad4d2cb1006c36acb0a395a2, '2020-10-09 09:56:51', '2020-10-09 09:56:55'),
(0x99e0dab0a4b64e4d9f45fa731146be4b, 0x81fee9c292ee41249d33dc501d805e66, 0x8bc9e0932a1eb341014d9720565abad1a39900c0, 0xfd36563d4d78f2309bc7fd78abb0c9e92c7dfa87, '2020-10-09 09:56:55', '2020-10-09 09:56:56'),
(0x865c1db19ec6408c9058bb22cd7e0e8c, 0x81fee9c292ee41249d33dc501d805e66, 0x60d38748b3b361f9343b04d399b3a03d4b94c423, 0xfb370fef131e283e50aee89ce838f1a3f52ada2d, '2020-10-09 09:56:56', '2020-10-09 09:57:19'),
(0xf46dcae7b6ea45d9ad760e6be2800908, 0x94bda59bbb3d44cbba3d07cadb8d61a5, 0x67d331b5fbd91d607e8c1a54ef18f33d731c67d7, 0x2011419d15fad0104eb852d1704f8680734d3b34, '2020-10-09 09:57:19', '2020-10-09 09:57:41'),
(0xbd004e7dbc23472587348afd69dd0680, 0x346c0bf1c14f4754867e67a6b58a5b03, 0x67d331b5fbd91d607e8c1a54ef18f33d731c67d7, 0x2011419d15fad0104eb852d1704f8680734d3b34, '2020-10-09 09:57:42', '2020-10-09 09:57:44'),
(0x99e3400d28bf4243a6ca0afb4d1eb654, 0xce2e502eefd74b668a57d94e3ae32e11, 0x67d331b5fbd91d607e8c1a54ef18f33d731c67d7, 0x2011419d15fad0104eb852d1704f8680734d3b34, '2020-10-09 09:57:48', '2020-10-09 09:57:49'),
(0xd93074e6fac74f5baf7ada07f34f940b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x67d331b5fbd91d607e8c1a54ef18f33d731c67d7, 0x2011419d15fad0104eb852d1704f8680734d3b34, '2020-10-09 09:58:11', '2020-10-09 09:58:12'),
(0xda4f59dac3e04047af090e1fc2bfdbb9, 0xa32730f915fb4940860e455cec5c39d8, 0x00353c9e55a4553a98750295f125f7a7c27ffac2, 0xda59ccfd725b3fcba214a7e97c79133ec0cf4372, '2020-10-09 09:58:41', '2020-10-09 09:58:41'),
(0x6d0235e44e754872840ada7415242515, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x3858e84ccaccab32c5aa0dc13539886084d03d8f, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:58:43', '2020-10-09 09:58:44'),
(0xa4b521899f8a4921880aabe192275ccd, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xba96f72e2f253e7f0b448588f26c89fc05794fa4, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:58:44', '2020-10-09 09:58:45'),
(0x96b4a19ae6114fc3acfa26ec5b64328a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xa6b6ea31c49a8e944efe9ecbc072a26903a1461a, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:58:47', '2020-10-09 09:58:48'),
(0xc75f7bd04a844f77a6e4ea1ca2ccad42, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xa7207d810283316720d56ed0782a65f6ea6cd5a3, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:58:48', '2020-10-09 09:58:49'),
(0xbe4edd0789de4f818a7dd9da6f2eb03f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xa8bbacb7a8f759d336305048946e3f3ab3dfeffe, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:58:49', '2020-10-09 09:58:51'),
(0xf7d0200af52d44489cad0842bada6f71, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x072b90e137d9168633b2e8d65ed4385bc9e45897, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:58:51', '2020-10-09 09:58:52'),
(0x47a5e97622684ea08cc8dc2c8cfd4937, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb8065fd5bc100c81f528adcdd55ab4c115ce39ff, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:58:52', '2020-10-09 09:58:53'),
(0xb8d8f47ea2d144108bced13e9246b6fe, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x36cb194ab8ae947799bb42e86c55e5fa1dc9cffe, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:58:53', '2020-10-09 09:58:54'),
(0x0a100d44408e47bcb20d8d873ecfc494, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x9bdb8fa1ab1ad8a8c9a36025fbc2412164af9623, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:58:54', '2020-10-09 09:58:57'),
(0x06000c8066f3488aae664cab48223dc1, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb1fcd00894298cb4fcf3a18bde5a4c6fb903f620, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:59:04', '2020-10-09 09:59:05'),
(0x71e998b682454f97bad08736aa762d4b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xce590478542dc31ca46fdb03fd9d738312895654, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:59:05', '2020-10-09 09:59:06'),
(0x975b2163484646fd80c7d599fbee5c29, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x815f39b864f97845039c1b93b951eb2d149167d4, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:59:06', '2020-10-09 09:59:07'),
(0xf04c14dc72034f2db627cc89eee0e21a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb1fcd00894298cb4fcf3a18bde5a4c6fb903f620, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:59:15', '2020-10-09 09:59:16'),
(0xdc116e8043524d8bb5c10591a5b9640c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xbc98c951ea25665ad1ef073def053abf77ef2488, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:59:16', '2020-10-09 09:59:17'),
(0x1410de40727f43479882bec6830ea5b9, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xf80dce0a1fc1d20cedc0b3e8658738d3234b8f9f, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:59:17', '2020-10-09 09:59:18'),
(0xd17fb980611f4f8ba689d9999100212b, 0x308a7e7ddfd743fcb62e8544c3e7762d, 0xd83afca58503372cfd3ee7e834951ea824ee9b58, 0xbd3822348ad84f83f53a1c6b3299e21f464c85d6, '2020-10-09 09:59:18', '2020-10-09 09:59:20'),
(0x498ed88bf1664eb2bd5f4bbc7bd40343, 0x81fee9c292ee41249d33dc501d805e66, 0x67d331b5fbd91d607e8c1a54ef18f33d731c67d7, 0x2011419d15fad0104eb852d1704f8680734d3b34, '2020-10-09 09:59:30', '2020-10-09 09:59:33'),
(0x05f3f344dcee43aea1a5da0d04094020, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8bc9e0932a1eb341014d9720565abad1a39900c0, 0x19661d3d7246094fad4d2cb1006c36acb0a395a2, '2020-10-09 09:59:33', '2020-10-09 09:59:34'),
(0x05a4ef45f39845cab82be4e78420d5e3, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x03e41dfd234a90d4109b3d6960794bb4f7fb5fe4, 0x28e9ff99b79848e74e4815793237a97a371058c9, '2020-10-09 10:03:12', '2020-10-09 10:03:14'),
(0x67061a5b92bc437c9a63a28750b92381, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-09 10:03:36', '2020-10-09 10:03:40'),
(0x7aa62e0e66d64c47b35ab1b587b7ba9f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x7c95da8de958794a170d9faf8db3734a1ccbebe3, 0x7151149b5016195ab136ffb2fdb314529ac0f987, '2020-10-09 10:03:45', '2020-10-09 10:03:45'),
(0x2bcfdf4af646462ab777f68be37fce71, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb24d0dc1ddf59b378f5ec4dfccfe8c717a9eae11, 0xec48c72cfab7a8541c9eb95fdd805fd705a47ef6, '2020-10-09 10:04:02', '2020-10-09 10:04:03'),
(0x96342bc5389b483e939dd5bc91e17572, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x1699c7ad35d1f4e6291a4132382a96baec3cd01b, 0x800e007bdcdf6bcdbcf0a14d97181b53491b9676, '2020-10-09 10:22:17', '2020-10-09 10:22:17'),
(0x3f93b47dc32e4aa08c721f6ef33ee4b9, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x9bdb8fa1ab1ad8a8c9a36025fbc2412164af9623, 0xb0c8266929fcf2e54ba58bb1e7dc2becea4d6a1c, '2020-10-09 10:22:58', '2020-10-09 10:23:09'),
(0xc2f431c6d8434de48aeffd85dfac5163, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 10:23:09', '2020-10-09 10:23:16'),
(0xa53b38bb608148f08ea720c9c2f0fcf8, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 10:23:16', '2020-10-09 10:23:39'),
(0x45e203d9c5c143f4a3f98496777d0055, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-09 10:23:45', '2020-10-09 10:23:46'),
(0x09463e97c2ea4387abeab4c919e2826d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8bfb58c3490bc766ec49e339ede759cca92a7153, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-09 10:23:54', '2020-10-09 10:23:54'),
(0x8da6a4e8658a49f0917999e9b8cc5be1, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x81a7e72e81354044839479a56a26131ed3cb8a10, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-09 10:36:24', '2020-10-09 10:36:25'),
(0xa8a10d5aee984e44bb6101a08334af65, 0x81fee9c292ee41249d33dc501d805e66, 0x8bc9e0932a1eb341014d9720565abad1a39900c0, 0x19661d3d7246094fad4d2cb1006c36acb0a395a2, '2020-10-09 10:37:08', '2020-10-09 10:37:25'),
(0x287f61e28b5948e187969704f71e9277, 0x81fee9c292ee41249d33dc501d805e66, 0x2e80be1d2a4eba2df65ebdfa842dd35cd6b5a725, 0x78b173dd219579d527deeecff1f4ebb800eda4f3, '2020-10-09 10:37:25', '2020-10-09 10:37:28'),
(0xc6e2d7c91e5a415294dee81584d6e44d, 0x81fee9c292ee41249d33dc501d805e66, 0x172f02c6e18277237f16fc9c60152dd2b9752861, 0x9f20adfe656dd78aa65ec1a6679a36ec11988712, '2020-10-09 10:37:28', '2020-10-09 10:37:32'),
(0x2bbbee541c34445096dd1f2104e70617, 0x75b7e61c300748999e49595634c9bbfd, 0xcf243dded33df95ed154bd85d925dbee7db064dc, 0x9f20adfe656dd78aa65ec1a6679a36ec11988712, '2020-10-09 10:37:32', '2020-10-09 10:37:40'),
(0xd100ea03fd4049ee9f15d581d6ed9f77, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xcf243dded33df95ed154bd85d925dbee7db064dc, 0x9f20adfe656dd78aa65ec1a6679a36ec11988712, '2020-10-09 10:38:02', '2020-10-09 10:38:05'),
(0x9d609cbe1f424254b708a1878b74885e, 0x81fee9c292ee41249d33dc501d805e66, 0xcf243dded33df95ed154bd85d925dbee7db064dc, 0x9f20adfe656dd78aa65ec1a6679a36ec11988712, '2020-10-09 10:38:17', '2020-10-09 10:38:19'),
(0x4a431f89a8ed487c846ad0a1dcd595ad, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8d12b19af4f68e4e52f0bbb5b834c460709d7073, 0x08f09000fc79fc3cade9e8d9a9c1f862af218c89, '2020-10-09 10:38:19', '2020-10-09 10:38:22'),
(0x6a5acc09946643cc94ef62c2a5b0f068, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x7a3f3c66380fde73a139e1e429e483357d85fbf3, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-09 10:43:45', '2020-10-09 10:43:47'),
(0x08f0337320f9481eb1af49db4d4e9838, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x5c83974ab9e0d09f461609bdf31d75d00823e0b6, 0x3f02302b001502588c9831a9478c0e48754b729c, '2020-10-09 10:57:32', '2020-10-09 10:57:35'),
(0x557d311ea89a40c5a5c0e7fef261729f, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x6c7434866afa8929c7c9c5241e45c7c2431cf3ed, 0x3f02302b001502588c9831a9478c0e48754b729c, '2020-10-09 10:57:35', '2020-10-09 10:57:36'),
(0xc6620fb6cb5845a6b3d783d9806e0b7b, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x55196a4732229c913da2001b34c26359b46667e0, 0x3f02302b001502588c9831a9478c0e48754b729c, '2020-10-09 10:57:36', '2020-10-09 10:57:37'),
(0x80e4bbc1cf314b08a9566fd0d6e2b581, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xd462124582a0b58ad5acc01ac4c62a9dcd7f03bc, 0x3f02302b001502588c9831a9478c0e48754b729c, '2020-10-09 10:57:37', '2020-10-09 10:57:39'),
(0x10a2825627dc499d8a7caf3ada6cc329, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x24d4ec79b78fabda82a291643c56c92df7ca3d74, 0x20a353adce014b6d21bfe64f1f556bef4f4f720a, '2020-10-09 10:57:39', '2020-10-09 10:57:57'),
(0xdac64a122ed24ff7836ad79d25aedf14, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x2cc63bd4bde64f6d77f28ed017bd9e3c3f2bfa8e, 0x29bbfbcabd5e12667dc2e679059ac2c1a6f8ebb8, '2020-10-09 10:57:57', '2020-10-09 10:58:35'),
(0x97fb4adc5ba149e29e03a4e75fc13ab5, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x138eb583ebfb443985c0866725b58f8dbfb607d6, 0xdaeb2e389c34e0f1e4a78ce8558241ead7cd2d05, '2020-10-09 10:58:35', '2020-10-09 10:58:59'),
(0xa17f345eb0e34d9dac33f1f3e9e872e2, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xf91681f5fe5fea57d49dea2050fad46cff3cc65e, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 10:58:59', '2020-10-09 11:00:16'),
(0x793a9d099f804cb7af52689d7d14a1d0, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x27d5482eebd075de44389774fce28c69f45c8a75, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:16', '2020-10-09 11:00:17'),
(0xef0e243ff9f5418fa7fdb4904208bcf1, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x80f6b1db5d2c25e15a77836728a708218a092cbc, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:17', '2020-10-09 11:00:18'),
(0x14e8f51b0c3a42eb8181b847b64ff65a, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x77b5f8e343a90f6f597751021fb8b7a08fe83083, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:18', '2020-10-09 11:00:19'),
(0x7f223e1b0a0048bf930eda20afa87a8e, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xf939f03112fe1e980f484e1313a516e9b653f137, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:19', '2020-10-09 11:00:20'),
(0x4cbd85a2cf4f41049cbe2e963f5c010f, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xa9a13761cc52db0d4b141d7eb3a53ce6feaa4927, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:20', '2020-10-09 11:00:21'),
(0xeae2fdc741bb4714a0625f4bf8d24dcd, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x467e8a264a42b7cc416d9fc596f93cf09ff6b9ce, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:21', '2020-10-09 11:00:22'),
(0xfb10490d97904db588feca5cd908a19d, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xad769eb0a53c8f9a853622a930d93d4e54f73d98, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:22', '2020-10-09 11:00:23'),
(0x4f4bcb8ad5474c819ba051321f96d3da, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xd72f4f567473390f535a9dc232ebac02e931313e, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:23', '2020-10-09 11:00:24'),
(0x6c4cfddc3d63492381dc5e068214ac01, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x215bbd7b92e9cdd113e476f43ad8cbf3f08b266f, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:24', '2020-10-09 11:00:25'),
(0x2d5c0f3b7ea44b03ae1efdcdb386ec83, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xd8ea11a5495373013a18729ccb56d7ba0746e131, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:25', '2020-10-09 11:00:26'),
(0xbe08334ef13f4a1d9ef1b9479131eeb2, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x28a7c42d0bd51287a42874366b3aa471d2e4dd74, 0xae56574e877fc7a21e991120b8eaa9e0bbb5d6f9, '2020-10-09 11:00:26', '2020-10-09 11:00:28'),
(0x436252ccc02649b0b9d60ce4d871c0e3, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x28a7c42d0bd51287a42874366b3aa471d2e4dd74, 0x1fd53f709a7a1063dfa2e54546161c24eb251265, '2020-10-09 11:00:28', '2020-10-09 11:00:33'),
(0x7701e9b95d784a82bfcc845f9597c40e, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x8251318f3c040d6c2a20a9e12c1eef0e3ffaf821, 0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, '2020-10-09 11:00:33', '2020-10-09 11:00:46'),
(0x3cbab69bc160407e9d39bbff85d9812e, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xf8dc2a45bb504af994c68e9c2ec41dd93d4ebb29, 0xa79af387f53f3ed01df59ee0c0212f9e022785dc, '2020-10-09 11:00:46', '2020-10-09 11:00:49'),
(0xdd640232215e40aab0c0c3aa81a0893b, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x7504d5a63b1b48100492aa8e16b592f169839236, 0x239604f66a8526b306cc96ecac6077a748a52527, '2020-10-09 11:00:49', '2020-10-09 11:00:50'),
(0xd203584a57bf45e98de06093551bfb88, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x7504d5a63b1b48100492aa8e16b592f169839236, 0xa79af387f53f3ed01df59ee0c0212f9e022785dc, '2020-10-09 11:00:50', '2020-10-09 11:01:04'),
(0xd1bca8947c764761b4470214256d5273, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x41263d332d3f938fb8bc0379000f9cb56794c393, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:01:04', '2020-10-09 11:01:08'),
(0x9fe3421abd77407f9e9ba97090eaaf85, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x3765e90c8db2513de7f679ac3ec6ade608fa058d, 0x239604f66a8526b306cc96ecac6077a748a52527, '2020-10-09 11:01:08', '2020-10-09 11:01:14'),
(0x7b8e9fbb77d04e0dba0e95a3ad33b39f, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x41263d332d3f938fb8bc0379000f9cb56794c393, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:01:14', '2020-10-09 11:01:17'),
(0x2a1ea4f904924c75a984b8be75be5d15, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x7e781440b798aec61fadf26f5bed9f5a356fe2e1, 0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, '2020-10-09 11:01:17', '2020-10-09 11:01:23'),
(0x7f273efa47264cbc8e6cd5934a2929f3, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xfb18ec15b20c8d6cc421f544fff919eecaad342e, 0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, '2020-10-09 11:01:23', '2020-10-09 11:01:24'),
(0xc47fffdc33d3437ab903f223a3b592c2, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x27a6bf12a69ee9307536d32b6912369fc88e1b92, 0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, '2020-10-09 11:01:24', '2020-10-09 11:01:28'),
(0x23470c2538bd4762b49dba42df9acad7, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x97de1ef9a036b648a92107584082cd88869e518c, 0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, '2020-10-09 11:01:28', '2020-10-09 11:01:29'),
(0x8a9d9e3ee4c447e2b663d096f05eef5a, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x09dfcf8f68fd6480491aeb7880912a115ef83f9e, 0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, '2020-10-09 11:01:29', '2020-10-09 11:01:30'),
(0xc7129a8cc1c545e484555d0ff8ebda1e, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xfeaa8f1fb0f38e7eb5936c5a92d7fed38f9bdfd5, 0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, '2020-10-09 11:01:30', '2020-10-09 11:01:31'),
(0x8391631273e54800bb6ab195f9af09e9, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xf6807db26338045e9c5846e382e7bce7c7ceecc4, 0x1fd53f709a7a1063dfa2e54546161c24eb251265, '2020-10-09 11:01:31', '2020-10-09 11:01:33'),
(0x42139f79257649fb86a9b01058d9be26, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x7c1a51deb0c178653d73ec19d2fc2f4b37454154, 0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, '2020-10-09 11:01:33', '2020-10-09 11:01:39'),
(0x527c5f93ec464ae1ad34985cfb88931a, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x15dc90198e7f29b34fc270f0a7df71ad8cf31425, 0xa79af387f53f3ed01df59ee0c0212f9e022785dc, '2020-10-09 11:01:39', '2020-10-09 11:01:42'),
(0xa1e68bbf7a684ce691ee721d66ae8cd9, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xe11f126d82c5c5360898b57ecf2d07efbd47742a, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:01:42', '2020-10-09 11:01:43'),
(0xc17109ca95324505a4cde7ce526e8613, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x4d394d21df06f0cb9ede40c1d8c3ba1df992a594, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:01:43', '2020-10-09 11:01:56'),
(0x3687a7ee4a1944b2923da3c4709e2ed2, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xc424feb4bb6cf0f398ac1430e2420f825417ec06, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:01:56', '2020-10-09 11:02:48'),
(0x0ba69a0e913e4500828656903223dc37, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xe11f126d82c5c5360898b57ecf2d07efbd47742a, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:02:48', '2020-10-09 11:02:50'),
(0x2814dd65d99944e597d656cde63ff62d, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x4d394d21df06f0cb9ede40c1d8c3ba1df992a594, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:02:50', '2020-10-09 11:02:52'),
(0x692b39afe0874718830f35b6915c9cfb, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xc424feb4bb6cf0f398ac1430e2420f825417ec06, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:02:52', '2020-10-09 11:02:57'),
(0xc8f2204920254a8da26bbfb085805d3d, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x01fc8edc3425b35594d013cdb14b8502c4c297c2, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:02:57', '2020-10-09 11:32:07'),
(0x7a12447f4f7847fabebf2f69a7959644, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x4d394d21df06f0cb9ede40c1d8c3ba1df992a594, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:32:07', '2020-10-09 11:32:08'),
(0x7a4ad5c60c354a44a1863c1f95cc756f, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x7c1a51deb0c178653d73ec19d2fc2f4b37454154, 0x239604f66a8526b306cc96ecac6077a748a52527, '2020-10-09 11:32:08', '2020-10-09 11:32:09'),
(0x5395d71b9fb64f58871d18d0ceca1636, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x7c1a51deb0c178653d73ec19d2fc2f4b37454154, 0x5a74e24b3c907a299fcde197fc1d6574fc05be5e, '2020-10-09 11:32:09', '2020-10-09 11:32:12'),
(0xc1db808cde0340208b91bda09d922861, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x15dc90198e7f29b34fc270f0a7df71ad8cf31425, 0xa79af387f53f3ed01df59ee0c0212f9e022785dc, '2020-10-09 11:32:12', '2020-10-09 11:32:15'),
(0xf751f71f78b94ad39ecf657c1f7f6d73, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xe11f126d82c5c5360898b57ecf2d07efbd47742a, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:32:15', '2020-10-09 11:32:17'),
(0x0685013d7fba43a5a35e8fa0875b5f9a, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x4d394d21df06f0cb9ede40c1d8c3ba1df992a594, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:32:17', '2020-10-09 11:32:31'),
(0x034d79bb92394a83a1e31a8bbf7be570, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xc424feb4bb6cf0f398ac1430e2420f825417ec06, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 11:32:31', '2020-10-09 11:33:31'),
(0x51813311c8b545f19bdc6dc27574ea0a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 11:35:34', '2020-10-09 11:35:41'),
(0xef748fc4bb4a48eaa2eac3e71590d151, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x41abb9436358efd99045d6c154763fc3f5f4166f, 0x81bbbc301bce2f943e5cc078e4f5a34157c03e3e, '2020-10-09 11:35:41', '2020-10-09 11:35:43'),
(0x7f565f958fd246f199416801fc2c6d11, 0x0f628a3e8e1d4d659d438f37f3cff3f3, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-09 11:37:11', '2020-10-09 11:38:28'),
(0x7caf12712ad14c78861f18dcd7a0b154, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-09 11:38:32', '2020-10-09 12:31:19'),
(0x4fb3644e057c49dabb6294ecf0a1475c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x55df76ba66ab5de986882c285a7b9d19c5362cf4, '2020-10-09 12:31:19', '2020-10-09 12:47:43'),
(0x70c5bd399d5e47aaa3b0d689ed12f251, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xddede7651fdee65b544419b5e1e67b102e17ab5a, '2020-10-09 12:47:43', '2020-10-09 12:52:48'),
(0x3acc401c05c14895bca345dbe00a1223, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-09 12:52:48', '2020-10-09 13:01:17'),
(0xfe5e5f8768c54ba3bf926512eb6293a5, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x55df76ba66ab5de986882c285a7b9d19c5362cf4, '2020-10-09 13:01:17', '2020-10-09 13:19:13'),
(0xb581195b07cb44e6abbbe3f661cf7cd5, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-09 13:19:13', '2020-10-09 13:19:20'),
(0x65c2ae1197fd4159b688900654c099db, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 13:19:21', '2020-10-09 13:19:33'),
(0xe0eb6bb04be74e7bbebf4219c83346b3, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 13:19:33', '2020-10-09 13:31:38'),
(0x6a5ff94747a14394b11071fa2b8ab05b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-09 13:31:38', '2020-10-09 13:32:38'),
(0xc395ad5bbb464433b68031770dc8dc89, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 13:32:38', '2020-10-09 13:42:08'),
(0xc4789f31fcc046efb4dbb5fca48b743f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-09 13:42:08', '2020-10-09 13:42:09'),
(0xd7f82ffda5cc441fb466dcfe0a1c706c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 13:57:58', '2020-10-09 13:59:23'),
(0xa2600915a91249bb9c5bced040445752, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x17ae0235f7199309dd1e8381b487286626e1ac55, '2020-10-09 13:59:23', '2020-10-09 13:59:23'),
(0xcbb3cd7a30554b3aaf60cd72848072a2, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xc49cb75a0af2b654da9b8a7fcb7f572b8156e040, 0x17ae0235f7199309dd1e8381b487286626e1ac55, '2020-10-09 13:59:23', '2020-10-09 13:59:27'),
(0x4dc10f1d93f84224abf9a9c7bee6ff90, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xebfd184df14e01e4fe8d5e5c24fe1fdcc911034b, 0xd902dbce8fda876632989581704140fd32ae771f, '2020-10-09 13:59:27', '2020-10-09 13:59:27'),
(0x2b9c0bf7363e4583bbe0007d5a503251, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x23f1fe1a871fe6fce8c8ee48c571a361a353368f, 0xdcd228e0439a0d12dfcc2dadafa020a6c1243121, '2020-10-09 13:59:44', '2020-10-09 14:03:30'),
(0x630f6f4cecd54c9f991ae9b9b89622fe, 0x5cc13856d53341e68e5eb87dbd100b2b, 0xc424feb4bb6cf0f398ac1430e2420f825417ec06, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 14:05:10', '2020-10-09 14:05:12'),
(0x1fe7805e35574d26827734bb15b83524, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xc424feb4bb6cf0f398ac1430e2420f825417ec06, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 14:06:01', '2020-10-09 14:06:15'),
(0x3fd1295853c948efbb9849d237906629, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-09 15:27:39', '2020-10-09 15:27:40'),
(0xbf4069ff9e574bd9bf31603dc868627a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x7a3f3c66380fde73a139e1e429e483357d85fbf3, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-09 15:48:00', '2020-10-09 15:48:00'),
(0xdc70bcc155294f6a9d72a5b703976305, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x594f00d85ad4e3c082483a67f59d17c2e874363d, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-09 15:59:50', '2020-10-09 15:59:55'),
(0xea50d254248c4f70836a7134ed254128, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40, 0x6b073c282b690040313d33d30d48d88ac72ba617, '2020-10-09 15:59:55', '2020-10-09 16:00:01'),
(0xa8759c2a08f546bfa6016173e148aec2, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x234a9b311195916ce2aec17c956bbc9fbc54bd89, 0x4af14aa37d964317c7c1cc7aa6a97e43ea16e909, '2020-10-09 16:00:01', '2020-10-09 16:00:09'),
(0xf7472785bc00403f8486189834f2fb31, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x800e007bdcdf6bcdbcf0a14d97181b53491b9676, '2020-10-09 16:00:23', '2020-10-09 16:00:24'),
(0xc523dc35697a47289a8f055ee444fd39, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-09 16:01:28', '2020-10-09 16:01:28'),
(0x9711117c1483497e85901e772cb3397e, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 16:01:54', '2020-10-09 16:01:56'),
(0xf2f31f2709d84d88a9e938a355be4d9d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x071926ee02cdbc40017e0aef105cfd9ed441e145, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 16:01:56', '2020-10-09 16:01:57'),
(0x30fbd9f4cdd34267a6d841c24ef5b9c8, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 16:01:57', '2020-10-09 16:01:59'),
(0x8c7f6aa84a3f42dab64ef6a820d96cd0, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 16:02:00', '2020-10-09 16:02:21'),
(0xbc25705e3159450e9e63e3eb29869c75, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x739b09597a7a3ff5aad2af89822a3d779a017de7, '2020-10-09 16:02:21', '2020-10-09 16:02:22'),
(0xb9ae2bde4b144effb792c41b2637b97b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x42ea9a5df705d7a56e282184ae8a2db7c5268850, 0x6938c5a389924afa78a99feb2c66b06fb38e01f6, '2020-10-09 16:02:40', '2020-10-09 16:02:43'),
(0x89418576b5bc44009bb75d8eddf2e2c2, 0x0f628a3e8e1d4d659d438f37f3cff3f3, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 16:04:28', '2020-10-09 16:04:36'),
(0xdfc0683e7ae441968216d8bc6b095f4d, 0x81fee9c292ee41249d33dc501d805e66, 0x282750109dcd4efc506d593a39aab8be795b0d78, 0x9de93338bbc7f9946ddb32e77c3d86ff031032b1, '2020-10-09 16:07:01', '2020-10-09 16:07:02'),
(0x4f69b42459b6451f86db32a9dc46b02e, 0x030b4cb4de834d58a7079e4cf0fcb444, 0xd164d17979e3001e5f4d44a81cbbff740b91321b, 0x9303b20bd0d18e210a3afa734994a21ac590192e, '2020-10-09 16:07:02', '2020-10-09 16:07:10'),
(0x8a610c91db394552a81515e80d9ec3c5, 0x34b7e981d1e3472493638f894497d471, 0x282750109dcd4efc506d593a39aab8be795b0d78, 0xf90905a5a596c7e61ccf4398d40a07135503a74d, '2020-10-09 16:07:14', '2020-10-09 16:07:18'),
(0x099f9f8ebb874ac3944adb41e51c9aca, 0x030b4cb4de834d58a7079e4cf0fcb444, 0xd164d17979e3001e5f4d44a81cbbff740b91321b, 0xeed59ec2be6b5076c31bdaf50e511ae15753ed88, '2020-10-09 16:07:18', '2020-10-09 16:07:24'),
(0xe95851ff986745a1a4303f5503457909, 0x48ccfbb6fe2a4fc68a8f35eecdec20e8, 0x7798c965b81b5ec22b4f2a7d1da068f8ed71e722, 0xf90905a5a596c7e61ccf4398d40a07135503a74d, '2020-10-09 16:07:34', '2020-10-09 16:07:37'),
(0xf49f46a3029b4a74bc0688f3ccbea112, 0x48ccfbb6fe2a4fc68a8f35eecdec20e8, 0x2d08a06a1301d87b2aa2f2c185a6774d46fa376b, 0xeed59ec2be6b5076c31bdaf50e511ae15753ed88, '2020-10-09 16:07:37', '2020-10-09 16:08:08'),
(0x353b0fc031294d25a1bccbf62a9da53c, 0x48ccfbb6fe2a4fc68a8f35eecdec20e8, 0x7798c965b81b5ec22b4f2a7d1da068f8ed71e722, 0xeed59ec2be6b5076c31bdaf50e511ae15753ed88, '2020-10-09 16:08:08', '2020-10-09 16:08:09'),
(0xe5e36706288b49b9b3f6506582ebe53e, 0x48ccfbb6fe2a4fc68a8f35eecdec20e8, 0x7798c965b81b5ec22b4f2a7d1da068f8ed71e722, 0xc51e4bf89a42f64f9a67322681d4ae0910a03b88, '2020-10-09 16:08:09', '2020-10-09 16:08:10'),
(0x31db5c716098486d8c1a519b9d286edc, 0x48ccfbb6fe2a4fc68a8f35eecdec20e8, 0x7798c965b81b5ec22b4f2a7d1da068f8ed71e722, 0xc51e4bf89a42f64f9a67322681d4ae0910a03b88, '2020-10-09 16:08:16', '2020-10-09 16:08:21'),
(0xf089d375972040e88fab9229b519f155, 0x857585919ded4474889fa5f47c6cf833, 0x7798c965b81b5ec22b4f2a7d1da068f8ed71e722, 0xc51e4bf89a42f64f9a67322681d4ae0910a03b88, '2020-10-09 16:08:23', '2020-10-09 16:08:24'),
(0x73bee35c51274f31a6e07dd87dff24df, 0x45be7e26b6b349ac874c0c448dda9a48, 0x08a7379dd5aab2abe758a08c2e3cace47fb2d125, 0x2ae5659dd396946b91853fae6631e185630c174d, '2020-10-09 16:17:16', '2020-10-09 16:17:16'),
(0x6e4669bcc4ae4360bdf2c7402e73553c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 16:17:46', '2020-10-09 16:49:16'),
(0x2338a5014c6e4b24854a963da0fbfc28, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-09 16:49:16', '2020-10-09 16:49:16'),
(0x89acc82290184dc5a5b6aa40a2a483d6, 0x3c2a5e122bf54ce8a5931ca4dc7f998f, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 16:50:25', '2020-10-09 16:51:00'),
(0xbc34e2a4c5af439ea0d8fa2ed29af410, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 16:51:03', '2020-10-09 16:54:14'),
(0x25c89dc6149e4a0cb2fe15b1e6ef2631, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-09 16:54:14', '2020-10-09 17:04:05'),
(0x53c1272c53584c32b331d57230715b43, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4af14aa37d964317c7c1cc7aa6a97e43ea16e909, '2020-10-09 17:04:05', '2020-10-09 17:04:05'),
(0x66f8018e504a4adca1b976fe74077869, 0x857585919ded4474889fa5f47c6cf833, 0x234a9b311195916ce2aec17c956bbc9fbc54bd89, 0x4af14aa37d964317c7c1cc7aa6a97e43ea16e909, '2020-10-09 17:04:05', '2020-10-09 17:32:39'),
(0x9422e1445c0d40a19e5e0bb851e6b2de, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 17:35:02', '2020-10-09 17:35:13'),
(0xd46d80d2f4704180b52ab73d9611135a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 17:35:14', '2020-10-09 17:35:15'),
(0x8fcff620760f437a8db753b21b7d1bb9, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xde1aa439e757c55e63e063f3e4c408811120eafb, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 17:35:16', '2020-10-09 17:35:20'),
(0xa894a959b5b8434588a819cfaf27d3d0, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8f1831e6d4ff6183bd3365aec4a88924c7ae6626, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 17:35:20', '2020-10-09 17:35:20'),
(0x4693248e4d414825800d72c43defc1e2, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 17:35:20', '2020-10-09 17:35:45'),
(0x2afd041b94544971b1db64caed62f553, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x416c44a464ab9ee694f9362ddd336a304f42aa9e, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 17:35:45', '2020-10-09 17:35:48'),
(0xa50412468c9842c0bc7c23f4f641c23b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8f1831e6d4ff6183bd3365aec4a88924c7ae6626, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 17:35:48', '2020-10-09 17:35:49'),
(0xec52efd76d0f4e568e21611942110531, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 17:35:49', '2020-10-09 17:36:30'),
(0xefd15410a8b74e20a834a0aa33a258ea, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xde1aa439e757c55e63e063f3e4c408811120eafb, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 17:36:30', '2020-10-09 17:36:34'),
(0x2a20de944e884397bd4db2760a8c7bb1, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x10c8f782bf75470cd4ba0d22d3811e29c1bb4bbd, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 17:36:34', '2020-10-09 17:36:41'),
(0x19190b9abee04523b28db50f01f21176, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 17:36:41', '2020-10-09 17:36:42'),
(0xebd83a6e55d1412ba4014072cca5cb4d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 17:36:42', '2020-10-09 17:36:46'),
(0x1c65d60093a046f0983ed8486e5a09a8, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x10c8f782bf75470cd4ba0d22d3811e29c1bb4bbd, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 17:36:46', '2020-10-09 17:37:03'),
(0xa5dd8c9173d1402ea16f841e7ee7b053, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8ee1f86e3a97f62036b4d860849ff1f30bc662f1, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 17:37:03', '2020-10-09 17:37:12'),
(0xabeab3fbcfe6468395a249f78fcd4145, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xf779ed6b28cd4a2e5f2875b8df190696cbf31ef0, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 17:37:12', '2020-10-09 17:37:14'),
(0xcce0ed668d5840f7848a8d61206dc867, 0x75b7e61c300748999e49595634c9bbfd, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 17:37:14', '2020-10-09 17:38:16'),
(0x2398c613bbaa4bc4b5a97d78ba368371, 0x857585919ded4474889fa5f47c6cf833, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 18:24:51', '2020-10-09 18:24:51'),
(0xa42f25cc350c46f489d9c624ae73406a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-09 18:25:03', '2020-10-09 18:25:08'),
(0xc1f2f875516447089a279e45ed15ef7c, 0x857585919ded4474889fa5f47c6cf833, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 18:25:09', '2020-10-09 18:25:14'),
(0x6d087e49eb334b58af30ba6ef07da352, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 18:27:53', '2020-10-09 19:13:04'),
(0x95f684d18ef94e8da8e30d7b28e5a57a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-09 19:13:04', '2020-10-09 19:21:25'),
(0x1a6a227bb94f4b06a0dd0559b41da798, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 19:21:25', '2020-10-09 19:23:28'),
(0xd7d4a4d85b954aa8a8be69b0e1b26eb5, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xc424feb4bb6cf0f398ac1430e2420f825417ec06, 0x20d1de5243229f17f301cf310d1a2f8cdb21a5b1, '2020-10-09 19:23:28', '2020-10-09 19:23:32'),
(0xc66500184d954a96a3a3e07d10d482d1, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0x138eb583ebfb443985c0866725b58f8dbfb607d6, 0xdaeb2e389c34e0f1e4a78ce8558241ead7cd2d05, '2020-10-09 19:23:32', '2020-10-09 19:23:38'),
(0x6e439716033142178cbb45d3cb0a3aee, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xbef98909510f401cc30b550a790b2fc4b5c6e351, 0x5f210081fee729ca1c28154c6d4cdb1f8eb4bb85, '2020-10-09 19:23:38', '2020-10-09 19:23:53'),
(0x5bfc56a4f152481b8ade7663c2efbb9d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x6ee75bcca56af96f316746dfc6c7f73b40ca3c1b, 0x1ac81b22cba5be41cc6fb5c4a807b47a12968259, '2020-10-09 20:48:16', '2020-10-09 20:48:16'),
(0x488fc0d2cc594e958849ca39efc80a81, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x50ff8d618689e132e35b05254a0a05177c2dc451, 0x31cbd8b567af4b77be5bca064f1f84f96a2233bb, '2020-10-09 20:48:29', '2020-10-09 21:12:03'),
(0x271bb28f58474f5d91743b93c1674bcc, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-09 21:12:06', '2020-10-09 21:12:10'),
(0xd10ec5c8a99b41a6a42a73569e1d88df, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-09 21:12:10', '2020-10-09 21:12:20'),
(0x4b8c1a59728f436789bd2e9cd4a866f4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 08:41:14', '2020-10-10 08:41:16'),
(0xc1bac5738c6846969dc66211fda52b15, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 08:41:17', '2020-10-10 08:41:28'),
(0x5f3ccfb44dbb4ad3b0d7033775d1bfa4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 08:41:28', '2020-10-10 08:41:32'),
(0xb1f969adf24045eea1d2374860af9afa, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-10 08:41:32', '2020-10-10 08:41:32'),
(0x8d43c316d7f14abe9e7962bd8ac6da63, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x50ff8d618689e132e35b05254a0a05177c2dc451, 0x31cbd8b567af4b77be5bca064f1f84f96a2233bb, '2020-10-10 08:41:34', '2020-10-10 08:41:38'),
(0xf7b5bdab88514f498013fac21a515443, 0xb307f9dd235145df9c750f7ba6284e16, 0x234a9b311195916ce2aec17c956bbc9fbc54bd89, 0x4af14aa37d964317c7c1cc7aa6a97e43ea16e909, '2020-10-10 08:41:38', '2020-10-10 08:41:45'),
(0xb050bd4a9a144fa0a6bb2be2911f4bcd, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 08:43:09', '2020-10-10 08:59:48'),
(0xc951b6a58b384df1a7688370fac0a9b5, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 08:59:48', '2020-10-10 09:17:08'),
(0x6fecaadb4c0d44ba86d30ac3d5a3ccb4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x5bf71dfac95341ed0114990c5f2d896054a9caa1, '2020-10-10 09:17:08', '2020-10-10 09:17:08'),
(0x1210df8be81b4758a84c10da19c295dc, 0x0f628a3e8e1d4d659d438f37f3cff3f3, 0x1989e3dba454827b9f1939a5a411cd65e240de27, 0x846f71a6255ae136ca2f641ff62e7aa130ddf685, '2020-10-10 09:17:13', '2020-10-10 09:54:37'),
(0x0e7287acd5224331b04ae0cebe54573a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 10:18:14', '2020-10-10 10:18:18'),
(0x2eb5673a776e4c28a78ad1709d4578a0, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x104dea5fd32786d8fe97c2db41d9e1ee8adb33a3, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 10:18:19', '2020-10-10 10:18:20'),
(0x3ca16ba306294a0482b3d6b080dc0bee, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xc3fcb411004cfe2b4b2ace7d421d03bc52ba0cfe, 0xb85e80f6cff795e3934b9d0029ce7a6d157798d6, '2020-10-10 10:18:20', '2020-10-10 10:18:31'),
(0x93ede8ef60774ba090467976417575f9, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xc3fcb411004cfe2b4b2ace7d421d03bc52ba0cfe, 0x67e98a1915705659c7b60b19945eb12792ccae85, '2020-10-10 10:18:31', '2020-10-10 10:18:35'),
(0xdb5a133f779d4f4286d0c2eeadb4fb67, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x6f75e93fb5c4eaa96b70aff6fb07520dd460a4d4, 0x67e98a1915705659c7b60b19945eb12792ccae85, '2020-10-10 10:18:35', '2020-10-10 10:18:35'),
(0x803808351fc743ebb1f2edab14f515cf, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-10 10:18:45', '2020-10-10 10:18:48'),
(0x5926920947d34174a6ac2f3dc59914fd, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-10 10:18:48', '2020-10-10 10:18:51'),
(0x4a5f6b27b47248f1991b25ceacf37682, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 10:18:51', '2020-10-10 10:18:58'),
(0x2fa6adafd301447eb0e56d0124dff872, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 10:18:58', '2020-10-10 10:19:15'),
(0xec63dc6fe8d34bf0bdf7173c5c9e940a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 10:19:16', '2020-10-10 10:19:22'),
(0xdd8cf44539424165a01d161484cad7ff, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 10:19:22', '2020-10-10 10:19:47'),
(0xf1360b5bb69b4ad79aba92595fe12786, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 10:20:39', '2020-10-10 10:20:59'),
(0xbe03b3f274d147daabe5fae2a66140ab, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 10:23:09', '2020-10-10 10:23:23'),
(0xc22dee3c940f435fb738d36c283ad9ea, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 10:23:24', '2020-10-10 11:08:05'),
(0x1c3575ef89d94fafa1a2126beb111def, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 11:08:05', '2020-10-10 11:15:55'),
(0x810b22b4c4514c5e8ef6d9cbfed70c2d, 0x75b7e61c300748999e49595634c9bbfd, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 11:15:55', '2020-10-10 11:25:52'),
(0xc9c8ef427ed64908936d304a345d823f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 12:27:23', '2020-10-10 12:30:11'),
(0xc78a4e562f8b4874bdd98f03bf574f99, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xec87c708e417a7ab497bba725861cc2c4fcd174d, '2020-10-10 12:30:11', '2020-10-10 12:30:11'),
(0x35c5b20b04c74332b308f386659c918c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x74e85709b78f413c2a0ea7a12fe843dbf4c51b59, 0xec87c708e417a7ab497bba725861cc2c4fcd174d, '2020-10-10 12:30:11', '2020-10-10 12:30:17'),
(0xb616489fef544da791fed55c84584e35, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb48215b0f71090c0ffecde4d6242b90f636b2be1, 0xf72002a607144f18a043412804396baf169afd97, '2020-10-10 12:30:17', '2020-10-10 12:30:17'),
(0x64c4723495d64217bc40a2d3568f975b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 12:31:24', '2020-10-10 12:37:02'),
(0xe3681ebf564e45dbba3e62ad5ae5ef30, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 12:37:02', '2020-10-10 12:37:47'),
(0x67a9cb75b0f44a7ebff8a3ccc2e69721, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 12:37:47', '2020-10-10 12:44:20'),
(0x30d7c550ae0541868e7bf3f7bf612707, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 12:44:22', '2020-10-10 13:04:46'),
(0x060d03ecd5b44ac8bc1f6f0977610e40, 0x75b7e61c300748999e49595634c9bbfd, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 13:04:46', '2020-10-10 13:05:23'),
(0x55456cdad40042d08b9b45689363ecfe, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 13:21:12', '2020-10-10 13:21:32'),
(0x6ecc2141d52248b8b96fe9f9bd4d20cb, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8d816e6173325b0048617024b12dfcd725d8ba68, 0xc8f6ea861693f42d7a57c556056d8334c11bb330, '2020-10-10 13:21:41', '2020-10-10 13:23:21'),
(0xaf547827a6df4aa0ae76d210dfa33d91, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x45fec29e2eac112b0af5a66b411c8f9219640e97, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 13:23:21', '2020-10-10 13:24:20'),
(0xa01af15db107449ab82baf34dda1775c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 13:24:20', '2020-10-10 13:28:41'),
(0xe28be7117a924463bfb8ecab1a9a1a38, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8d816e6173325b0048617024b12dfcd725d8ba68, 0xc8f6ea861693f42d7a57c556056d8334c11bb330, '2020-10-10 13:28:42', '2020-10-10 13:30:44');
INSERT INTO `WebInfo` (`Guid`, `WindowGuid`, `UrlHash`, `CaptionHash`, `Started`, `Stopped`) VALUES
(0x83695a2443fa4b498ec92539dc6344ba, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb12f28465a8c097d6a6a1bfa36c10f3543106b02, 0xc8f6ea861693f42d7a57c556056d8334c11bb330, '2020-10-10 13:30:44', '2020-10-10 13:30:48'),
(0x617193bd32c14e07b8529959b7493d21, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xc8f6ea861693f42d7a57c556056d8334c11bb330, '2020-10-10 13:30:48', '2020-10-10 13:30:51'),
(0xb9bb69dd6ebb4f93bab625d72010974a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 13:30:51', '2020-10-10 13:30:52'),
(0xf05fe7136e544a6e994ce3316a35fddf, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 13:30:52', '2020-10-10 13:31:01'),
(0x1db6280a0bca430688d88ad4c14fcaaf, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 13:31:01', '2020-10-10 13:35:19'),
(0xb4d7b345d3854e89969a8b19065965ce, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-10 13:35:19', '2020-10-10 13:35:26'),
(0x5ee2f23f05bf475fb277d5da442ce097, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-10 13:35:48', '2020-10-10 13:38:19'),
(0x0ad81c2975704b2cb230b84492be094d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 13:38:19', '2020-10-10 13:59:18'),
(0x98900f359deb4f049b42d4dabca9cace, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 13:59:18', '2020-10-10 14:04:24'),
(0xc28b2ae42da64f0ca5401b1123b8bd53, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-10 14:04:24', '2020-10-10 14:08:51'),
(0xfca38b0a20ef45d4b31fe0da5bc1fc8f, 0x75b7e61c300748999e49595634c9bbfd, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-10 14:08:51', '2020-10-10 14:08:54'),
(0xe78c98c482774ab0b6074f6983491cec, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 15:05:19', '2020-10-10 15:05:27'),
(0xcc08f2040fe14c9e9d9b7db2fd44362d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 15:05:28', '2020-10-10 15:05:39'),
(0xf1e703d53e2f4add95e029ee86edbc0c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 15:05:41', '2020-10-10 15:05:51'),
(0xe429c97000144035b05e5332b6d4e077, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 15:05:51', '2020-10-10 15:05:57'),
(0x7181609160754d8d897994e910bdbaf6, 0x75b7e61c300748999e49595634c9bbfd, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 15:05:58', '2020-10-10 15:35:57'),
(0x236ca004450d44fc91cbcea6675508eb, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-10 16:33:57', '2020-10-10 16:34:13'),
(0x90f694f122604b71a2b5d34a50999981, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 16:34:13', '2020-10-10 16:36:11'),
(0x76da6744276e447b88166511b9c60e91, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 16:36:11', '2020-10-10 16:49:10'),
(0xf9288c6e29bd48278b0db7dfe94d2e3c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 16:49:10', '2020-10-10 16:51:43'),
(0xe48f32d6540b4b7f94577f8d618e4cf6, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 16:51:43', '2020-10-10 16:54:49'),
(0xfc10c29c1d8a47928cd96ad2467274b3, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-10 16:54:49', '2020-10-10 16:54:53'),
(0xb61d327e50cc403cb98671a12c554067, 0xa5632aa12dbe4b97a2e02232dc92b00a, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 16:54:53', '2020-10-10 17:03:51'),
(0xc2a32e42c60645b2b7a18e9bea516d02, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xbef98909510f401cc30b550a790b2fc4b5c6e351, 0x5f210081fee729ca1c28154c6d4cdb1f8eb4bb85, '2020-10-10 17:03:51', '2020-10-10 17:03:58'),
(0xae55521c027b4f68a7cc65ee8ad03835, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x1989e3dba454827b9f1939a5a411cd65e240de27, 0x846f71a6255ae136ca2f641ff62e7aa130ddf685, '2020-10-10 17:03:59', '2020-10-10 17:05:03'),
(0x375615d526db4c2db3e3ec72ca5f69a8, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x1989e3dba454827b9f1939a5a411cd65e240de27, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-10 17:05:03', '2020-10-10 17:05:03'),
(0xf4bffd1c5d6442d5a63b9d965ed1e769, 0x753ca8610e5548e885dc4b714b25a973, 0xee102f90ef2dacae66b09105b691ee02f1683fc7, 0xf90905a5a596c7e61ccf4398d40a07135503a74d, '2020-10-10 17:20:33', '2020-10-10 17:20:35'),
(0x20db63afd9d34d3cbaca637dd2795527, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xee102f90ef2dacae66b09105b691ee02f1683fc7, 0xce6b8fa4c419acca3d0138c7e160ac1b0aa1f972, '2020-10-10 17:20:35', '2020-10-10 20:49:32'),
(0x56e48e32c16b4e0b807ffd7b8b0e751b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 20:49:50', '2020-10-10 20:50:12'),
(0x2a89ae5cf8b845dda0a379cb9d1a1767, 0x3c2a5e122bf54ce8a5931ca4dc7f998f, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-10 20:50:13', '2020-10-10 20:50:18'),
(0x8497eab4c803476096907ac3873255bc, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 17:12:24', '2020-10-11 17:12:35'),
(0x1faa9e8572914909a24cddd0a2e804f4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:12:35', '2020-10-11 17:12:46'),
(0x7ae340b892634f28ab42d835faa12322, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x764bf1528b0b12bfe07ef8331c37a6261f6829ab, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:12:46', '2020-10-11 17:12:46'),
(0x8490fd90f8514aa2a702f47defad9327, 0xb5c9ab9aec454e9ea3b3fac5a9dac0a0, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:12:46', '2020-10-11 17:12:49'),
(0x03736bf111db479393509dc397d0c3c3, 0xb5c9ab9aec454e9ea3b3fac5a9dac0a0, 0xbc65cc84eca78f31b502dc3e82b16ead3107aed7, 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac, '2020-10-11 17:12:50', '2020-10-11 17:12:53'),
(0x8c174dc44f264c10b23bdc8f26c6a15b, 0xb5c9ab9aec454e9ea3b3fac5a9dac0a0, 0x576996c0524aeee3d5d15850561d1f3308a65488, 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac, '2020-10-11 17:12:53', '2020-10-11 17:12:55'),
(0x10a8e6538190408ab52c305e60e00189, 0xb5c9ab9aec454e9ea3b3fac5a9dac0a0, 0x576996c0524aeee3d5d15850561d1f3308a65488, 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac, '2020-10-11 17:12:57', '2020-10-11 17:13:01'),
(0xdece1bb627694ae8a14da16a03030cd9, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xbc65cc84eca78f31b502dc3e82b16ead3107aed7, 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac, '2020-10-11 17:13:01', '2020-10-11 17:13:02'),
(0x90acef9ce0534b1a9d70fb0be7c76f91, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:13:05', '2020-10-11 17:13:11'),
(0xcf5167c27007409987959e33fab046dd, 0x14fbefd9a24e4defa0c1727de0df4ffe, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:13:12', '2020-10-11 17:13:16'),
(0x038b50fac451460ab609f46fde800082, 0x14fbefd9a24e4defa0c1727de0df4ffe, 0xbc65cc84eca78f31b502dc3e82b16ead3107aed7, 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3, '2020-10-11 17:13:19', '2020-10-11 17:13:21'),
(0x1ce721ce61a1445ea7e566a84cc06058, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x08a914cde05039694ef0194d9ee79ff9a79dde33, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:13:25', '2020-10-11 17:13:26'),
(0x02f403ddbb494efb90c5503f2edeed28, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x468af5d11984bcf361c0047696b35ed0f0d2cd3e, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:13:26', '2020-10-11 17:13:26'),
(0xb50bc3adec4e403aa5b098df20cd0ec9, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xf88ae1f31455f02e867f9efcfa730d7b1856b197, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:13:26', '2020-10-11 17:13:27'),
(0xc20d84ea3d614fc4b065b5b19943cf5a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:13:39', '2020-10-11 17:13:48'),
(0xfb1c8903aa54413d81baff462c06430f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 17:13:48', '2020-10-11 17:17:58'),
(0xa12d8e675c8649c790c86387924c9d59, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:17:58', '2020-10-11 17:18:06'),
(0xe7f52722bfd74a5a84d36554939d55e7, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 17:18:06', '2020-10-11 17:55:58'),
(0x0308cc43275b478b828345e7293c3240, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xe5a207dfc32e490035e3aee87d1000068d879bfc, '2020-10-11 17:55:58', '2020-10-11 17:55:59'),
(0x7b2d26e4ceb94992948c3682931de697, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 17:56:01', '2020-10-11 17:56:03'),
(0x77e149f0541e4117a2a21d3566d1d120, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x800e007bdcdf6bcdbcf0a14d97181b53491b9676, '2020-10-11 17:56:03', '2020-10-11 17:56:03'),
(0xca3cb105aeba4ad6a3ca28f1cb7b883e, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x22b20a306d2e726aa9752c154bd69decb2ee27ec, 0xf7d7cd95ce2b73a93a70f501ab760ce4ed40242a, '2020-10-11 17:56:48', '2020-10-11 17:56:52'),
(0xaf32b3387aa848fa91546889dff383fa, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x044747b524abb3b35de71bb14b259805ce061316, 0x204f2ba6e36bc6bd81fb9737c1d9d3d6ddbcb4a0, '2020-10-11 17:57:25', '2020-10-11 17:57:26'),
(0x786eaf10f7de48a1a6b5f9f6f89a0230, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x013a27cce3a4d382cc92b3beb825824442c1667c, 0x1ac81b22cba5be41cc6fb5c4a807b47a12968259, '2020-10-11 17:57:34', '2020-10-11 17:57:34'),
(0x28c6c10d7956457f9deab43001972746, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x1989e3dba454827b9f1939a5a411cd65e240de27, 0x846f71a6255ae136ca2f641ff62e7aa130ddf685, '2020-10-11 17:58:32', '2020-10-11 17:58:50'),
(0xfe40b35f1b8142f69075af9ae9698841, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 17:58:52', '2020-10-11 17:59:04'),
(0xf9c3d0b4a2be43c18d4becc60301b66a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf7d7cd95ce2b73a93a70f501ab760ce4ed40242a, '2020-10-11 17:59:04', '2020-10-11 17:59:04'),
(0xf7899bd3000a4c7883414a68672263a0, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x21e72c0b7d2c5baad0c22b897e94b15236393e35, 0x9a742d8857c5031f5165ede9ff6347372d98fd69, '2020-10-11 17:59:16', '2020-10-11 17:59:18'),
(0x703a6135cdd24e4e96ddece329f67afb, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x53edff428ffefe429722e3bcb9cfa464c29fd232, 0xc193036cb48b8e2b79de9637dec5951a780ceb32, '2020-10-11 17:59:35', '2020-10-11 17:59:36'),
(0x66234e512d964d4989a2d2c78a4199e7, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x9f409354152cad7b5a4f799fe4714eb15ab8b0dd, 0x2d68456c4e7b35b44bc0edc0548c45313c6469ce, '2020-10-11 18:00:23', '2020-10-11 18:00:23'),
(0xc7e5de0999a843b8b43b1199bde8aa12, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x905bd96c82d1ab8cc75bf6e37b80d95d894733b9, 0x8756d53935cc3db2e38e381d0a199cd9095f6656, '2020-10-11 18:01:08', '2020-10-11 18:01:08'),
(0xb64b0978dd774a258d6778aad75ac6e6, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x249ad6913e5a863da217e37ae332117037aaf69c, 0x5ae18a951a24f2172e8c0a6f778d4e13a11ebac9, '2020-10-11 18:02:42', '2020-10-11 18:02:42'),
(0x93346443890643b7a600e0fcc498e52f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xdcaa00eb10cdadaee1edc0c1e23510576cfa7c49, 0xf2a9ddd3950d3e36ee515c6d925b8feef52d62f7, '2020-10-11 18:03:40', '2020-10-11 18:03:40'),
(0x49e0b2e73e7249df9c7bc172776710be, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x7a3f3c66380fde73a139e1e429e483357d85fbf3, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-11 18:04:32', '2020-10-11 18:04:33'),
(0x72377142f46341d1bed8e8332f920b1f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 18:05:33', '2020-10-11 18:06:11'),
(0x20325b1de38f47ea8c514edf2137d3ca, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6938c5a389924afa78a99feb2c66b06fb38e01f6, '2020-10-11 18:06:11', '2020-10-11 18:06:12'),
(0x883ac2f5524546e780de4f8326fd211a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x42ea9a5df705d7a56e282184ae8a2db7c5268850, 0x6938c5a389924afa78a99feb2c66b06fb38e01f6, '2020-10-11 18:07:21', '2020-10-11 18:07:23'),
(0x558605e92cfb43319cce45a3829bb67e, 0x9cd0a78a9cae4e0981892a92d40c7acb, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 18:13:34', '2020-10-11 18:15:52'),
(0xc67e8737453146fe86788a70bdb915e7, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 18:15:55', '2020-10-11 18:18:07'),
(0xc6dfa2d1cfd94e66a14382ae0555c5da, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-11 18:18:07', '2020-10-11 18:18:08'),
(0x54898dabda584a4594a2a9c697c6ccbc, 0x6e34d0b4d2e14599a48bb9eab55aeb35, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 18:18:26', '2020-10-11 18:30:06'),
(0x6571551518f84a41b7645e5f132ac753, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 18:30:17', '2020-10-11 18:44:45'),
(0x5860328c26534e01b5497a8319c7ecd4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 18:44:46', '2020-10-11 19:04:50'),
(0x90253edce79742ae82512910e15e56df, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 19:04:50', '2020-10-11 19:04:58'),
(0x740070fc3d5f40e0984a91920dc73047, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xab94191f0b5dbcd77397abe970b66c7eb9d430fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 19:04:58', '2020-10-11 19:04:58'),
(0x8b800d953a3e49c6a8a7916be8cc5f7a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 19:04:58', '2020-10-11 19:05:04'),
(0xd4a501cb39dd47a8b9975d5112598ca3, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 19:05:05', '2020-10-11 19:05:14'),
(0x1f5a36005f6745a1946d927aaa51e4f2, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 19:05:14', '2020-10-11 19:27:45'),
(0xedd0b57f4d274644b10deed6fddc0c99, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6938c5a389924afa78a99feb2c66b06fb38e01f6, '2020-10-11 19:27:45', '2020-10-11 19:27:47'),
(0x02ce7c7654014805943c1bf893bdbbed, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xc6b9e7fedee5eecb0dfd428680fc073cfcd7290d, 0x1c3031b50936ddea1625624eea3cf46536e4c6ff, '2020-10-11 20:18:07', '2020-10-11 20:18:07'),
(0x3721ea01108f4918b86a0faf07eaadf6, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x14312524623b62126f74d9af80dfcfa3e15cc231, 0x2cfa032f5bd0cb44b3c55895cfa2162f3554c487, '2020-10-11 20:21:29', '2020-10-11 20:21:30'),
(0x7c692c49298a46bc9554a4e70c8fe50d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xd9bba836440b69b4fec6ac77c532270c28604c38, 0x89229b7604786ba9f8acc57ef634a28d9f9fb9a0, '2020-10-11 20:25:35', '2020-10-11 20:25:36'),
(0xde5cc8af7bf7496f87d9e9a5e52c5043, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x18b8405e9eba7c3d3e0268c2ea093990f37a361f, 0x809d4e46e51cd2ed44fc65263e1f7a219173b12a, '2020-10-11 20:26:28', '2020-10-11 20:26:29'),
(0x3b59bcde679b4bdfba0cf99fc0355a8c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8a54f8fc23b9109e47cd9e2e1d4647f5b6edad09, 0x9a742d8857c5031f5165ede9ff6347372d98fd69, '2020-10-11 20:31:21', '2020-10-11 20:31:21'),
(0x6863d9b3fc9844e181e8ca29f95c5138, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x496337d6a0cd667078633e1a000ab2d53f60aab7, 0x9a742d8857c5031f5165ede9ff6347372d98fd69, '2020-10-11 20:32:52', '2020-10-11 20:32:53'),
(0x6c5dffe3a3a041d1975c92748ea5bbec, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-11 20:38:54', '2020-10-11 20:39:00'),
(0x871e80a179984a31b3a0ee18de0cb593, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x5f30d6fc00979ada03558709eedb53a56866a60a, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-11 20:39:00', '2020-10-11 20:39:03'),
(0x52ad998715604496aeede7d931057218, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-11 20:39:03', '2020-10-11 20:39:37'),
(0x9e6b1dbdbc984d80bbb2aa60fc55d27c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-11 20:39:39', '2020-10-11 20:39:44'),
(0x4a76de15fcba4edb8ff5a68cfea08f5d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-11 20:39:45', '2020-10-11 20:39:50'),
(0x0dc84fe595554f24a07e581c5dc8ab50, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-11 20:39:51', '2020-10-11 20:40:16'),
(0xca77fac16cb5455dbfa6ddee6d01aa60, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x15a9234a7e832165a4484ff51a9b13da5001799e, 0xdd3b939901c4b80540a6a9e9cfd45c4071ea6a40, '2020-10-11 20:40:17', '2020-10-11 20:40:44'),
(0xb299de3cd78b45d08262aabeff8c456f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x5f30d6fc00979ada03558709eedb53a56866a60a, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-11 20:40:44', '2020-10-11 20:40:48'),
(0xc6bb1febfb684b14ab0ba155167e6e60, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb6c50d1714dc9f8a59df48da37699b3ba2087048, 0xb2f186cf6b65c8a585176207b0ddcab904836f5c, '2020-10-11 20:52:42', '2020-10-11 20:52:42'),
(0x7e331e2efc26472c900ef47844b19b4d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x0ea21a25fc90b390de4928e918604fc847ccc4d2, 0x094c5683453d489dfa48b4c38c5adc0b1333d63f, '2020-10-11 20:53:40', '2020-10-11 20:53:40'),
(0x8210675c87ff43b9aae5a445b5944ac5, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:12:08', '2020-10-11 21:13:29'),
(0x31ab6b850dcb4d2892620f66d2a8b640, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x9f4f8d5a5f97d4104b023f9715a3d32ac0ef7360, '2020-10-11 21:13:29', '2020-10-11 21:13:30'),
(0x84d9942759e749c1988863a42dbb94d8, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x904fee03fb50aa099e66ab2577c82e6ef76e4f5d, 0x9f4f8d5a5f97d4104b023f9715a3d32ac0ef7360, '2020-10-11 21:13:30', '2020-10-11 21:13:37'),
(0xb75bef52be4f4d8786298495daddbf95, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xac843e4443f9a0aeba173a85e83b1b1e6efcdc17, 0xcae3d58f4d33546921d2bcc4338944ee1b8c5609, '2020-10-11 21:13:37', '2020-10-11 21:13:38'),
(0xedf0f9ec36a84362aa7a9979c9eea2b4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:13:44', '2020-10-11 21:14:00'),
(0xf52a36eb45fc400c9880c4f54b343c4a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x800e007bdcdf6bcdbcf0a14d97181b53491b9676, '2020-10-11 21:14:00', '2020-10-11 21:14:01'),
(0x8c92f8a2453340008fb87328f7b1c5b2, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:15:48', '2020-10-11 21:16:13'),
(0x045871a63e5447479253c1bee4013a51, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x5edc4c41a5bf348806bbf840163f2836674326f2, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:16:14', '2020-10-11 21:16:14'),
(0x9a0f350213ba49b9892013f1679e4548, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:16:14', '2020-10-11 21:16:18'),
(0xd198deb447964604b0097a1b68cf0b02, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:16:35', '2020-10-11 21:16:38'),
(0x33771fe690394a8c9c769d141ca4ab2c, 0x0e2c28222e6547aabe4253acbda4ca17, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:16:53', '2020-10-11 21:16:53'),
(0xbe1dea9db94048d4a016c7b4633ad5da, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x9da7f482c51d870378c4761406b009123ab577e8, 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3, '2020-10-11 21:17:18', '2020-10-11 21:17:21'),
(0x2ed66726107a4c859e093f7bdc62e277, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:17:25', '2020-10-11 21:17:33'),
(0xb828b4534cad40feb4b76c04f199734d, 0xb822a076fd7541cda3d6ced62c4743b4, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:17:34', '2020-10-11 21:17:36'),
(0xfa30a5985ffa43059483bcdb64ff3390, 0x75b7e61c300748999e49595634c9bbfd, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:17:56', '2020-10-11 21:17:58'),
(0x6c66adef98cd40ac8d5c950d84f78cf3, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:18:49', '2020-10-11 21:18:59'),
(0x2c578a13d3b9423c9eeb95a9c29ec197, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-11 21:18:59', '2020-10-11 21:18:59'),
(0x962c8d5e1b1a425c902e585bff4635f7, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:26:26', '2020-10-11 21:29:31'),
(0x9ba1e6d610d04216b1fe3f8d49a92a1c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-11 21:29:33', '2020-10-11 21:30:42'),
(0x60c96d8de4944e16a7c3366516bb300a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:33:13', '2020-10-11 21:33:25'),
(0xe96f9ba046064a4a8fd69e6cf5a02a95, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:33:25', '2020-10-11 21:33:33'),
(0x48d2436d0246406cb919fd8cd1d92332, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-11 21:33:33', '2020-10-11 21:33:34'),
(0x1f8e1ae74f13481d99d9f8916963d08a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x234a9b311195916ce2aec17c956bbc9fbc54bd89, 0x4af14aa37d964317c7c1cc7aa6a97e43ea16e909, '2020-10-11 21:35:36', '2020-10-11 21:35:55'),
(0xb2dbf4d692a943f08f77d6aff4042a6a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8429026b799cc9ccabc9b945213231aa1daed5e5, 0xc1d46162de8e07641179e457b4e3bc64815c8424, '2020-10-11 21:35:55', '2020-10-11 21:36:04'),
(0x5f0c3f54cc574bff834b4830c1f10a2d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb9ca290c3a276106658cf6ef87ce7912e037ffa3, 0x41d79c5c1bbdd3978d66905af694198b0204d4de, '2020-10-11 21:36:04', '2020-10-11 21:36:49'),
(0xd3289dab35e34aefad84cf2a3cb9ad60, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x234a9b311195916ce2aec17c956bbc9fbc54bd89, 0x4af14aa37d964317c7c1cc7aa6a97e43ea16e909, '2020-10-11 21:36:49', '2020-10-11 21:37:02'),
(0x4b6fe7f92f0e4512812f4fc565bf2c4a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:37:02', '2020-10-11 21:37:05'),
(0xaf78413d943345e8a8426ae6eaa72fad, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x1ac81b22cba5be41cc6fb5c4a807b47a12968259, '2020-10-11 21:37:05', '2020-10-11 21:37:06'),
(0xf17733150d8b4628aad18e785f5bf386, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xc63e88b692405504a6c3fa56711af6564e617401, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:37:15', '2020-10-11 21:37:20'),
(0x942ece60d16d4cd08f6f35a3cf4ffebb, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x150cf2b1e7fccafe7e82130dffeea395f485daa6, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:37:20', '2020-10-11 21:37:30'),
(0xd28fa74f83a24d45aee686e058265f41, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7932c03def90e7a718927cb22c9dc1daa8ac121, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:37:30', '2020-10-11 21:37:41'),
(0xec1a38bc28fb43dda2c502a12af73d1c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x66c8507c96f07762298c9ee18b3c0099cca9ecae, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:37:41', '2020-10-11 21:37:50'),
(0x7294144d1f2f40e59cf3a9bf85f0b27e, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:37:50', '2020-10-11 21:37:59'),
(0x40b4c3e77ab949c3a0f14853d258d492, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xebaafff716e52c6caf958023eeed01c8a1d132e8, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:38:00', '2020-10-11 21:38:07'),
(0x5806098184b1464b982605f77588e114, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x4a6f2ba1a6abb11b5c13ac08231403e9b8ff1c23, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:38:07', '2020-10-11 21:38:28'),
(0x1205bd722b4f4105a4d84339c92ee2b7, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xfce842b01b6991ceba1ab2955d97649e5ccd6efb, 0x7832ad2ee58c8dbe383853076bb6afcbe05da258, '2020-10-11 21:38:28', '2020-10-11 21:38:35'),
(0x7e48e1ccb990496a94c98ed75f413f5c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb5321707f473c945824759814142535d48562b34, 0x7832ad2ee58c8dbe383853076bb6afcbe05da258, '2020-10-11 21:38:35', '2020-10-11 21:38:38'),
(0x74eb5dd41fb44aac89c7e3252df01e97, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xfce842b01b6991ceba1ab2955d97649e5ccd6efb, 0x7832ad2ee58c8dbe383853076bb6afcbe05da258, '2020-10-11 21:38:41', '2020-10-11 21:38:49'),
(0xb3d6599f15514c49b915194a7eaab92b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x66c8507c96f07762298c9ee18b3c0099cca9ecae, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:38:49', '2020-10-11 21:38:59'),
(0x42f42677d86c433a9956f791fcf9fdd2, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x835b8d534c121d548d493feb9ee92efa3ef6b2ab, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:38:59', '2020-10-11 21:39:00'),
(0x47064487be9d4d3484c43115e75083d8, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x412471a254df7b6babcc44c13bf6c8741fa0b699, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:00', '2020-10-11 21:39:02'),
(0xcc70529d9c3740d689711f7207cb10dd, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x9904155ed7c87eaa9a10614a087145ea76fd8943, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:02', '2020-10-11 21:39:04'),
(0x7fb0fe5222c34c6586a383958757fc1d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x333ea24d331c45cd733cfdfb1728d660998a855f, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:04', '2020-10-11 21:39:05'),
(0xb4db9c1932cd4c92a3716575dfe809e6, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xeaf89722cd2646f4a813c46e6599e18a5f47cf5f, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:05', '2020-10-11 21:39:08'),
(0xdebf326f1eaa47d1ac753bd5870bff3a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x1e4164e17d5d39e509b6fcba445f12caf56812b7, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:08', '2020-10-11 21:39:10'),
(0x58baef9f12ad4d7f82ebf18a846ba367, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb3f4e3208af7abe4d02d777d960b84d158366195, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:10', '2020-10-11 21:39:13'),
(0x54903513c39b4718bd742f654e8816af, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x3e5e48e79c69c378bb6abc0ef8edcd5e67177a67, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:13', '2020-10-11 21:39:14'),
(0xb51bb25a537f47bda2a07dafe36c6cd3, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb3f4e3208af7abe4d02d777d960b84d158366195, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:14', '2020-10-11 21:39:19'),
(0x729bf58c09584055aeb728e7284578b1, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x3e5e48e79c69c378bb6abc0ef8edcd5e67177a67, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:19', '2020-10-11 21:39:20'),
(0x29a7b450abf14584983a237f18dc7767, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xdefb0024cb38013c2a67b52beaaa165578fc5170, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:20', '2020-10-11 21:39:22'),
(0x520ace860dab4badaf1adad744676c32, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x68adbae2b43e0837aa398aa3f0be5b784fdd90a8, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:22', '2020-10-11 21:39:24'),
(0xf3c65e7dc68843d7a6b6915e718ba64a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x388991b7907cfbd0b043f84d975e279ad15370ce, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:24', '2020-10-11 21:39:26'),
(0x8b125e37523648c19f2ad22132822718, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x18632da3a2467429e652145dbc2cc211a9fc7285, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:26', '2020-10-11 21:39:28'),
(0xb51f6b747ec34249b2ab4d994c9ca286, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x3d6e9b807bb5cb578cd0e39be184407756c2762f, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:28', '2020-10-11 21:39:29'),
(0xca59d18ff625474a831f3e8cb3543771, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xfff1b90b95718d40872702fa879dbd519f2ec416, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:39:29', '2020-10-11 21:39:39'),
(0x215331b6b9294d26be4a8d3acdb871d7, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:39:39', '2020-10-11 21:39:48'),
(0xf9678ccd6ad84261bc9a69059e50bc19, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x2bb0ce25e9e5e8941a83164d6254876ed6e730e1, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:39:48', '2020-10-11 21:40:07'),
(0xacabc050126a457688a97d2cd23e7ded, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xfff1b90b95718d40872702fa879dbd519f2ec416, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:40:07', '2020-10-11 21:40:29'),
(0x69240fa33f8e43cea0ca6772ca379f85, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xcadf3b9062ee7169bd2260abb500d13f44d37fc3, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:40:29', '2020-10-11 21:40:45'),
(0xd40c83b1eec54c1091e79b93d348aa65, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x0d154fd5c1c84e7170c1a336a35c31a47c50b99c, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:40:45', '2020-10-11 21:41:31'),
(0xc2b6b5e937dc4dc6a569f7302021acfe, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xa01f6e7b39fc8bc0cddc981359153c28878ced6b, 0x9befa11bc482d144505f0f7ebf5bb15d7f886c3e, '2020-10-11 21:41:31', '2020-10-11 21:42:22'),
(0x1d3bbf8767ea49ab8bce3fd869068998, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xc6b9e7fedee5eecb0dfd428680fc073cfcd7290d, 0x1c3031b50936ddea1625624eea3cf46536e4c6ff, '2020-10-11 21:42:22', '2020-10-11 21:42:23'),
(0xc9dd7fddb1334d25bf86f52a15acc60a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x2bb0ce25e9e5e8941a83164d6254876ed6e730e1, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:42:42', '2020-10-11 21:42:46'),
(0xe0c7f10814d3427e8c6e55b96a5ea145, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8c2369383aeced5b4113956f13f84fffb3ce325b, 0x40710c5718544ea5a8a297c438d601b63751f0b4, '2020-10-11 21:42:46', '2020-10-11 21:42:51'),
(0x2d70c2a2c6bf4d3b9c28be477bdc93d2, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:42:51', '2020-10-11 21:43:00'),
(0xe57bcdad415b41218ac6047414ec4615, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:43:00', '2020-10-11 21:43:31'),
(0xd077508d3797471a8099da392a8c37f9, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-11 21:43:31', '2020-10-11 21:43:32'),
(0xeab59af0860b4a55a05b5c2045ddee77, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x9dc14da897967ceabe4c1e429f2f52ebb6e29abb, 0x6fca74ef6f6b478b8368f186d2b2b58ac25540d0, '2020-10-11 21:44:02', '2020-10-11 21:44:02'),
(0x3222a00464fb4fc881e15443c29f16f5, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:44:30', '2020-10-11 21:44:53'),
(0xb64b530132a14f56b2e84e614842569e, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:44:54', '2020-10-11 21:44:59'),
(0xd553213b5a1d41e089e606c677974e5e, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-11 21:44:59', '2020-10-11 21:45:10'),
(0x26f1b81f24104d5fa789455e61eaabe0, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x9a1eb74bdac20cf3588dd3d07bfca49fa5d8b830, 0xf0851ef06fe989d119764bd59a8f46cd5ae82d31, '2020-10-11 21:45:10', '2020-10-11 21:45:11'),
(0x3041057ea19f45988b19c0dbbacf5163, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf0851ef06fe989d119764bd59a8f46cd5ae82d31, '2020-10-11 21:45:11', '2020-10-11 21:45:49'),
(0x861c1b9cbab34868bdbb281b877bedee, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:45:50', '2020-10-11 21:45:53'),
(0xf0b03b99cd0b4a6e9c567cf6831cecd0, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf0851ef06fe989d119764bd59a8f46cd5ae82d31, '2020-10-11 21:45:53', '2020-10-11 21:45:58'),
(0x231677c6e0534bd1844158304ec75967, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:45:59', '2020-10-11 21:46:11'),
(0x1ee0f530f9034eeba7452aec9408513e, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 21:57:00', '2020-10-11 22:03:18'),
(0x4aa062e026d94c1a93282af0b2b25b0c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e9f7ee4878e9704ab6025d5c98ae5c92e91113f, '2020-10-11 22:03:18', '2020-10-11 22:03:23'),
(0x5298275905ed4fb3b85539e695288205, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x399441c2aa746870bf9998c037b22ecd24e2fa7a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-11 22:03:24', '2020-10-11 22:03:28'),
(0x88cfdd490a994d789e18a5c5011a072a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x2e403b4f57ce62174729a277f5a1847c73843b40, 0x6e9f7ee4878e9704ab6025d5c98ae5c92e91113f, '2020-10-11 22:03:28', '2020-10-11 22:03:29'),
(0xaec13495c9bf4eb4b77187c1a88c948a, 0x75b7e61c300748999e49595634c9bbfd, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e9f7ee4878e9704ab6025d5c98ae5c92e91113f, '2020-10-11 22:03:29', '2020-10-12 08:32:46'),
(0xe92248518fe2410aad820c05307eb31e, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e9f7ee4878e9704ab6025d5c98ae5c92e91113f, '2020-10-12 08:33:34', '2020-10-12 08:33:48'),
(0xbe4ecf077e2e4af89b05784670d0c4ff, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 08:33:48', '2020-10-12 08:33:54'),
(0xcd44c1d1030c4113a15f3b17c0392499, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 08:33:54', '2020-10-12 08:33:59'),
(0xc6581b22760248cb821da0eb42d52edd, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 08:33:59', '2020-10-12 08:34:04'),
(0xcb6d11479b9641578537540bce62061f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 08:34:05', '2020-10-12 08:34:14'),
(0x39c2854e824a4691a83cef6cc3e9eed1, 0x75b7e61c300748999e49595634c9bbfd, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 08:34:14', '2020-10-12 09:04:29'),
(0x823c47d2a3914ce98168c3ee2e307af8, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 09:50:00', '2020-10-12 09:50:09'),
(0xe86c74c2ee884a9f91b6b7834844bb0b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 09:50:09', '2020-10-12 09:50:13'),
(0x5979773a37254fdfbf248c2440429317, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 09:50:13', '2020-10-12 09:50:22'),
(0x11dd6bab164447b18f1ca5bec5014840, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 09:50:22', '2020-10-12 09:50:27'),
(0x8b36c0d59b9d42af8300506d0c6b09f5, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 09:50:27', '2020-10-12 09:51:39'),
(0x0781b62703f34d7a824af9a1ddc841dc, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-12 09:51:39', '2020-10-12 09:51:40'),
(0xd06bc5c9b7a64e8e94aba4303804b088, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xde02fbabc7ced1fb96f6766c6b16956ef69723e3, 0xa75c5428bb669e75c343bac6e99349f838bb27a5, '2020-10-12 09:52:16', '2020-10-12 09:52:16'),
(0xffe86a3bc9a143c182abd3c1b13532f9, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 10:06:15', '2020-10-12 10:09:29'),
(0xdd33b8a2b04948abbf7340be51d7b198, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 10:09:29', '2020-10-12 10:11:10'),
(0x186935bc0d4044b0a04f6a24824af6b1, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-12 10:11:10', '2020-10-12 10:13:18'),
(0x23a25bc075724badbf04b1424b7bb75f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 10:13:18', '2020-10-12 10:22:41'),
(0x592e909d19874b138a50bf19947cd530, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-12 10:22:41', '2020-10-12 10:22:42'),
(0x2460a93a5c65434da5ea649b3d85cf7c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 10:30:59', '2020-10-12 10:41:03'),
(0xd89e04301c3d4b01b277fd7ea6e8987b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-12 10:41:03', '2020-10-12 10:41:03'),
(0xc6605a5f63674d61bec1a37f6cb29940, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xf4b9af149574be69612ce272788da90d59d6f7f3, 0xe20637e88e3113d9583df12d39132f833c3ff377, '2020-10-12 10:41:33', '2020-10-12 10:41:33'),
(0x97ae466dacef4f899d1ad0b714cf032f, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 10:51:54', '2020-10-12 11:34:39'),
(0x51247727f65c4d9489459718d0b12699, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x5de5ba6e907da9f698bc3c99d94b90b8462ec6e6, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:34:40', '2020-10-12 11:34:49'),
(0xebfe705928314d54881d77908b22bf16, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb394bed40ced9d1bce4dd0a49f89d073f467016b, 0xfd524e75bd08b6591f035f018a6f1ccfd021f852, '2020-10-12 11:34:49', '2020-10-12 11:34:50'),
(0x195cc131a506426d9f78bf44d93842ec, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xfd524e75bd08b6591f035f018a6f1ccfd021f852, '2020-10-12 11:34:50', '2020-10-12 11:35:35'),
(0x636d8b692a7849b7b1bb0c92f8add640, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:35:36', '2020-10-12 11:36:14'),
(0x4bd3e0cbb1934b049aa6c8b1f2f027bc, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xfbf1328a9e0ecc60cd64dd36c5a416cd21e952ad, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:36:14', '2020-10-12 11:36:15'),
(0x16f7981fb28744009211d82a37a67a35, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:36:15', '2020-10-12 11:36:21'),
(0x3447eaf23d824254a682567f9b514d4c, 0x00a8aed527a14aa49bfd301e35fb752b, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:36:22', '2020-10-12 11:36:50'),
(0x9ff022a0e4b54b7a9f4d1037f232f092, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:36:54', '2020-10-12 11:37:46'),
(0xb925bc16223040e3a24f5c81ed0ada32, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xf44d964ed767aa23307a9769d9e3538dad923d49, 0xc8f6ea861693f42d7a57c556056d8334c11bb330, '2020-10-12 11:37:50', '2020-10-12 11:38:08'),
(0xfd65fb0a5a3f424094fd1a454d9a503d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x8bc7242a15f7010b75af053601edf6ff7a1bcc6b, 0x6582643ad334a3497ed054f8ad93583734cb04dd, '2020-10-12 11:38:08', '2020-10-12 11:38:19'),
(0x8b07caaa41cd4cf095ba3bf379e2cc02, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:38:19', '2020-10-12 11:38:24'),
(0x41b7050b6cdd49a995aee872252ac38d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:38:24', '2020-10-12 11:38:31'),
(0x8b9c512373ee438bb0344efa5f37da6c, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x0bc7749a1ea7eecfcf3b3f493c1cf2e08e53946d, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:38:31', '2020-10-12 11:38:32'),
(0x839b0054ad4e4355a860de694239a0bd, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 11:38:53', '2020-10-12 11:52:07'),
(0xc18f290f5b064df5a3adb22ed14bb4f4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-12 11:52:07', '2020-10-12 11:52:07'),
(0xb30a64081dbd4397a833cf2e0aa100e3, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:01:27', '2020-10-12 12:02:09'),
(0x71572de7435b4b7e9a4b041ec847e925, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-12 12:02:15', '2020-10-12 12:15:04'),
(0xad17b6b6dce746e4b2caf2626ff78d53, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x55df76ba66ab5de986882c285a7b9d19c5362cf4, '2020-10-12 12:15:04', '2020-10-12 12:18:46'),
(0x83df15f73bd14c64a649fba7c1794817, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xddede7651fdee65b544419b5e1e67b102e17ab5a, '2020-10-12 12:18:46', '2020-10-12 12:25:44'),
(0x77210c68e471478ab1d70cb2ac9b8107, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-12 12:25:44', '2020-10-12 12:25:49'),
(0x8b47de472a8940659eb0cc644e68c4e4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:25:49', '2020-10-12 12:25:52'),
(0xfdd73a5923434cd6bf974635a7511fd7, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:25:53', '2020-10-12 12:26:00'),
(0xbf39d2aeab404717af86a0edaff6f3a4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:26:00', '2020-10-12 12:26:04'),
(0xf4f74913b4a4491ab9ba3c4f144b05f9, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:26:04', '2020-10-12 12:26:08'),
(0xd5aaf7cc2a3d4903b2358786bf8443b4, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:26:09', '2020-10-12 12:26:35'),
(0xc48dcac7cfce4a979e05c868fde6073b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-12 12:26:35', '2020-10-12 12:26:37'),
(0x1554016522b44bd383bdce470c747df5, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:39:01', '2020-10-12 12:39:25'),
(0x80e2ce7722ea44f6ad26696bccf8ad2a, 0xb3a5b17bd0704336aec4894a4fbdf903, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:39:25', '2020-10-12 12:39:28'),
(0xa01ea2e20a484f57a797b4a6b2b7e764, 0xb3a5b17bd0704336aec4894a4fbdf903, 0x0077e42d70d9b1e7c5acacb361a4f57943511dee, 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac, '2020-10-12 12:39:28', '2020-10-12 12:39:30'),
(0x47e03b82429845c8bccd5090474eb680, 0x7a3654ca37c04706a470fae818853006, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:39:40', '2020-10-12 12:39:44'),
(0x59fb36e74dec4fd192770d709b302371, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x0077e42d70d9b1e7c5acacb361a4f57943511dee, 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3, '2020-10-12 12:39:45', '2020-10-12 12:39:46'),
(0xd2e198f93aff403d860bb538424cc88d, 0xb822a076fd7541cda3d6ced62c4743b4, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:39:49', '2020-10-12 12:40:01'),
(0xacedcef116b746b98ecf6afd29cec438, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 12:40:09', '2020-10-12 12:40:20'),
(0x2f334019068d4937a651eff447133dda, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-12 12:40:20', '2020-10-12 12:40:23'),
(0x6b64708eb7b34d9aa41dd6d5bf1b9144, 0x75b7e61c300748999e49595634c9bbfd, 0x23f1fe1a871fe6fce8c8ee48c571a361a353368f, 0xdcd228e0439a0d12dfcc2dadafa020a6c1243121, '2020-10-12 12:40:24', '2020-10-12 13:39:29'),
(0xaceb4ff63dc340119c3670e4984cc1da, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x23f1fe1a871fe6fce8c8ee48c571a361a353368f, 0xdcd228e0439a0d12dfcc2dadafa020a6c1243121, '2020-10-12 13:41:53', '2020-10-12 14:02:26'),
(0xf1504c3c458f44bd9b93387d02ddf2e3, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 14:02:26', '2020-10-12 14:02:26'),
(0xf50e8e6d3b6e4c6f9b9954921a24103a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 14:02:26', '2020-10-12 14:02:57'),
(0xb82b279fbc7e4c909944db973dee55f5, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 14:03:06', '2020-10-12 14:27:18'),
(0xff7a3dbb677243d1b0c077082f00fd4d, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 14:27:18', '2020-10-12 14:37:38'),
(0x6904fb6867444e4c8bb4c7d9ec09b358, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-12 14:37:38', '2020-10-12 14:49:56'),
(0xcce12ad89ba8490c9fa511a8a2b43cba, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-12 14:49:56', '2020-10-12 14:50:48'),
(0x4dee59f276b14dc69fc2277f5e1ecce5, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xe58732d8de88c6e99fbd2db2cf4b15a4bb23df10, '2020-10-12 14:50:48', '2020-10-12 15:24:46'),
(0xe6ddf07dfc54436e8bc0e0016552d15a, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-12 15:24:46', '2020-10-12 15:24:46');
INSERT INTO `WebInfo` (`Guid`, `WindowGuid`, `UrlHash`, `CaptionHash`, `Started`, `Stopped`) VALUES
(0x1396098ebb8b43888e46904b7a394ab6, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:27:46', '2020-10-12 15:27:48'),
(0x12f63663a27747e0bf65de304eaf89c7, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:27:49', '2020-10-12 15:28:04'),
(0x22b3ec52b4ad4d18af856e05181a5073, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:28:05', '2020-10-12 15:28:13'),
(0xe657d48c533145dfbb30fbf60c8cd054, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:28:13', '2020-10-12 15:28:21'),
(0x08f53a8f10cd45c39b2053932030b14b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:28:22', '2020-10-12 15:29:11'),
(0xbcd05add40a84ca2ae7d7291ce1ae1a7, 0x8331fc3b0ee648a484836998a3b24e10, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:29:11', '2020-10-12 15:29:24'),
(0x70493148394a4945b9a650bdc6fb60be, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x86c3ca8b140117de670af2511d2af8eed915b159, 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac, '2020-10-12 15:29:25', '2020-10-12 15:29:27'),
(0xba513ddfe50945de8c6354d2c4507975, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:29:28', '2020-10-12 15:29:32'),
(0x8c96fefbe24e41e9b91b0001dbbecf04, 0x262ebd3c0923487596e661f19afa246d, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:29:35', '2020-10-12 15:29:42'),
(0xc104e77e74b5426cbc11e6cd699dd9fc, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x86c3ca8b140117de670af2511d2af8eed915b159, 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3, '2020-10-12 15:29:43', '2020-10-12 15:29:44'),
(0x37ce3f9134924113addad78c9ee5e46b, 0xb822a076fd7541cda3d6ced62c4743b4, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:29:47', '2020-10-12 15:30:03'),
(0x94b2813ab6134aa4a8d4af988e50b731, 0x9227a256e94140b6bf1bb943ebdc42a6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 15:30:08', '2020-10-12 15:30:36'),
(0x1ba883dcd3f447399fd5b8e94fbfad2b, 0x9227a256e94140b6bf1bb943ebdc42a6, 0x7a3f3c66380fde73a139e1e429e483357d85fbf3, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-12 15:50:45', '2020-10-12 15:50:45'),
(0xe9950558f63446a09226ea4c2036ef33, 0x942a6705ba474df2bbf3aac143604455, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 17:57:30', '2020-10-12 17:57:32'),
(0x841cc90aaeff48aebaf4552236c13d5d, 0x0ca6854fce8f4c888430831a6404651b, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 17:57:43', '2020-10-12 17:57:44'),
(0x5d69c69f149d4eae837ebdd6ec356f04, 0x0ca6854fce8f4c888430831a6404651b, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-12 17:57:44', '2020-10-12 17:57:46'),
(0x0e45fd45ea514af6b98beb9a1781c3ee, 0x0ca6854fce8f4c888430831a6404651b, 0xe52c3325544c4444097022333b27deef0ba3c217, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-12 18:16:14', '2020-10-12 18:16:15'),
(0x58fbbd4122fd41aa95407aa77ad51e1f, 0x0ca6854fce8f4c888430831a6404651b, 0x7432c98218eb414e9115d24769cf2ee98c31d5c5, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-12 18:16:28', '2020-10-12 18:16:29'),
(0xfc2abf7949364f3587923706ad2d5c05, 0x0ca6854fce8f4c888430831a6404651b, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 18:17:16', '2020-10-12 18:17:18'),
(0x8b179d84b31d4cbbaa87f08f1d5962bb, 0x0ca6854fce8f4c888430831a6404651b, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:17:18', '2020-10-12 18:17:30'),
(0x18642a2e921c4f5c9c51961ad5da2ba8, 0x0ca6854fce8f4c888430831a6404651b, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:17:30', '2020-10-12 18:18:32'),
(0x57cb0de59b2e4b04bee09dc72fe7a480, 0x942a6705ba474df2bbf3aac143604455, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:18:33', '2020-10-12 18:38:30'),
(0x188d242efe5a40a9bf34127749a6b3b8, 0x942a6705ba474df2bbf3aac143604455, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:38:44', '2020-10-12 18:45:52'),
(0x3b5d2cd0413f4b0fa573dae473313d75, 0x0ca6854fce8f4c888430831a6404651b, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:46:08', '2020-10-12 18:46:18'),
(0x9d23c55295574bb28a37fac9b4c76e45, 0x0ca6854fce8f4c888430831a6404651b, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-12 18:46:18', '2020-10-12 18:46:18'),
(0x44ceb6d59faa40f1a714dea73ede7ef6, 0x0ca6854fce8f4c888430831a6404651b, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-12 18:46:22', '2020-10-12 18:46:23'),
(0x850a6a57929a484d9f38fe438e8c0f20, 0x0ca6854fce8f4c888430831a6404651b, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:46:31', '2020-10-12 18:46:38'),
(0x193d2f61067843f8a7e392a49bfecd9d, 0x0ca6854fce8f4c888430831a6404651b, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:46:38', '2020-10-12 18:46:45'),
(0x45eedb3e1c8547b19df614ec77300dab, 0x0ca6854fce8f4c888430831a6404651b, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:46:45', '2020-10-12 18:46:49'),
(0xca7d8e66665b4d149986dd01a1f826c7, 0x0ca6854fce8f4c888430831a6404651b, 0x63914f4102d639b9c92fcbaa52312d8f83271c7e, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:46:49', '2020-10-12 18:46:50'),
(0xf84109bcd60f40e0907ac18bab92d8e2, 0xde37aa5f6773486f9ca06b246b3273fd, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:46:50', '2020-10-12 18:46:51'),
(0xa1638af911b24c5c86ad16654184049d, 0xde37aa5f6773486f9ca06b246b3273fd, 0x987b18732a9b59a9b1639b04b680983a081aae0b, 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac, '2020-10-12 18:46:52', '2020-10-12 18:46:53'),
(0xf9f389f61f744dcbb175a1821b93efaa, 0xda83fce51e9f4b95b46b0d21ebbef85b, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:46:54', '2020-10-12 18:47:01'),
(0xa201b38741f742b5aef913aa640a658b, 0xc01b357f98674ceb8fc34ceb6d32f4ba, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:47:05', '2020-10-12 18:47:06'),
(0x5200f9e72b41433cb57abe36a1770cb8, 0x0ca6854fce8f4c888430831a6404651b, 0x987b18732a9b59a9b1639b04b680983a081aae0b, 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3, '2020-10-12 18:47:06', '2020-10-12 18:47:08'),
(0xc35d212b0b8b415aa92beb7af30593a4, 0xda83fce51e9f4b95b46b0d21ebbef85b, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:47:09', '2020-10-12 18:47:12'),
(0x22a3021b8c6c4f75a7477c7d97c31dc6, 0x3658b1980cbc40e783b6e6f50d8212f5, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:48:25', '2020-10-12 18:48:27'),
(0x15fbe4af97b040169e35f920d2b10caa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:48:39', '2020-10-12 18:49:35'),
(0x8ff65df087a84760800f435354a2e4dd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-12 18:49:35', '2020-10-12 18:49:36'),
(0xa3b07f9ce50241e4beb91ed584494a2f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-12 18:49:36', '2020-10-12 18:49:37'),
(0x6ec908e95d634ed7b1834e435514af05, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x1cfe1bfc6e514c9999435ac82bec3922f2bf08ab, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-12 18:50:40', '2020-10-12 18:50:41'),
(0x311273ad36654610a0cec44297758eb3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x399b37864956c5b516dc16fdfa815cb71d829571, 0xcfe408fc59930130662794382e042171d3b3f1f4, '2020-10-12 18:50:47', '2020-10-12 18:50:48'),
(0x12b22d42b3ea4b9bbb882b235eb6d0c2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:51:15', '2020-10-12 18:51:26'),
(0x249951571ba54f718afe14d4a12f0098, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-12 18:51:26', '2020-10-12 18:51:27'),
(0x11f391e8d3b5458787ae67945be7c40d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xc42566d7343008aecda74b714f6639347cedf00f, 0xe3c4dd70f640b52e0379973ab035f49f63537e0a, '2020-10-12 18:51:27', '2020-10-12 18:51:28'),
(0x4bf1183fbd5e4c66871e233536e1e819, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:51:45', '2020-10-12 18:52:20'),
(0xb0581f8f3c3b40b89ae9ab26f71471ed, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x16ba93d12ad8adb24eee5b181c5c71a6e36f5dc0, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-12 18:52:20', '2020-10-12 18:52:22'),
(0x81425b7c77604082a9597e292a6783e1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-12 18:52:22', '2020-10-12 18:53:35'),
(0xe1588416f9d446d983ec3ed071ddc949, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x48f24e0398e1f79e76d8650b304c280676bdb20a, 0x0a52308cc9a68b2fcfaf6fdb3553507f84446cdc, '2020-10-12 18:53:35', '2020-10-12 18:53:40'),
(0xf98a6e366aa1450a8a6f35ca3a39e45a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x16ba93d12ad8adb24eee5b181c5c71a6e36f5dc0, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-12 18:53:40', '2020-10-12 18:53:43'),
(0xe4626824402541a98ec7319911e13112, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-12 18:53:43', '2020-10-12 18:54:17'),
(0xaaba4940732b4d10a973db9b9f4af092, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-12 18:54:18', '2020-10-12 18:54:19'),
(0xd047af417ad945cc983c8d003fb4505b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-12 18:54:20', '2020-10-12 18:54:20'),
(0xf76b6649e7d94253aa995829866038b1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x4500095b0bbbe188a8d1c7fed8325b596074fe82, '2020-10-12 18:54:22', '2020-10-12 18:54:24'),
(0xaf6d69c52e3540f6a0beee896a737a22, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:54:24', '2020-10-12 18:54:24'),
(0x9ff4801bec7c46568358d9854e64c69a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:54:24', '2020-10-12 18:54:26'),
(0x24b23da154ac4af8bd7f38bc1d5e1b17, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:54:26', '2020-10-12 18:55:10'),
(0x86805174b39a4b22b6ce4b4f08605659, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:55:10', '2020-10-12 18:55:29'),
(0x7e53b77625a74a58bfc7652835d1bf04, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:55:30', '2020-10-12 18:56:52'),
(0xeabc56fab0324c5cbf5025690ab3a9c7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 18:56:52', '2020-10-12 18:58:29'),
(0x5894c0160aed4ecd8e3e1169a9b21f67, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x7a3f3c66380fde73a139e1e429e483357d85fbf3, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-12 19:06:23', '2020-10-12 19:06:24'),
(0x1167a7e52249411bb047f9fc90389a43, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 19:40:37', '2020-10-12 19:40:39'),
(0xe77fef2980dc4a34bfb038a32cdb3f2e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 19:40:39', '2020-10-12 19:40:50'),
(0xed7f5b8d01394824aa834364cae8c4a5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 19:40:50', '2020-10-12 19:40:59'),
(0x8780165b99284acfb902a7293daaac7a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 19:41:00', '2020-10-12 19:41:19'),
(0x9032845f33244aa292c9df827f0e5a56, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 19:41:19', '2020-10-12 19:42:27'),
(0x5430e0ca3dda49098cf29e6ba04ba6e6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 19:42:28', '2020-10-12 19:42:39'),
(0x812dbc8238cc40d38a101e923d69b53f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb19bc5bc712fc7be51df71173b4472559fecc02d, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-12 19:42:39', '2020-10-12 19:42:40'),
(0x7821eb8f04c348ea936fb0076cb1f452, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-12 19:42:40', '2020-10-12 19:42:55'),
(0x93cb11ac64264b6199625b56c5fd2c9c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 19:42:55', '2020-10-12 19:43:10'),
(0x714143b2a0974f0d905c850e86d1917e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-12 19:43:10', '2020-10-12 19:43:21'),
(0xcac78b11380e4edaa13559ad6b6f28b0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 19:43:22', '2020-10-12 19:43:29'),
(0x4fd4ea3eac224c5aaf10b4e990251b0d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-12 19:43:30', '2020-10-12 19:43:45'),
(0x4593927d28bc46ffa074689244a76ec0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 19:43:45', '2020-10-12 19:43:46'),
(0x264038afca5b4d589aa650abadf45007, 0x2a1beb6b739b46adacc1da06476db4b6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 19:43:46', '2020-10-12 22:29:06'),
(0x9710bb2424ef4fffa00def5ff33247d3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-12 22:29:23', '2020-10-12 22:29:28'),
(0x6379fcc23e3c412894f629aab6861f43, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 22:29:28', '2020-10-12 22:29:50'),
(0xaa69f090e62b41cbb1530f8a3f8e75f8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-12 22:29:50', '2020-10-12 22:29:51'),
(0x219a0bcaac1c4582873a55ab6cb79e20, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 22:29:57', '2020-10-12 22:30:48'),
(0xab88840da7df4b129e8dc8c8a3674fe5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 22:30:49', '2020-10-12 22:31:37'),
(0xc2962d3b59ca421b838c60c6c6c3b4d8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 22:31:38', '2020-10-12 22:31:42'),
(0x9a6de12e90e342e09889dfe1c80da638, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 22:31:42', '2020-10-12 22:33:30'),
(0xa9f471cd9f644ba796294b755baa56e2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-12 22:35:25', '2020-10-12 22:35:43'),
(0xca930f9c058d4d1596abf0a4c5c97b28, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x656e3904a5d02c0b363627b055e8e5098ad508bb, '2020-10-12 22:35:43', '2020-10-12 22:35:44'),
(0x086caba54ea2441abd9083bdacc11cd9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x3e6fa6fa6e14fb9797a294a59ad0058721a88cd1, 0x656e3904a5d02c0b363627b055e8e5098ad508bb, '2020-10-12 22:35:44', '2020-10-12 22:35:46'),
(0x276df355eca54741b5eafdc18e22468e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 09:30:25', '2020-10-13 09:31:38'),
(0xeea9499c51ec4ab5932a8f0418ad2bcb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 09:31:38', '2020-10-13 09:31:40'),
(0x60acee356c944cda818fbe05c003d0c3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 09:31:42', '2020-10-13 09:33:16'),
(0x88892bc77fa345288e93ff713ffdbad9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-13 09:33:16', '2020-10-13 09:33:17'),
(0x9e5a8895c162427daa2635585c3b0666, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-13 09:33:19', '2020-10-13 09:33:21'),
(0x11968d768d834f0eb41451741c3f6979, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 09:33:27', '2020-10-13 09:53:19'),
(0x4d4bd40e1d4c4df7b5dd350b3b771d7f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-13 09:53:19', '2020-10-13 09:53:20'),
(0x47f109386c82484e9c2118ab8f0d292b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-13 09:56:34', '2020-10-13 09:56:34'),
(0x0262395d4fa54f578c25571ef5d76f0c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 09:57:26', '2020-10-13 09:57:47'),
(0x21ebe9264e6a4b2f8923c97e94ac2fc6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x9bf6e9fb70c9a6c4d65bb4c74574a8fe00035201, 0xb8588f79948d823b7b920bae8fd08972c66818e3, '2020-10-13 09:59:25', '2020-10-13 09:59:25'),
(0x6126c0a59323453e8538a6b98dc851fb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xfaab684620b0ed4c209b0bc86035ce06d9d808b0, 0x4378a3ca52330a7e574ac7d98add6f6701146ff0, '2020-10-13 09:59:37', '2020-10-13 09:59:37'),
(0x74501b05918e42bea000831cc37658b1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xd6f01864ba785834ebc854cce1dc6d09c8119981, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-13 10:16:33', '2020-10-13 10:16:34'),
(0x2c2fc197d44848e3b6d83436cfacf57c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x7a3f3c66380fde73a139e1e429e483357d85fbf3, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-13 10:16:34', '2020-10-13 10:16:35'),
(0x999757dda1b741b4aed74a2e156b06cc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 10:26:07', '2020-10-13 10:26:12'),
(0x2d553d53e600424e8ad7464eb2fd8379, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 10:26:12', '2020-10-13 10:26:17'),
(0x9db252b1282d41af8b38fe0de27959ba, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 10:26:17', '2020-10-13 10:26:23'),
(0x270972cd9d3044a8b54e4ac3749ba3c3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 10:26:23', '2020-10-13 10:27:15'),
(0x0556e16d73ea430599824d51afbce3a6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 10:27:15', '2020-10-13 10:27:25'),
(0x3ad4069fbbf04ae8be0b9658055db022, 0x4f496ad0637241ab8ef1005cfdfe806d, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 10:27:25', '2020-10-13 10:27:25'),
(0x4bdfd3472e0a41b8a5bd921e34128df2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 10:34:45', '2020-10-13 10:34:46'),
(0x16968bdbf7254330a880cb14c8a5b81c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-13 10:34:46', '2020-10-13 10:34:47'),
(0x3e0b9ae78edb401496805cb20aca1cbf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-13 10:34:50', '2020-10-13 10:34:51'),
(0x7a3c9b34a945417bb2fcac35bdb4df91, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-13 10:54:50', '2020-10-13 10:54:51'),
(0x87c9e8e14a474507bae5146b78a33ed2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x7a3f3c66380fde73a139e1e429e483357d85fbf3, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-13 10:54:51', '2020-10-13 10:54:53'),
(0x89c7e0578e7747ea8981e8ab8eb608bd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:04:30', '2020-10-13 11:04:45'),
(0xefedcafc631c42c489d5cc0523661023, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-13 11:04:49', '2020-10-13 11:04:50'),
(0x6f6e61a5ee9e456aa88ec91da2fd05fe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:05:54', '2020-10-13 11:06:12'),
(0x467d2ad0616346d1a7bdbee69ac83bfa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xac586926061f4f1ee93e213c2a7106ef1cf8b452, '2020-10-13 11:06:12', '2020-10-13 11:06:13'),
(0x10beb389168b4efbba68bd1117523da2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xd4c10a7476fc5a88b7b378a6037b51f069c62f87, 0x83a4fc81db1c6358822593bc9efab0d643f79e81, '2020-10-13 11:06:13', '2020-10-13 11:06:14'),
(0x1bc73515bf724ee1876f63bf9799226d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb32df3bd4a042f271722e919ab19cf8731e2c88f, 0xabdc4a088ed73471a4764b86e0b72af5eff43a26, '2020-10-13 11:08:21', '2020-10-13 11:08:22'),
(0x43e87bc70ef44d2086c9d8915824774e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:09:21', '2020-10-13 11:09:39'),
(0x0ca2b8ad6c714bad994941cb66212752, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-13 11:09:39', '2020-10-13 11:09:56'),
(0x585de15b060040088587b6e62e7ed1b3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x3c4fd307aff9b74700d3eece2a7b89942cd95cfb, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-13 11:09:56', '2020-10-13 11:09:57'),
(0x80a3231874b9447d9684c5718bf905df, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xce1b90ff7bf3b0ee6b0fa54bcf4cd8cf55fe766d, 0x9cfea576aefe001d2d89a3b9a59c6dc7dbc9f7b0, '2020-10-13 11:09:57', '2020-10-13 11:09:58'),
(0xce304286bfde42389672fe0432f4839a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xfebfd7f9c7c9c534abff60dc407d3ce63e578fb2, 0xab0dcef4eff63aeb202f3beb61f7688817699c2a, '2020-10-13 11:09:58', '2020-10-13 11:10:16'),
(0x469c3488c33140ca862ee8b476136a04, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x75ff3858195421055184b8b9ddc37c57ac2fe8be, '2020-10-13 11:10:16', '2020-10-13 11:10:33'),
(0xf891bb0b147645579d673cc3796b6b7e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:10:33', '2020-10-13 11:11:43'),
(0xc14959a9f4fc4b5f8e77b24b2454893c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x3c4fd307aff9b74700d3eece2a7b89942cd95cfb, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-13 11:11:43', '2020-10-13 11:11:44'),
(0x04a288c1fa164247b292d27c03d2b1b3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xf2a5c8fc9ba617f31106dfedee0da1702ebc0f07, 0xd262e12b6dee4ddba7db1fc338a03afc4fd6c491, '2020-10-13 11:11:44', '2020-10-13 11:11:45'),
(0xcfeeb3cbd8ec4598a3d333f4033b2f42, 0x4f496ad0637241ab8ef1005cfdfe806d, 0x8e97e5fd54b9ed410b7d9783762caf7ed21eced4, 0x7e5d8c25cae4c7a01fa67cd5bb06916bc2de2253, '2020-10-13 11:11:45', '2020-10-13 11:15:06'),
(0x1042bf851b11470d9f17ae3f78e6ac01, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x8e97e5fd54b9ed410b7d9783762caf7ed21eced4, 0x7e5d8c25cae4c7a01fa67cd5bb06916bc2de2253, '2020-10-13 11:15:20', '2020-10-13 11:15:24'),
(0x117e6015a9d24601aeec69eb95316f8a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:15:24', '2020-10-13 11:15:25'),
(0x3e0ebe631fbc42a784d018517603a8a7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:15:25', '2020-10-13 11:15:38'),
(0x20c2b497f29c4408bb06d9595b683c02, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-13 11:15:38', '2020-10-13 11:15:48'),
(0xfeac0ceff70646c0a1a7bb3c8326c539, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x511993d3c99719e38a6779073019dacd7178ddb9, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-13 11:15:48', '2020-10-13 11:15:49'),
(0x955f997380ba46d6b89e9f2564d31306, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xe07cb0424b42ce5375e6acaef8791b7caa1bbfdf, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-13 11:15:49', '2020-10-13 11:15:50'),
(0x3bdc07ed876e465baa567a51b2ecdcbb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xa3d6e7f532220ba3870c4c5636ef5a4f4b4cc426, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-13 11:15:50', '2020-10-13 11:15:51'),
(0x9c75b897ec1849878d204fc9999faf76, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x380233790f41941c2f34ff2a4d5be3851ceeeb9d, '2020-10-13 11:16:03', '2020-10-13 11:16:16'),
(0x85bf272169cc47fbb3ede8dc3470c984, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:16:16', '2020-10-13 11:16:19'),
(0x807c96dfd398454cbb32d74005602023, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf5f48ff4ae3dadfb363f24bff4bf111e39c005df, '2020-10-13 11:16:19', '2020-10-13 11:16:47'),
(0xb740774b4a324b3aa032dbefc1e29b03, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:16:47', '2020-10-13 11:16:57'),
(0xab5a629156f841869ddade8fce331ae3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7e5d8c25cae4c7a01fa67cd5bb06916bc2de2253, '2020-10-13 11:16:57', '2020-10-13 11:16:58'),
(0xc848df503c1e4870a8efd88429d9ef80, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x8e97e5fd54b9ed410b7d9783762caf7ed21eced4, 0x7e5d8c25cae4c7a01fa67cd5bb06916bc2de2253, '2020-10-13 11:16:58', '2020-10-13 11:19:06'),
(0x6206ebbad6434dd58e509c04fda25df0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:19:22', '2020-10-13 11:29:40'),
(0xa2087d9f783247f7af635d230ba79baa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x656e3904a5d02c0b363627b055e8e5098ad508bb, '2020-10-13 11:29:40', '2020-10-13 11:29:41'),
(0xa8c49469da23401cb2e087562558ba10, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:33:43', '2020-10-13 11:33:54'),
(0xf28c1eed70cf42af901f4449560a7e19, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x27eafa1071fcc6fdc1c4ec2b84128eb13db7b9dd, '2020-10-13 11:33:54', '2020-10-13 11:33:56'),
(0xcec659682414406baaab2e67fcb55e10, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x27eafa1071fcc6fdc1c4ec2b84128eb13db7b9dd, '2020-10-13 11:33:56', '2020-10-13 11:34:26'),
(0xdd2107e38353457094c0cda3701fc4b4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:34:26', '2020-10-13 11:36:58'),
(0xb1623e23c3e846fb8a6c48bb4bad6373, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:36:58', '2020-10-13 11:38:00'),
(0xe9d0fae5cd9a472489a14897f0785240, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x1ac81b22cba5be41cc6fb5c4a807b47a12968259, '2020-10-13 11:38:00', '2020-10-13 11:38:00'),
(0x5f43ae8ab1f94851ab19100d4bed6d7a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x226e33efb200bf60a14f6741be168cc885e553c1, 0x119a000f8261c4afcc4e6285f893a6f0a2c4f365, '2020-10-13 11:38:04', '2020-10-13 11:38:09'),
(0x1c7094ca6e124835a03983523a4abfc0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:44:08', '2020-10-13 11:44:16'),
(0xe9b0ca649bf04d8fa6bd5c333ec5a7ca, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:44:19', '2020-10-13 11:53:36'),
(0x3c7a935a646747aa9de6c2a72fe1451e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xcfe408fc59930130662794382e042171d3b3f1f4, '2020-10-13 11:53:36', '2020-10-13 11:53:37'),
(0x6944ce57215142f1a065c36cc16300c4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-13 11:53:44', '2020-10-13 11:53:46'),
(0xcd776405877942eb8d9b4df4834cc2bc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x800e007bdcdf6bcdbcf0a14d97181b53491b9676, '2020-10-13 11:55:03', '2020-10-13 11:55:03'),
(0x3600fa6e49ac456ba2487b5bf4c9506e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x1699c7ad35d1f4e6291a4132382a96baec3cd01b, 0x800e007bdcdf6bcdbcf0a14d97181b53491b9676, '2020-10-13 11:55:03', '2020-10-13 11:55:05'),
(0xf30d2798972646eba3b293c61e919a79, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 11:55:06', '2020-10-13 11:55:08'),
(0x5072c3ad25b44e1281d203f25fc838dd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x1ac81b22cba5be41cc6fb5c4a807b47a12968259, '2020-10-13 11:55:08', '2020-10-13 11:55:08'),
(0x070cde5713734efcb2005da702c2c3fb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x67eff0eb97b128030a50eddb8faed9930d3ac6e3, 0xccf469608f4284ee8dd4bfe5c428b10bf48961fb, '2020-10-13 11:55:14', '2020-10-13 11:55:22'),
(0xf3b5910c20d74395bf478e1c3ce8a0cc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x63b21617542c04c778901b9cfe8aa5d957b13d2a, 0xd8fbd2ab47972ed3545d07c8c82ca91825576945, '2020-10-13 11:55:28', '2020-10-13 11:55:42'),
(0x8becfba8f9c94cc9b1826def2ff2b9a4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 12:07:10', '2020-10-13 12:07:16'),
(0xbaafbf88dcf345b08aead12e3407ec5f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb19bc5bc712fc7be51df71173b4472559fecc02d, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-13 12:07:16', '2020-10-13 12:07:17'),
(0xd8f1b3a8553549eda4f5db5931da736f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-13 12:07:17', '2020-10-13 12:42:28'),
(0x808b1891e2a140d0844785190c383143, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-13 12:42:28', '2020-10-13 12:42:29'),
(0x5ec85aecefc9478c8f80ddd7da300db0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-13 12:42:33', '2020-10-13 12:42:33'),
(0x2f1d7743001947288c271ccaf10988b2, 0x4f496ad0637241ab8ef1005cfdfe806d, 0x63b21617542c04c778901b9cfe8aa5d957b13d2a, 0xd8fbd2ab47972ed3545d07c8c82ca91825576945, '2020-10-13 12:42:53', '2020-10-13 12:42:59'),
(0xad434e54612e484995198d36c445d672, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x63b21617542c04c778901b9cfe8aa5d957b13d2a, 0xd8fbd2ab47972ed3545d07c8c82ca91825576945, '2020-10-13 13:51:19', '2020-10-13 13:52:29'),
(0xbcc0d293d9b14eefb1cbff79cdfd4eb7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-13 13:52:29', '2020-10-13 13:52:33'),
(0x4de6bf394c6d4a38b21583ce4193531c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 13:52:34', '2020-10-13 13:52:40'),
(0x129adcd4cabc49b48f8ce051df55804c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 13:52:40', '2020-10-13 13:52:42'),
(0xce615ff2030f41868d8e52c2f303c0e4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-13 13:52:42', '2020-10-13 13:52:43'),
(0x9657176f8053418fa12957b59db0adfe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xcbbf38d75ad227a369d449d849c3aad64a55ef94, 0xdcf31c26f6b25c6a47f5240d9cc7bc6db8081e32, '2020-10-13 13:52:43', '2020-10-13 13:52:44'),
(0x7ba21a54a03b44b9b96b5141829178f5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xce8d6b18c57515d647a7cc1c55dab37332435f93, 0x82e5eb4784176be79b1677bc7869a9a31c359605, '2020-10-13 13:52:44', '2020-10-13 13:52:46'),
(0x1763487391424ce2b189aa8668858043, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 13:53:13', '2020-10-13 13:55:24'),
(0x45853fa802c4432cac2f9b3bcf5cd37f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x1ac81b22cba5be41cc6fb5c4a807b47a12968259, '2020-10-13 13:55:24', '2020-10-13 13:55:25'),
(0xe49bb57257994dbb8ea59001f5049a42, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x7473662d7f5a340bf55e5df69a06f18b6bf8c2a0, 0x1099b8ab782de16da3fb792b0d89b119d20107d9, '2020-10-13 13:55:29', '2020-10-13 13:55:34'),
(0x4597ff41f8b04869812f487e7603283b, 0x2a1beb6b739b46adacc1da06476db4b6, 0x844d4bc730dd848f678ec6376d890d5ca915b71b, 0x436ef1f445e23fa7718d1fde9166715837738b3e, '2020-10-13 13:55:34', '2020-10-13 15:44:54'),
(0x35673956a4ee45539fca901d14bd0233, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x844d4bc730dd848f678ec6376d890d5ca915b71b, 0x436ef1f445e23fa7718d1fde9166715837738b3e, '2020-10-13 15:59:55', '2020-10-13 16:13:43'),
(0x12be53b841804a0cb52bd7c0554a3ff4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 16:13:43', '2020-10-13 16:13:44'),
(0xf2febf020d424593b0f3cc2378ed6411, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 16:13:44', '2020-10-13 16:13:50'),
(0x54a4b4d8ec5e472ba22542b5053e5847, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 16:13:51', '2020-10-13 16:13:58'),
(0x4ddf2286ca4148a791bd264e149580c2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 16:13:58', '2020-10-13 16:25:45'),
(0x7b4c8d8284c64709b1aef79822b3e088, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 16:25:49', '2020-10-13 16:51:45'),
(0x48e534fbdd2840eb9ad4c4fc2f8e393f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 16:51:45', '2020-10-13 17:00:45'),
(0x7109cff5d0094c64838a0aaca8a924d8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:00:45', '2020-10-13 17:09:27'),
(0x5cc05388d0864363b16200117f002539, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6e0113addbdd2ebb3ddc46728405e6dcf0f2d935, '2020-10-13 17:09:27', '2020-10-13 17:09:28'),
(0xbef8c0e1446d4c45986a01fa8fdb1c7b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x6616ba4379c9ea562f66c85042999c5ebd1eb411, 0x679cc31f316e6574b693b95998937698fb146a50, '2020-10-13 17:09:34', '2020-10-13 17:09:35'),
(0x03e3f43a79b04648a347316a5c868936, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x9beda3a834701ef71bc14bd9158f937f617ad233, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-13 17:10:07', '2020-10-13 17:10:08'),
(0xe8ef998b9de547fa98e2380ba4e4c241, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x7a3f3c66380fde73a139e1e429e483357d85fbf3, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-13 17:29:35', '2020-10-13 17:29:36'),
(0x4281672035b043a3b0a3d4ed0bd51d5b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 17:41:45', '2020-10-13 17:41:47'),
(0xc79c0ed07f3a424498a8f55b68c925c7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:41:47', '2020-10-13 17:41:53'),
(0xa3e17ae777034416a42646ca6d3b6946, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:41:53', '2020-10-13 17:42:19'),
(0xa78ae812fa784edc8e2b3829027fdade, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xd7eb5c8537cd440127aab9e0c849d9b2f385c080, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:42:19', '2020-10-13 17:42:20'),
(0x7b7cd608518b4263a67345a134b08bd1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:42:20', '2020-10-13 17:43:01'),
(0xfa3024548a5d46598f86d2e9647376ad, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x230ca5b0a175b53ee536705a85736de46df9db1a, 0xf2c4f95791b8c18f234cb3583930b65b9e574a81, '2020-10-13 17:43:01', '2020-10-13 17:43:02'),
(0x6cfaa7793a3e4211b8c13eb3e9ad9a82, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf2c4f95791b8c18f234cb3583930b65b9e574a81, '2020-10-13 17:43:02', '2020-10-13 17:43:28'),
(0x3cdf09ee2eea492e82fcb94f18fe225d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x230ca5b0a175b53ee536705a85736de46df9db1a, 0xf2c4f95791b8c18f234cb3583930b65b9e574a81, '2020-10-13 17:43:28', '2020-10-13 17:43:30'),
(0xe06becbec4694e9c87f09e3a835eb0c6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf2c4f95791b8c18f234cb3583930b65b9e574a81, '2020-10-13 17:43:30', '2020-10-13 17:43:32'),
(0xccbf86a7818346b492708a12c7539a78, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:43:32', '2020-10-13 17:43:33'),
(0x0ff4696da67047ce84c45481c09f7fb4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:43:33', '2020-10-13 17:44:42'),
(0x5a14bbbd00e448cca62495ce9acaf7ce, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x39e372a9f8c38a6f9a60ee8252ee530bcb25ac42, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:44:42', '2020-10-13 17:44:48'),
(0x5fedc205327b42e9baf744a609875a65, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:44:48', '2020-10-13 17:45:04'),
(0x03557bcacfdd4f7ca272cddc70f07008, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x39e372a9f8c38a6f9a60ee8252ee530bcb25ac42, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:45:04', '2020-10-13 17:45:06'),
(0x1b62b8e5ed1841b5b822b1decb85fb7c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x2b2d0f367a795db526639957ef2353844b082420, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:45:06', '2020-10-13 17:45:06'),
(0x8d51d93a510e43b0a52a1c032085d566, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:45:06', '2020-10-13 17:45:15'),
(0x97f1b74c733246a783ea9b6d8cae854c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x39e372a9f8c38a6f9a60ee8252ee530bcb25ac42, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:45:15', '2020-10-13 17:45:32'),
(0x475218c3bcd649828778b884db159f72, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:45:32', '2020-10-13 17:45:36'),
(0x224f6a767a1042a5af231d2a10577ef3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:45:36', '2020-10-13 17:45:50'),
(0x5cb74d3044f4453ab295753892c832be, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xa36890402c9aadaa656cdc2333870781ddd88210, '2020-10-13 17:45:50', '2020-10-13 17:45:51'),
(0xa6f694a785124ef09362307be7b40bbe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x44469c8e6a8ce12b2e627b535a18e0d19a05e89d, 0x9f35c91c81ab205d6e16291c131ee0926267e7d8, '2020-10-13 17:45:51', '2020-10-13 17:45:52'),
(0xdca421c7667b4e019cd7216e36d20c81, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 17:46:00', '2020-10-13 18:04:18'),
(0x81246834d54c4319a217750fbf05bafa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:04:18', '2020-10-13 18:04:19'),
(0x31fc24dc9db940ae8ee0ae0cd3270a30, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:04:19', '2020-10-13 18:04:20'),
(0x6208a0edebf74a6e8e786454e23c7b00, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xda75f8a0b609b09b8ed1c1dc274e2908a0e46ff6, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:04:20', '2020-10-13 18:04:22'),
(0x188b16206e9f4f6fa990ef11f29c0855, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:05:10', '2020-10-13 18:05:33'),
(0x3839f3cda1864e14a514957e6f348753, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-13 18:05:33', '2020-10-13 18:05:33'),
(0x4282374e4ba346bcb29710b75b94ee3e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:05:39', '2020-10-13 18:05:44'),
(0x5d5159dcacec43ec8d2a9412e11b899b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:05:44', '2020-10-13 18:05:45'),
(0x97cda037690740d3b575adc623fd6bbb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb19bc5bc712fc7be51df71173b4472559fecc02d, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:05:45', '2020-10-13 18:05:46'),
(0x77d7d7d7d5f847a282f2103a6b584134, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-13 18:05:46', '2020-10-13 18:06:11'),
(0x110f433fc6cc47c3b9bcc2972aca61c9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x3b8cb9e7220530d21a74e9f1935af122390c5bac, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-13 18:06:11', '2020-10-13 18:06:12'),
(0xfb94972905594edb84c681eb00532424, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x420142fc6e82ba27caae0371fecda6feec752208, 0x8535673745bdcc0ec99a3e445134faa149d5a693, '2020-10-13 18:06:43', '2020-10-13 18:06:48'),
(0x9bf0b22252624748aae218f633a5e075, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x3b8cb9e7220530d21a74e9f1935af122390c5bac, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-13 18:06:48', '2020-10-13 18:06:49'),
(0xabeb71c20b6c4f15b5ce5abe337f6709, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x476d88d2be83d176a2bfcba780052504ebb4169a, 0x679b712ebe3683c19c6120f8863bc957d359b65c, '2020-10-13 18:07:17', '2020-10-13 18:07:18'),
(0xa8d53d261cff4685ac48d2bb961c16c0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x476d88d2be83d176a2bfcba780052504ebb4169a, 0x6c9de158d75edd363b3a135f31157d88d1bddd90, '2020-10-13 18:07:18', '2020-10-13 18:07:19'),
(0xa522d36dbfc8457087bb1b97d43688d5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c9de158d75edd363b3a135f31157d88d1bddd90, '2020-10-13 18:07:19', '2020-10-13 18:07:27'),
(0xa025c827c7c04039b5a1e2ff5df409a4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x842b183458ff92a7b494973e4b098e1d8011c941, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:07:55', '2020-10-13 18:07:55'),
(0x0a4f536b826840ca9af21c9b2cfaa4e5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:07:55', '2020-10-13 18:08:12'),
(0xa4c3c1cfd4804a10972e79bc78147485, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x9675c3d0c8bab9ddcaef7d18fe9f06e6f3445f73, '2020-10-13 18:08:12', '2020-10-13 18:08:14'),
(0x7ff4caaec75643b8965847af8988dcfd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xc0ea2c7e25b9117b9692a862308b7e9b341294e8, 0xc08d70c870d2ab4f85a529a64aa96b624a632a4d, '2020-10-13 18:09:11', '2020-10-13 18:09:12'),
(0x439067deaf204752a5768c7f738a4b5c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:18:54', '2020-10-13 18:19:27'),
(0xca6619ac463c4dda92eb871dca2d49ca, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:19:28', '2020-10-13 18:20:54'),
(0x03c90aafdba742d9a22c83664a5f5261, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:20:55', '2020-10-13 18:20:57'),
(0xf2e9a6881b4a412aaa25ec0ff45ae47a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:20:59', '2020-10-13 18:21:05'),
(0x99190931b0b1424d8a55b5f501b6c870, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:21:06', '2020-10-13 18:21:31'),
(0x7476bb830bb94ec4ab53e2e0fd1206ed, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 18:21:32', '2020-10-13 19:32:58'),
(0xc4e2ebef6ed9455c8796731f5c07fcca, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 19:32:58', '2020-10-13 19:33:09'),
(0xbbbf327daab54e05aa0778bcc79332c8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:09', '2020-10-13 19:33:10'),
(0x62ebe2b159b942c1860c53f36e17bb89, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:10', '2020-10-13 19:33:12'),
(0xdae34db92ebe412fab8b6632e49f65cd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:12', '2020-10-13 19:33:13'),
(0xf2cb05328e0d4c2cb7b59f976a08a6d5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:13', '2020-10-13 19:33:15'),
(0x55abfb65aa964650a1d0af7624c54c84, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:15', '2020-10-13 19:33:17'),
(0x00279fe3ef634660979331f91ad1600a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:17', '2020-10-13 19:33:19'),
(0xdc44f11004924dca9b418729e2760013, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:19', '2020-10-13 19:33:20'),
(0x829bbda596634d84a55c1c717b654dcb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:20', '2020-10-13 19:33:22');
INSERT INTO `WebInfo` (`Guid`, `WindowGuid`, `UrlHash`, `CaptionHash`, `Started`, `Stopped`) VALUES
(0xd9180e3c9b214cf4a6257ed45ff488ae, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:22', '2020-10-13 19:33:23'),
(0x88d3d05d225c45cfa83ea3f69efa29d3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:23', '2020-10-13 19:33:25'),
(0x3afefb9d54bd4671a0aae1dde801f671, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:25', '2020-10-13 19:33:26'),
(0xedc51c33eb0b4c6e8f634478e7a81913, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:26', '2020-10-13 19:33:30'),
(0xfb5a73f5301b43c9b9eb1c006c3a9971, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:30', '2020-10-13 19:33:32'),
(0x8ab4a728b488402cb86e0c13ae248b1b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:32', '2020-10-13 19:33:33'),
(0xa93ffe246e854455a265c7efe0dbfabd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:33', '2020-10-13 19:33:35'),
(0x3f11e238d0f74c8e9b123ec913f3fc07, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:35', '2020-10-13 19:33:37'),
(0x3bf93f52d1e64d33b1c509dc1d2855c4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:37', '2020-10-13 19:33:38'),
(0xe910c9a579964f46a382966aae98ade2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:38', '2020-10-13 19:33:40'),
(0x1f30c9d5cbc645db948385ef88be0d55, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:40', '2020-10-13 19:33:41'),
(0x64790a0a892b4af9a6cabcc6d9e97ed0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:41', '2020-10-13 19:33:43'),
(0x25133c287fef40ba85dd1887eb70cd37, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:43', '2020-10-13 19:33:44'),
(0x0aed7a99a666459a90dc55d98363465d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:44', '2020-10-13 19:33:46'),
(0x8865099f3f474300af20a3cfbe749985, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:46', '2020-10-13 19:33:47'),
(0x879a6ef7626c48a2a3bc2d16f24ee244, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:47', '2020-10-13 19:33:49'),
(0xf79133d4f1514d229da0d09c637a1d97, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:49', '2020-10-13 19:33:50'),
(0x975a391213374cc69cfdf65ea3ecd6ec, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:50', '2020-10-13 19:33:52'),
(0x0af44b012cf84c3395611434e6a67d24, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:52', '2020-10-13 19:33:53'),
(0xb5988629e20749a288ad850fdb6f8861, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:53', '2020-10-13 19:33:55'),
(0x972226cfbfb44267a02ec1b14c406465, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:55', '2020-10-13 19:33:56'),
(0x817102cbcb5e4b2b8a9d945b97290d97, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:56', '2020-10-13 19:33:58'),
(0xc28df4f7efc9482c98b8ed86c30cdd30, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:33:58', '2020-10-13 19:33:59'),
(0x789d561db01749ffba8c61493ad6c10a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:33:59', '2020-10-13 19:34:01'),
(0xf576a4fff133461f9250aba6383c6539, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:01', '2020-10-13 19:34:02'),
(0x5dc08a6253264c5aa345df954660b22d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:02', '2020-10-13 19:34:04'),
(0x599990bb8c67428aa18e696b65a40cb3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:04', '2020-10-13 19:34:05'),
(0x78e144f3c4a9451abcee5e968c4fca76, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:05', '2020-10-13 19:34:07'),
(0xac974255c0ed4b18bf0b94ce7993e173, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:07', '2020-10-13 19:34:08'),
(0x2d9fcd6afb9c4d9e96dfab7923ef7e79, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:08', '2020-10-13 19:34:10'),
(0xfc4b4eec8e644750954fd32ec29658d1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:10', '2020-10-13 19:34:11'),
(0xb004462dc3b5491388e7a8f8d0274177, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:11', '2020-10-13 19:34:13'),
(0x9ee5e13564ba4f32b0067ca9809b7435, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:13', '2020-10-13 19:34:14'),
(0xd460d10441124e61b66bc799b2116b93, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:14', '2020-10-13 19:34:16'),
(0x96416f72c9c34e5dbd2d2cf50d863f29, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:16', '2020-10-13 19:34:17'),
(0x70b31c2556264d859e857ad047a7a296, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:17', '2020-10-13 19:34:18'),
(0xacf77be365d84d508645b7eb4112face, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:18', '2020-10-13 19:34:20'),
(0x82589b1a9d6b4352acecc8703e504e1c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:20', '2020-10-13 19:34:21'),
(0x259ef32e1f6f4badaeebd8df2c677a19, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:21', '2020-10-13 19:34:23'),
(0x0e65bd00829d4239b24c1f8a9429d160, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:23', '2020-10-13 19:34:24'),
(0x2f15b70f637d48099aebc8b07d3f0648, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:24', '2020-10-13 19:34:26'),
(0x4f9564ff240e4df78c38873e0e2e9d10, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:26', '2020-10-13 19:34:27'),
(0x54ed1d7594c1460bb88cde4da3fd8b6a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:27', '2020-10-13 19:34:29'),
(0x3ca8eef8747644ecbbb484b9310faf68, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:29', '2020-10-13 19:34:30'),
(0x5c710c516a244a74868318022474f5f7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:30', '2020-10-13 19:34:32'),
(0x6fe0d4fd2a9d42a98389009cfacbff04, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:32', '2020-10-13 19:34:33'),
(0xc8e3e5dfa8bf4b51ad25b69acf9dd104, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:33', '2020-10-13 19:34:35'),
(0x7620cb7cf4ca413abb2f21d6ff8b28c2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:35', '2020-10-13 19:34:36'),
(0xaab4d420388040db864d59378deb682b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:36', '2020-10-13 19:34:38'),
(0x87ab28015cd842c6b71239604595eb77, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:38', '2020-10-13 19:34:39'),
(0xca82767ef9fe492b886b0bd3f6630e28, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:39', '2020-10-13 19:34:41'),
(0x897fe9409f2947f5a570af7bb2bc709c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:41', '2020-10-13 19:34:42'),
(0x43fa0f48486b4dc9b6a5c79da5a60009, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:42', '2020-10-13 19:34:44'),
(0x6010ba4e7fda4ebc98db9ba4e1a90597, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:44', '2020-10-13 19:34:45'),
(0xddc0deba4abc4e7aa3bb210b8aa069ac, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:45', '2020-10-13 19:34:47'),
(0x70f324766b74453da0f9c443021ebad2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:47', '2020-10-13 19:34:48'),
(0x1462bb19f59c4b96b7d27262adeffd5a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:48', '2020-10-13 19:34:50'),
(0x690075eb48d241a4bc1e330c10869c09, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:50', '2020-10-13 19:34:51'),
(0x712f45da11684d4ba965f9533d6fe300, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:51', '2020-10-13 19:34:53'),
(0xe5caf9ad036c422c99f415a45894b4f1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:53', '2020-10-13 19:34:54'),
(0x0a5b372c38754a21a6882cde4a34d1c3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:54', '2020-10-13 19:34:56'),
(0x0cd94ee6431e40e18f0cea117171baa7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:56', '2020-10-13 19:34:57'),
(0x06976f42d3e643788e39442fff9fc130, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:34:57', '2020-10-13 19:34:59'),
(0x2b1e894297654412a7622ccfc52a593e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:34:59', '2020-10-13 19:35:00'),
(0x7652acd2e177436c8de2aec041917636, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:00', '2020-10-13 19:35:02'),
(0x631e242057704573866a6f1dd7d679d6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:02', '2020-10-13 19:35:03'),
(0xb6442192ad9a4b2db530c6477c4b45bc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:03', '2020-10-13 19:35:05'),
(0x5c86db524dde433b8bf314a910015335, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:05', '2020-10-13 19:35:06'),
(0xcaaf7aafe0714db1a64b74593f5ada0b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:06', '2020-10-13 19:35:08'),
(0x7692f89c17504c9981e9533a9ab16753, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:08', '2020-10-13 19:35:09'),
(0x85101877ce9d49e0b4e64a36c20cb5f6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:09', '2020-10-13 19:35:11'),
(0x0bc2ad2a0a794a0ba09bd3b314782267, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:11', '2020-10-13 19:35:12'),
(0x3d708cad36794d068b2dbafb697351d3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:12', '2020-10-13 19:35:14'),
(0x6bf1c0366ddf4d75898154c0defbd3fe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:14', '2020-10-13 19:35:15'),
(0x6843ac95eb91420c981f376886172066, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:15', '2020-10-13 19:35:17'),
(0xf3d10dc5753e40d6b595cc53f60ea0e6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:17', '2020-10-13 19:35:18'),
(0x33180cd4e63449ec9e6ba4fa3b02e522, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:18', '2020-10-13 19:35:20'),
(0x8d4b28c12527448bbee9543a94e8d409, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:20', '2020-10-13 19:35:21'),
(0xa2078946af7446ed94580aef31657fa2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:21', '2020-10-13 19:35:23'),
(0x25596e7df3e1455e8e91fa4e54458ba7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:23', '2020-10-13 19:35:28'),
(0x6d9456c1bb2d4c86b00a42802010daa3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:28', '2020-10-13 19:35:29'),
(0xa1adf2060f2e481ebdb5dab7ba001a9b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:29', '2020-10-13 19:35:30'),
(0x5ff4ed9ea4ca40c49ee8f81c7fee514b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:30', '2020-10-13 19:35:32'),
(0x29c16775d40240e6a00d015eb63d8ce3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:32', '2020-10-13 19:35:33'),
(0xc6a20dd00c984c8587f831451a2108bb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:33', '2020-10-13 19:35:35'),
(0xe37121d0caaf41178f7e477a13fa432b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:35', '2020-10-13 19:35:36'),
(0xec42cdc18d054626a59cff97e7510b2d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:36', '2020-10-13 19:35:38'),
(0x66f7b6b5ddbe4769b3479db725073df9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:38', '2020-10-13 19:35:39'),
(0xb717383abf8f40f9a30fbbd8bf4e973a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:39', '2020-10-13 19:35:41'),
(0x2becc70ebe7d425dbc70bec1e83a19e2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:41', '2020-10-13 19:35:42'),
(0xb1541798170646539c1038af55dadbe9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:42', '2020-10-13 19:35:45'),
(0x1f5c273e7890425ab46b43bf7a3c6882, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:45', '2020-10-13 19:35:45'),
(0xda285dc4837e496abacd1fd89f929047, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:45', '2020-10-13 19:35:47'),
(0xa4e88e3d1adf4f0b9da4b9ac76526e41, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:47', '2020-10-13 19:35:48'),
(0x5bc6bf70f6364613838756e523587c20, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:48', '2020-10-13 19:35:51'),
(0x183e51cbf38d415790a4ad00b49ea8b4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:51', '2020-10-13 19:35:51'),
(0x80ca35ce4fde4f1abfef22e2d054ea37, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:51', '2020-10-13 19:35:54'),
(0x2d016d85fb6d4bed9f53beeacb6abcd8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:54', '2020-10-13 19:35:55'),
(0x9c1584b73e7944aabaae8c7b13591091, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:55', '2020-10-13 19:35:57'),
(0xdd1c6d05a8f84a0295f1d9d763a76789, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:35:57', '2020-10-13 19:35:58'),
(0x3111dbbf82d443b1ad68e17f906c5c9c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:35:58', '2020-10-13 19:36:00'),
(0x4bb8e671ac494820bd2342c6cbb488d0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:00', '2020-10-13 19:36:01'),
(0xc7c23ccef5454054aa9659e1184371a8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:01', '2020-10-13 19:36:03'),
(0x33deb274739e4bb88e3211d99fae6349, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:03', '2020-10-13 19:36:04'),
(0xcf2ba149148d44abb47a7a1b3d9b71dc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:04', '2020-10-13 19:36:06'),
(0xc738584f82064c9a8f017faa6df5f212, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:06', '2020-10-13 19:36:07'),
(0xe903c0a902b748fa833daa2ec1ab7546, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:07', '2020-10-13 19:36:09'),
(0xead2080d1e2240f59f329de72f1a88a1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:09', '2020-10-13 19:36:10'),
(0x12957d02396546e08d8f1e5586a028bd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:10', '2020-10-13 19:36:11'),
(0xf0b1b66083034c10b7956785d4de39c7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:11', '2020-10-13 19:36:13'),
(0xedfae70d60fe4251acff1598504dccfa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:13', '2020-10-13 19:36:14'),
(0x8e18d37b6d8342069c53a546a34e27aa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:14', '2020-10-13 19:36:16'),
(0xa190400aa4c94967a475b2059a3e0c28, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:16', '2020-10-13 19:36:17'),
(0xf214ac388bed4f7aa5c85a7d268db7dc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:17', '2020-10-13 19:36:19'),
(0xa49416664d8d439d825de2ebcf9fd720, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:19', '2020-10-13 19:36:20'),
(0x7695458ea972430cbefbd4c98bbb55e0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:20', '2020-10-13 19:36:22'),
(0x9bed9b2ed35248eab9e082b2672d4fed, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:22', '2020-10-13 19:36:23'),
(0x97e555d8c40447d893f3f35d03ebb84a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:23', '2020-10-13 19:36:25'),
(0xade090056e704ce483c13e73634031da, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:25', '2020-10-13 19:36:26'),
(0x22b5ccf682dc4e499104420cf52415b2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:26', '2020-10-13 19:36:28'),
(0x5af8b78cf9b44e409ef4d9089f4a1dcf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:28', '2020-10-13 19:36:29'),
(0x81a43aceaf7143cca90c4df35948b6aa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:29', '2020-10-13 19:36:31'),
(0xc57a87156e5b4a02a39c20c64a153c47, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:31', '2020-10-13 19:36:32'),
(0x77446043ed96414c95e1c6d16e7c4964, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:32', '2020-10-13 19:36:34'),
(0x3dc1710833814e31becfac67bd6385a4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:34', '2020-10-13 19:36:35'),
(0x76dde794b4b641e7ab32c8e8e834cd32, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:35', '2020-10-13 19:36:37'),
(0xdfe1d3aa98bb4bbb94c42e88766c892b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:37', '2020-10-13 19:36:38'),
(0x60ec34bb57d54213a5ce94790adba2d9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:38', '2020-10-13 19:36:40'),
(0x21c3f377e17f4b7990227d4ad5e09c16, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:40', '2020-10-13 19:36:41'),
(0x28bd09cff324451fb580923e9e7abf54, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:41', '2020-10-13 19:36:43'),
(0x48dfd90c3d454fdcbf77d649b9ea047f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:43', '2020-10-13 19:36:44'),
(0xf4c858b8ec1145ae930497bfb53ff442, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:44', '2020-10-13 19:36:46'),
(0xe88b0388ce6d4120a2da326c40fe566f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:46', '2020-10-13 19:36:47'),
(0x70c5773d3be54c56932d6d06049a9e90, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:47', '2020-10-13 19:36:49'),
(0x259e81f81dfe41ee85be64ca9ef85b7b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:49', '2020-10-13 19:36:50'),
(0x1a19177016e14563ae0745bc18f6c4bd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:50', '2020-10-13 19:36:52'),
(0xf15a2c78174c44d9b8eb21785f74719a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:52', '2020-10-13 19:36:53'),
(0x25b8305b58e347068c4ec495dff7238c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:53', '2020-10-13 19:36:55'),
(0xffdce51a5bfa4f988b38f5d6552f4a28, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:55', '2020-10-13 19:36:56'),
(0x703af99f9d1147e3b7703d994e053031, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:56', '2020-10-13 19:36:58'),
(0xdbbdb7ca274845b08a330be02af40d24, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:36:58', '2020-10-13 19:36:59'),
(0xe4c85a7b36c94b2797a5d65470b152e2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:36:59', '2020-10-13 19:37:01'),
(0x3d0ebeaa8ff3446498f65aab83dbfb58, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:37:01', '2020-10-13 19:37:02'),
(0x2fde2d4aa7e74d09a149fe6e7695463e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:02', '2020-10-13 19:37:04'),
(0x82d2f84c97154d8d9c81ae001eab0352, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 19:37:04', '2020-10-13 19:37:05'),
(0x2717c219bb6c4888996801ad9a4ca3e1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:05', '2020-10-13 19:37:07'),
(0xe4f01a6424024274b78bbe2fd9ab882b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:07', '2020-10-13 19:37:12'),
(0xc45d6875f6fa4303a45533898bfed9fa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:12', '2020-10-13 19:37:13'),
(0xe7de8ee8dd794eacb46b1363629b21a1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:13', '2020-10-13 19:37:15'),
(0xde1bba4ef8a245f198f6bfa8899d7b05, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:15', '2020-10-13 19:37:16'),
(0x74259087fb41471b872f7ebf3991d20f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:16', '2020-10-13 19:37:18'),
(0x34a7890665b04ec585dcb42aae84d251, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:18', '2020-10-13 19:37:19'),
(0xeb5aa7003b98461cad54a155e1c156af, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:19', '2020-10-13 19:37:21'),
(0xe13c3f9301c64ebe9a5a1f4d3c7c7eed, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:21', '2020-10-13 19:37:22'),
(0x49abab53a3b347a08e6f2aaff8bcc48c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:22', '2020-10-13 19:37:24'),
(0xc0a4638ca47042d59a2a7ae92a0b11d5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:24', '2020-10-13 19:37:25'),
(0xcaaa7f6208f44d4cb1a62fcfb144f49b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:25', '2020-10-13 19:37:27'),
(0x39a72568a9e24d9ea03a57392a840246, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:27', '2020-10-13 19:37:28'),
(0x02b209ea8581431e9ac5f27b80c9f52b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:28', '2020-10-13 19:37:30'),
(0x68eabcc10ac14a06b8ed694342e3dd67, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:30', '2020-10-13 19:37:31'),
(0x0060508d377e4df1a4dc01ec09afe2e7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:31', '2020-10-13 19:37:33'),
(0x85bea3199dd04e42952cd9215a500a8e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:33', '2020-10-13 19:37:34'),
(0x331e498d8c1241a9ab97b6f8f66de396, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:34', '2020-10-13 19:37:36'),
(0xd214230c86d54bf2862f692f24353f4c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:36', '2020-10-13 19:37:37'),
(0xaf6369bbb7494546aac94bd89b63e97c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:37', '2020-10-13 19:37:39'),
(0x57217e3fc0a340ac8fc54a75a9fe79c5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:39', '2020-10-13 19:37:40'),
(0xb0d698fc9d51419f9561f8e6bc603684, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:40', '2020-10-13 19:37:42'),
(0xb5a4a5d0cd454b81bfbfb664b6eec197, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:42', '2020-10-13 19:37:43'),
(0x56259c105a3448ffa33701ac542950eb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:43', '2020-10-13 19:37:45'),
(0x0adab55dcabe4bff81e092e18124eca6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:45', '2020-10-13 19:37:46'),
(0x19d073da4aa946dbb4f1389b4803be52, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:46', '2020-10-13 19:37:48'),
(0x4a650ba86d8e4a4b9cdc9a75107ed437, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:48', '2020-10-13 19:37:49'),
(0x41732d667fba4c6e9a793e918231a0e6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:49', '2020-10-13 19:37:51'),
(0x2fc1c7107146487aa3ca2353aaf133b1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:51', '2020-10-13 19:37:52'),
(0x8402edb5fd1b4875ae9d9a16f62bd6bd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:52', '2020-10-13 19:37:54'),
(0x45fa1d5abe7b4922b3d87b64185485b4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:54', '2020-10-13 19:37:55'),
(0x6faf0b4723244ec495a1f324932c45ee, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:55', '2020-10-13 19:37:57'),
(0x2bce614cb383439a8e5960d81b0f7f90, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:37:57', '2020-10-13 19:37:58'),
(0x5af8b86424d84041b87da31c38da8c3d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:37:58', '2020-10-13 19:38:00'),
(0x8af27871914a40da81f6becc3d0fca05, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:00', '2020-10-13 19:38:01'),
(0xb8a45b14b979479fb6ee2bceda2dfea5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:01', '2020-10-13 19:38:03'),
(0xa9d448654c54450fbe75afc1293b122e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:03', '2020-10-13 19:38:04'),
(0x486770463841485c8a4aacde529b4fe8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:04', '2020-10-13 19:38:06'),
(0x8c4eb8b9d9fb483bb48c8aa393069efb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:06', '2020-10-13 19:38:07'),
(0xeba19907b1ef4a9fa53c09e2a9a4a08e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:07', '2020-10-13 19:38:09'),
(0xc3f020b4db5a461792be5387822ff409, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:09', '2020-10-13 19:38:10'),
(0xe58310a6aa8a49f6ab132ba7de300046, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:10', '2020-10-13 19:38:12'),
(0x7b276aee62864f81b2648ab76a1cfc21, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:12', '2020-10-13 19:38:13'),
(0xac85ee3281b144ec9581ba6bff1fddf2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:13', '2020-10-13 19:38:15'),
(0xd6cbd0fe8b8141f08fbd44beee59f9e4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:15', '2020-10-13 19:38:16'),
(0xed08f3ae4fcc455690b7d845b8e4744d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:16', '2020-10-13 19:38:18'),
(0x871fc5e1355141848f0d8da8e3dbe45c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:18', '2020-10-13 19:38:19'),
(0xb42c6c9d8c344103a897ab06c4783640, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:19', '2020-10-13 19:38:21'),
(0x661303e1d2df49838274a287bd1323c3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:21', '2020-10-13 19:38:22'),
(0x76b70b123cb84089a4a71e6b3c3781d8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:22', '2020-10-13 19:38:24'),
(0xaee061dde45c4b8eb92b22c43f2d36a0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:24', '2020-10-13 19:38:25'),
(0xb0c7bab3d3294ea39209f22bd8d4dd6e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:25', '2020-10-13 19:38:27'),
(0x235b20df5d104db1a46276ca415c8fb3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:27', '2020-10-13 19:38:28'),
(0xb4c28849befb4260b86356c1a44973ff, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:28', '2020-10-13 19:38:30'),
(0xda1c9f5856db4419a4b201d19c8bd47d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:30', '2020-10-13 19:38:31'),
(0x62889b0f96324fd6ab0bfd1f443fe152, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:31', '2020-10-13 19:38:33'),
(0xb5fdda8f11c24db3bafe9aa44b4c3e4b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:33', '2020-10-13 19:38:34'),
(0x1641460ef07443ee9a7a10501313916f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:34', '2020-10-13 19:38:36'),
(0xeb5c80dcadc04b81910503d82170af3b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:36', '2020-10-13 19:38:37'),
(0x9416ccd17d3749a4a980425b2b921ffe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:37', '2020-10-13 19:38:38'),
(0x1f4dea05bbdf477eb20637bc1574ab70, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:38', '2020-10-13 19:38:40'),
(0x79cb5815bd784309ad91a6c747bf8f30, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:40', '2020-10-13 19:38:42'),
(0xc3b6e74914a141f1adf80bff9a3fcc54, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:42', '2020-10-13 19:38:43'),
(0x36a5291cbd6e4e2da73ac3c73f251726, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:43', '2020-10-13 19:38:45'),
(0x1d04c30569074336ad5e64f1a9f97dfe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:45', '2020-10-13 19:38:46'),
(0x0f1d396b698448c7914273d88192b175, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:46', '2020-10-13 19:38:48'),
(0x4ec05e048aa14a43970d0ace70dea3c6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:48', '2020-10-13 19:38:49'),
(0x73e9c7165d2f4a5f88b2fc78bb611eea, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:49', '2020-10-13 19:38:50'),
(0xc2dfd23d3aab404fb4130e796628c80e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:50', '2020-10-13 19:38:52'),
(0x1cd49c6758b14f6dbc3b71d1d88ab747, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:52', '2020-10-13 19:38:54'),
(0x39adcd5762bc40e194c0fe959566d1fb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:54', '2020-10-13 19:38:56'),
(0x79b758bafb9e4f3d829681854ecfcb53, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:56', '2020-10-13 19:38:56'),
(0x9353a2573aca493bbe3d0b4c07df31c4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:38:56', '2020-10-13 19:38:59'),
(0x78cf6a35ae6d4932b0dcca55e4188bcf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:38:59', '2020-10-13 19:39:00'),
(0x6e8a1b1c25d148e9a63e389f33c220c0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:00', '2020-10-13 19:39:02'),
(0x2180f7e150e14505bbe9ed4f35934e6c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:02', '2020-10-13 19:39:03'),
(0x14fae55b31f740438f358666fc365a23, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:03', '2020-10-13 19:39:05'),
(0x435bcfa347ad4e06b158137352a22085, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:05', '2020-10-13 19:39:06'),
(0x0c8c9a70d9464e119eb96ec6abe3d5e3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:06', '2020-10-13 19:39:08'),
(0x6c6f7213c8ab45328dc1b4c3069a673a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:08', '2020-10-13 19:39:09'),
(0x56812981c1c049ddbe88cd246f992ab7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:09', '2020-10-13 19:39:11'),
(0x6931d3547d294ab3b8bbadc36f217d70, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:11', '2020-10-13 19:39:12'),
(0x0339ea0b9e5740b8af652e1a1e1ad8c0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:12', '2020-10-13 19:39:14'),
(0xe1d2846015f746a7922029d176fcf9ed, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:14', '2020-10-13 19:39:15'),
(0xc44008eaad6d4f59bab174bcddea9776, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:15', '2020-10-13 19:39:17'),
(0x56183410e8af44ba94a2619f89da0177, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:17', '2020-10-13 19:39:18'),
(0x5b263d3870ec4818956e153ee6ea1801, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:18', '2020-10-13 19:39:20'),
(0xb1d0e0feca244621b588d3be6afb5d3a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:20', '2020-10-13 19:39:21'),
(0x7155bab5e5d240538ad64c4278a6881b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:21', '2020-10-13 19:39:23'),
(0xf0867d86aa1a454fad9ed04038ca6603, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:23', '2020-10-13 19:39:24'),
(0x03c5991f19ab43ce95da8482d2a9faab, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:24', '2020-10-13 19:39:26'),
(0xdc5b884bbba94800b6171812e533ace2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:26', '2020-10-13 19:39:27'),
(0x157e54697e884d39b663ea8d1eec9bc4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:27', '2020-10-13 19:39:28'),
(0x82dee040ef7a4ad0983145c838128d3c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:28', '2020-10-13 19:39:30'),
(0x537ea6d8ae01437c9c0bc302e596f2f4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:30', '2020-10-13 19:39:32'),
(0x284ce337b8814c699bc72f298268ebda, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:32', '2020-10-13 19:39:33'),
(0x7ee5db3ac3884efe80c9cf6a5376fbb7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:33', '2020-10-13 19:39:35');
INSERT INTO `WebInfo` (`Guid`, `WindowGuid`, `UrlHash`, `CaptionHash`, `Started`, `Stopped`) VALUES
(0x9927c3523e37461da1b3e15d7b125687, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:35', '2020-10-13 19:39:36'),
(0x8247c9d5597749809f5441666f115bd5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:36', '2020-10-13 19:39:38'),
(0x39fb26a9e7fa4630a7ecf4639a4e2a1e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:38', '2020-10-13 19:39:39'),
(0x419ba7dd6b764a0a8ba6b95c87e550f7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:39', '2020-10-13 19:39:41'),
(0xeea689cd57e448a691cc6b163989c51e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:41', '2020-10-13 19:39:42'),
(0xf9625c7023314d0dbd6355cc812b38bb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:42', '2020-10-13 19:39:44'),
(0xb1d6ebf69e2e4d02a1a54cd7ddf07642, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:44', '2020-10-13 19:39:45'),
(0x7e8e07aeddb648838ccd4c698ceddc9c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:45', '2020-10-13 19:39:47'),
(0x659c8a043ef94012b45b599f791ae1f4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:47', '2020-10-13 19:39:48'),
(0xa7a6ea9537934e8d9f47531fbdf0f0b7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:48', '2020-10-13 19:39:50'),
(0xd766f4cac1164ad7911fd960b6065251, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:50', '2020-10-13 19:39:51'),
(0x5d9c0b8cde714b93aa788c2b91436223, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:51', '2020-10-13 19:39:53'),
(0xa72764ea089b499384195e9d0831c916, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:53', '2020-10-13 19:39:54'),
(0x6a4ff7296b0a42c6823fdea7af7e480c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:54', '2020-10-13 19:39:56'),
(0xd14d1448f9914023ade61131a3ecc590, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:56', '2020-10-13 19:39:57'),
(0xd215a8b1b1f94ed38d08155b70ec0fd6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:39:57', '2020-10-13 19:39:59'),
(0x29195dfb7c0c42ca8b1a371ec29d0d08, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:39:59', '2020-10-13 19:40:00'),
(0xbb359b6d94074d2f98566a0572a63274, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:00', '2020-10-13 19:40:02'),
(0x540168795fd54ae7b128d4fe63a17bd9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:02', '2020-10-13 19:40:03'),
(0xe43f6461147e452d96701e6ef5d782a6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:03', '2020-10-13 19:40:05'),
(0xfd95e065d34e41fcb2dd9be2cbcff05a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:05', '2020-10-13 19:40:06'),
(0xcbe2f1b767584e57a162ef1200d68351, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:06', '2020-10-13 19:40:08'),
(0xdfc5e28e19214563b6d57327aeeed025, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:08', '2020-10-13 19:40:09'),
(0xc7c4af81c9024dab91dfe714facf8838, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:09', '2020-10-13 19:40:11'),
(0xdf519c502cd645a4b12fee09ce43f816, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:11', '2020-10-13 19:40:12'),
(0x35b6c3fff07540aeaabc3d0aff27100e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:12', '2020-10-13 19:40:14'),
(0xe9d469ac7c8b4462bc6335055e809428, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:14', '2020-10-13 19:40:15'),
(0x9c9fab29d1de41ed92af78fefbde35f9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:15', '2020-10-13 19:40:17'),
(0x45428bb77ab84702b16de29c42dc3f51, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:17', '2020-10-13 19:40:18'),
(0x6ff125cdc1f443b5846bd9f2b28f9dfc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:18', '2020-10-13 19:40:20'),
(0xaa303908d56644ad91800b18f3b93f80, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:20', '2020-10-13 19:40:21'),
(0x7580d5338f534ad7af3cb4e09e537d49, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:21', '2020-10-13 19:40:23'),
(0x2f11dcca86584dd9ae0d768520cdb3ba, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:23', '2020-10-13 19:40:24'),
(0x91926ae4798b45c286f530f7b44e6c2c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:24', '2020-10-13 19:40:26'),
(0xb6a08264c94847608d0994941c04aac2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:26', '2020-10-13 19:40:27'),
(0xbe86247441bb4b39a138cbc4d3a4f468, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:27', '2020-10-13 19:40:29'),
(0x175be90d64944af5bc5788040907350f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:29', '2020-10-13 19:40:30'),
(0xd169e2c6cd554a8496a04b0eba0e2786, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:30', '2020-10-13 19:40:32'),
(0x68616a1fa279426ead8b7c6030c24f7c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:32', '2020-10-13 19:40:33'),
(0xb282d7bb64ca450b97690d3680744a9d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:33', '2020-10-13 19:40:35'),
(0x7d5b55a70eea4766b94b1e54235ed3e4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:35', '2020-10-13 19:40:36'),
(0xf8fb948b63884de09be8c2b7d32ac536, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:36', '2020-10-13 19:40:38'),
(0x3b0a64c1427345b080410ed336d55e79, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:38', '2020-10-13 19:40:39'),
(0x1ca116941911447ea956274c6d2c1038, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:39', '2020-10-13 19:40:41'),
(0x5b657b1ca7694aa1898cdb87824032af, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:41', '2020-10-13 19:40:42'),
(0x0c96308902ef4416a1ee592cb58e5d4b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:42', '2020-10-13 19:40:44'),
(0x8bad86d4000349b993920c2ed9d4072b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:44', '2020-10-13 19:40:45'),
(0x43ae207d53074b908a0d98f182cf74d4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:45', '2020-10-13 19:40:47'),
(0x37aba92f19c246ed96dc675d5451b3d4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:47', '2020-10-13 19:40:48'),
(0xc006776bc15b494086b25dd546a2fd26, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:48', '2020-10-13 19:40:50'),
(0x15957d9d1e1243b095ca7547a4c6ad94, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:50', '2020-10-13 19:40:51'),
(0xae208f3a3b8c49f988507100e61567b0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:51', '2020-10-13 19:40:53'),
(0xc68c2d0c993540cba08590bcb8ee3aa3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:53', '2020-10-13 19:40:54'),
(0x31c464c03f614e48b78bc6190b441168, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:54', '2020-10-13 19:40:56'),
(0xe60b9530825e45f38762f5d776969f39, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:56', '2020-10-13 19:40:57'),
(0xd8615bcca3e541bdb775c8d8d5097717, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:40:57', '2020-10-13 19:40:59'),
(0x38336ba10b8d427199a5b9f657c71604, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:40:59', '2020-10-13 19:41:00'),
(0x5109e4bc3cb04af4bde6ff8f9f8b176f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:00', '2020-10-13 19:41:01'),
(0x169bd9ac5e2a434aa197b65a2fa80528, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:01', '2020-10-13 19:41:03'),
(0xd49a90b05af24baeb984083af1945c15, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:03', '2020-10-13 19:41:04'),
(0x779a599277264c85975be42d29056e78, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:04', '2020-10-13 19:41:06'),
(0x50bec405ec994a5b90406b3b9c13ade7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:06', '2020-10-13 19:41:07'),
(0xb01aee84512a4f6ba9fd6497800fe422, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:07', '2020-10-13 19:41:09'),
(0xb3a32ad1dd094c269f443966ec1a92b0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:09', '2020-10-13 19:41:10'),
(0x8551765419774c4cbcc38f9a033d23fb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:10', '2020-10-13 19:41:12'),
(0x40cbcc6fef6449d7bee6fd694fc6aff9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:12', '2020-10-13 19:41:13'),
(0xf11386bfbd3c40558de74a017a3f1696, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:13', '2020-10-13 19:41:15'),
(0xa0b682e9a25b447e917a9e260f78d71c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:15', '2020-10-13 19:41:16'),
(0xecf465d47b82416ba29a8ae363137705, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:16', '2020-10-13 19:41:18'),
(0xf426182939ff464d92975ce54d6fd4be, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:18', '2020-10-13 19:41:19'),
(0x557d0800b08b4249a98ce87e4bce878c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:19', '2020-10-13 19:41:21'),
(0x8843eae6dd9f45d1826d100ac1b44e20, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:21', '2020-10-13 19:41:22'),
(0x09888900024242f1a36b4b645cba11e8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:22', '2020-10-13 19:41:24'),
(0xe3427c9d87aa4e06b7f31d625943e252, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:24', '2020-10-13 19:41:25'),
(0xe7333faf05414452bcb85d3269e2cfe5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:25', '2020-10-13 19:41:27'),
(0x257850c707794f0a891a93a75cc7b260, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:27', '2020-10-13 19:41:28'),
(0x0e19e9abcb46469fa020af9e2ca4a195, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:28', '2020-10-13 19:41:33'),
(0xfb910bc477074cd5bfa7dbc407349276, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:33', '2020-10-13 19:41:34'),
(0xb80beae8cc24492584af9642be5c5a60, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:34', '2020-10-13 19:41:36'),
(0xb8b0414181454aa482cc3f3b183312cb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:36', '2020-10-13 19:41:37'),
(0x0c99c69a2ef34481ae37cb686d89e97d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:37', '2020-10-13 19:41:39'),
(0x06da3480d4564d7a95db0af8314c8f19, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:39', '2020-10-13 19:41:40'),
(0x221a1d482f0e40b89ab129977d4e3c79, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:40', '2020-10-13 19:41:42'),
(0x2257f60bf2fb42e7a651db9d8fb27840, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:42', '2020-10-13 19:41:43'),
(0xe82c614f042a4ae382218c611178688e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:43', '2020-10-13 19:41:45'),
(0x963a247a0f514b238242136b0678c152, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:45', '2020-10-13 19:41:46'),
(0x940a31af227e4d8990b2b9b76e5b1292, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:46', '2020-10-13 19:41:48'),
(0xba1ba5f78952442e88e282dbd8ff14b0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:48', '2020-10-13 19:41:49'),
(0x0a116b8dde524e0891d6267d0266a2fb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:49', '2020-10-13 19:41:51'),
(0x8a237f88d598408f92455227630c3d11, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:51', '2020-10-13 19:41:52'),
(0x52833d9508b649e4b546da974777f2fe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:52', '2020-10-13 19:41:54'),
(0x0f946a050d51480bb8e17acd04381856, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:54', '2020-10-13 19:41:55'),
(0x8fe904f766374e48a999b42cd5baea69, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:55', '2020-10-13 19:41:57'),
(0x1795e1c8c0614c1da76933b3ac4c643d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:41:57', '2020-10-13 19:41:58'),
(0x1ee497d9bfb143bca190781ff700b114, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:41:58', '2020-10-13 19:42:00'),
(0x6009eebf562b446db39c8cb30159c4ac, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:00', '2020-10-13 19:42:02'),
(0x4b69a942ceb4485a9497a89acd98e5fa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:02', '2020-10-13 19:42:04'),
(0x4ee26e7fde0246c49940b7e3e3641c95, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:04', '2020-10-13 19:42:05'),
(0x0b94e0be982b4eac8b538266599c9ccd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:05', '2020-10-13 19:42:07'),
(0x5b826396738549a2b4c729aa24d37c6c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:07', '2020-10-13 19:42:08'),
(0x53f7e72d2a4f4fbbbe2918839cf41126, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:08', '2020-10-13 19:42:10'),
(0x12946b4d66864bd2ade95d5c02140d2b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:10', '2020-10-13 19:42:11'),
(0xbf9bd1ecbbea4a72b79d26787e39c978, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:11', '2020-10-13 19:42:13'),
(0x239b8472295a4cbcbf43ac9f128b9c5b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:13', '2020-10-13 19:42:14'),
(0x743a57d3fd1241f09b381c6ba8ca987b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:14', '2020-10-13 19:42:16'),
(0x7ed0230cee4d45b9a34c1e3deb9a850f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:16', '2020-10-13 19:42:17'),
(0xafc694c56c4943df959255186e9a9f89, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:17', '2020-10-13 19:42:19'),
(0x61eb6fdd40b34262b3cff59803c002a5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:19', '2020-10-13 19:42:20'),
(0xd2c258174dc54bcd9a37166cddc201db, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:20', '2020-10-13 19:42:22'),
(0x024e60f2dc8e43d38abe1bc569cbdc18, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:22', '2020-10-13 19:42:23'),
(0x89b2f5541bfc45b7a1120a24f10c8ee7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:23', '2020-10-13 19:42:25'),
(0x4007dfee3d9a4c5ea67f6286dfe9ee66, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:25', '2020-10-13 19:42:26'),
(0xec56232130684ef1b598396c6c3874e9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:26', '2020-10-13 19:42:27'),
(0xe5ba9ba6a7c546af8b40e249512b2de3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:27', '2020-10-13 19:42:29'),
(0xf39e0b5d214d4b57aa65e2c6ee920dc0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:29', '2020-10-13 19:42:30'),
(0x323750d2deea4f70bb595475433296a5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:30', '2020-10-13 19:42:32'),
(0x41216743f4a44ab19ce5ec3ff2205846, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:32', '2020-10-13 19:42:33'),
(0x302b616be163455091578b043b662686, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:33', '2020-10-13 19:42:35'),
(0xf1e7c0ab1fbf4390a86cfba3c4e39101, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:35', '2020-10-13 19:42:36'),
(0x48f7eea171ca40b39903b47960fe1820, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:36', '2020-10-13 19:42:38'),
(0x2d7b517d3ef647acb6d9b81f580f1f8a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:38', '2020-10-13 19:42:39'),
(0xf1289ee4cb2143518769a34e5f8c4b18, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:39', '2020-10-13 19:42:41'),
(0x8d18c573aeb94718904f068e1970eaa3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:41', '2020-10-13 19:42:42'),
(0xee70b9f34aea428a913d390d4c1a1d5d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:42', '2020-10-13 19:42:44'),
(0xeaebb65b1ecd45dfbfdd9daeb17e33bd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:44', '2020-10-13 19:42:45'),
(0x43c9d24ed6474a72b3d6aa5d553c86e6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:45', '2020-10-13 19:42:47'),
(0xc5294c9d12784a6fa97f99ad20f306a7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:47', '2020-10-13 19:42:48'),
(0x832e6878d23649ce94800433619b745b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:48', '2020-10-13 19:42:50'),
(0xed2fda0ef21546eca9910458619e6ac4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:50', '2020-10-13 19:42:51'),
(0x8744e378f5da4a7db4f3d4de11ddc7f0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:51', '2020-10-13 19:42:53'),
(0xb05eb93215544b6ba2b7678bc8c5c5ce, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:53', '2020-10-13 19:42:54'),
(0x8291358dece5411db3d0c6a3b1539116, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:54', '2020-10-13 19:42:56'),
(0x67eee9f920bc46dfad2fabb25b5f9318, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:56', '2020-10-13 19:42:57'),
(0x7801fa21fc9e4c02982f5545ee5062ee, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:42:57', '2020-10-13 19:42:59'),
(0x8eaf462f08434a3a86c38df96eaa94e4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:42:59', '2020-10-13 19:43:00'),
(0x765790fbdc5b4f999ada14b9d5c2f0be, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:00', '2020-10-13 19:43:02'),
(0x66f41e73ad714247a06c49d6151a3892, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:02', '2020-10-13 19:43:03'),
(0x1188f49da35748f0ba3306af233610a3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:03', '2020-10-13 19:43:05'),
(0x99b64d11e6ce43fb8b686cbd11e6e721, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:05', '2020-10-13 19:43:06'),
(0xe4f392a645bd4686802fec0f799ba52b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:06', '2020-10-13 19:43:08'),
(0x7fc9f0e7548b470097f147f6df7093e6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:08', '2020-10-13 19:43:09'),
(0x796e9db748a245b398946d64d59ad0fe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:09', '2020-10-13 19:43:11'),
(0x7a4cdfbb62af4eb4b113d05961e300b6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:11', '2020-10-13 19:43:12'),
(0xd640150487ff4178a6f26be04670a5f3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:12', '2020-10-13 19:43:14'),
(0xbf4b25d03df94958bda16e64ac88f42c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:14', '2020-10-13 19:43:15'),
(0xb8064ea4d78641ca8a38f14af290810a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:15', '2020-10-13 19:43:17'),
(0xb309f83d003f41c391618d058485c96d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:17', '2020-10-13 19:43:18'),
(0xe13da09fccc044ceb03df754edda8a3d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:18', '2020-10-13 19:43:20'),
(0x31cd6e10d4434f048a2fb5b8f76a3a3b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:20', '2020-10-13 19:43:21'),
(0xcbf2e723d8f84874a2016b5d9670ce83, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:21', '2020-10-13 19:43:23'),
(0x9455aa0d995e49bb81727f8e13a85656, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:23', '2020-10-13 19:43:24'),
(0xdc9f5a7285f149bc91ee70b16c256b3b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:24', '2020-10-13 19:43:26'),
(0xcccc4665d1264523a73222378b42ece8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:26', '2020-10-13 19:43:27'),
(0xd1d68f0d646544eeafb9c612d7f332a1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:27', '2020-10-13 19:43:29'),
(0x511d493569f847cebcf9d2c4bf7f8ea8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:29', '2020-10-13 19:43:30'),
(0x6f3a07b4c0874438a64654aa1f4e1b08, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:30', '2020-10-13 19:43:32'),
(0x708a9f27e089487a818dfcab970badbf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:32', '2020-10-13 19:43:33'),
(0x723bc8485ed34237ac1e1febc9e39f07, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:33', '2020-10-13 19:43:35'),
(0x3db08dcf97b94060b04e5b7b4515f99a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:35', '2020-10-13 19:43:36'),
(0x0d58478a0a44436d8ae1e2d134c81511, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:36', '2020-10-13 19:43:38'),
(0x4c9181f140d84e1c8ffe699f013a4c09, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:38', '2020-10-13 19:43:39'),
(0x021db9f38bab4cde94845b019de5b02f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:39', '2020-10-13 19:43:41'),
(0xfb5cb9a7cac8490baa396f0961754ae1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:41', '2020-10-13 19:43:42'),
(0x72f871f0cf104bcebe60444f12b846d7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:42', '2020-10-13 19:43:44'),
(0x26df622779c444eab23a5561df874329, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:44', '2020-10-13 19:43:45'),
(0x5627a9baa10844e0a272239214729fc1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:45', '2020-10-13 19:43:47'),
(0xe4aac270ba4e42a49c0027332d3611ff, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:47', '2020-10-13 19:43:48'),
(0x2df47f83adfa4b8999dd73b464975b9b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:48', '2020-10-13 19:43:53'),
(0x2d088bcdde3a48a5bffcb9b9393a98d4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:53', '2020-10-13 19:43:54'),
(0x095c101a4bcc4ecb93a3dcd81df64c1b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:54', '2020-10-13 19:43:56'),
(0x4edd68ff3e9b46049fb1fbd493543644, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:56', '2020-10-13 19:43:57'),
(0x3cb7448b6aaa48afb9ec1ee8139b6b62, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:43:57', '2020-10-13 19:43:59'),
(0xfa0373abded34d18bde22e5d0248bc47, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:43:59', '2020-10-13 19:44:00'),
(0x10828749fbe04fc7bbfa79ddc5f63bf5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:00', '2020-10-13 19:44:02'),
(0x100bcd387df94271a896dc1f972aae96, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:02', '2020-10-13 19:44:03'),
(0xa39f8af20245416581cca0dc54d9281a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:03', '2020-10-13 19:44:05'),
(0x8c2137b8d1fa48eea1fdc21da2cafdbd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:05', '2020-10-13 19:44:06'),
(0x9d710be95d3447658b169d4512ca8f72, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:06', '2020-10-13 19:44:08'),
(0x8138313cc31c4d6f8c38cc8cefbd44b5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:08', '2020-10-13 19:44:09'),
(0x92378f803e054390b2a74729088ee1e7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:09', '2020-10-13 19:44:11'),
(0x450a34cde5a44282b01b7888609e8c0a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:11', '2020-10-13 19:44:12'),
(0x1d68cd807d5a4913ac34a944847526e3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:12', '2020-10-13 19:44:14'),
(0xa6fccf1b70044d539585e7f4132ebb00, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:14', '2020-10-13 19:44:15'),
(0x9f46c0c5a68b4795969dafb60cfff75e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:15', '2020-10-13 19:44:16'),
(0x12d4f914ebd64e2790ada7e139ac9b29, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:16', '2020-10-13 19:44:18'),
(0x08b218c820ea4595a3a9b1ce611a869f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:18', '2020-10-13 19:44:20'),
(0xf470f6362e9f42fe9baefbb3d6008fae, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:20', '2020-10-13 19:44:21'),
(0x72df7779f09b43d393be589a38ce9fdd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:21', '2020-10-13 19:44:22'),
(0x0646c94a7f124c61848c3c1ba44bb15a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:22', '2020-10-13 19:44:24'),
(0x0dd86de539c2459a8041b27d075fe9a1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:24', '2020-10-13 19:44:25'),
(0x1823520f6d2b460e93227eb9bde78d47, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:25', '2020-10-13 19:44:27'),
(0xa68623ff75c84f54be3fb874376ccbab, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:27', '2020-10-13 19:44:29'),
(0x7678d0bbca83406e82fb66b605b3cf1c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:29', '2020-10-13 19:44:30'),
(0x52639220c70e48d0a9160ba3f970e94d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:30', '2020-10-13 19:44:31'),
(0xd61f4d69ddc64f56ba936ab3661928cb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:31', '2020-10-13 19:44:33'),
(0x6471e3fa5c7d45328f742c973e141d84, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:33', '2020-10-13 19:44:34'),
(0x6baab7bfc95d4b6bad8dcdf52ef7ccd0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:34', '2020-10-13 19:44:37'),
(0x3ce5b76759fd47bba9927bf15e34734e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:37', '2020-10-13 19:44:38'),
(0x6e1719027682453487284d84c46f39d5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:38', '2020-10-13 19:44:39'),
(0xbbfb2669bea1482b9dce575c61eb17be, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:39', '2020-10-13 19:44:41'),
(0x10336f6fa6d349969d6affe9d7c5851a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:41', '2020-10-13 19:44:43'),
(0xf78ba8d49a304360ab531ea95fd5c0cd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:43', '2020-10-13 19:44:44'),
(0x951dfa16b5ec4216a8158983566133a9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:44', '2020-10-13 19:44:46'),
(0xb97fdd9c4f174a57a6cb60cff3969160, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:46', '2020-10-13 19:44:47'),
(0xfd20c700b2b64f128959060dc9bd96ac, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:47', '2020-10-13 19:44:49'),
(0x6b0a783e72734aff9be0ad61f394bc1f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:49', '2020-10-13 19:44:50'),
(0x0ec84d6d0a524139a61bb24ec9ef9fd8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:50', '2020-10-13 19:44:52'),
(0x94e453af8e43405ca6c879708a75f10b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:52', '2020-10-13 19:44:53'),
(0xc58d17ee61fb4bc98ce4838cde1c4615, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:53', '2020-10-13 19:44:55'),
(0x9f1a5fdd683b48a390a74c6c9efc9821, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:55', '2020-10-13 19:44:56'),
(0x2fa41f2f21494d9d950cfe245ff5f45d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:56', '2020-10-13 19:44:58'),
(0x560e1f15737d4add94630fd10fa3efde, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:44:58', '2020-10-13 19:44:59'),
(0x55a84a9bdcfc4af79c1e70275d088649, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:44:59', '2020-10-13 19:45:01'),
(0xa5b18994954b4ef1801479bd4975cb57, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:01', '2020-10-13 19:45:02'),
(0x87a39864d2644f95aa0b7401cafbaaeb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:02', '2020-10-13 19:45:04'),
(0x1433823aaba248699209a23b2184564d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:04', '2020-10-13 19:45:05'),
(0xee7aa71c175446729afab9ae55bdb571, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:05', '2020-10-13 19:45:07'),
(0xa4af41fea9b6429c9284d9734ad93466, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:07', '2020-10-13 19:45:08'),
(0xb0e2d437dd8b48d58a86d71b92655098, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:08', '2020-10-13 19:45:10'),
(0x4d8e2259c86b4be2818d8573163332f9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:10', '2020-10-13 19:45:11'),
(0x1c0e355196834e4aa4defe8a7d2b5146, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:11', '2020-10-13 19:45:13'),
(0x3092768e299843bbb6ba226d2b85685a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:13', '2020-10-13 19:45:14'),
(0x7991a0b2a6bf415a90a8f8188fe0894b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:14', '2020-10-13 19:45:16'),
(0xf39866a6385c4c3c99840eb3db6f0be5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:16', '2020-10-13 19:45:17'),
(0xfbbaba6729f546fc845ccbcebd823f6b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:17', '2020-10-13 19:45:19'),
(0x5f1629cfd9a3481c9f352ca47ef982a3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:19', '2020-10-13 19:45:20'),
(0x964b5b3513c84ccfa9e87e4da523df4e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:20', '2020-10-13 19:45:22'),
(0x4c2334b2deeb42bd9f3a79c9045044f2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:22', '2020-10-13 19:45:23'),
(0xf6d549d8c4f44bdf9d40ca5f6c83277a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:23', '2020-10-13 19:45:25'),
(0xc534ccce5d284a69bc37d0c4095b7e1b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:25', '2020-10-13 19:45:26'),
(0x0dd4ccd195ba4606a42609005dca320a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:26', '2020-10-13 19:45:28'),
(0x2553b294bfac415bafc0064179fe305e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:28', '2020-10-13 19:45:29'),
(0xb7d157d41a624ab884472a5774430b43, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:29', '2020-10-13 19:45:31'),
(0x6459b9d2d4954596879be896be8f3e6e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:31', '2020-10-13 19:45:32'),
(0x51d325787fac4ff59bb4a55aa67cc125, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:32', '2020-10-13 19:45:34'),
(0x04aaf1e82b1446e2b24c3102062aa1d1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:34', '2020-10-13 19:45:35'),
(0xe598684f2d1a45e5b6dd2ee55f958037, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:35', '2020-10-13 19:45:37'),
(0x393da94222eb47dca6177690bbb8f05b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:37', '2020-10-13 19:45:38'),
(0x616c3d24f7634e7da0cae11aa0a41f62, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:38', '2020-10-13 19:45:40'),
(0x3f2d3472176248208564a4945fa921cb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:40', '2020-10-13 19:45:41'),
(0x6bf073911a674d0892bd026644fb8f4c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:41', '2020-10-13 19:45:43'),
(0xe702273dcb29426fa5b1ec639ab2d39c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:43', '2020-10-13 19:45:44');
INSERT INTO `WebInfo` (`Guid`, `WindowGuid`, `UrlHash`, `CaptionHash`, `Started`, `Stopped`) VALUES
(0x4bbcdda075c34c4fb6a9c4161ceb9728, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:44', '2020-10-13 19:45:45'),
(0x13c34ba930f94a858ca405acdc448634, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:45', '2020-10-13 19:45:47'),
(0x3a55d202e0a348c7b444c4b23b9c7c09, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:47', '2020-10-13 19:45:49'),
(0x03916d9e4389439cb20c085e62371b7d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:49', '2020-10-13 19:45:50'),
(0x89ba716faf4d44b3a2896c67fd93e8ef, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:50', '2020-10-13 19:45:52'),
(0x10d0788123214ebf860382016a6e96bd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:52', '2020-10-13 19:45:53'),
(0xcb09fa8340044423be3b33ec0c19d656, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:53', '2020-10-13 19:45:55'),
(0x1a7095ad4b814c429f6be0feeb9344de, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:55', '2020-10-13 19:45:56'),
(0x0f6e40b2dafd40cdb942eba07c43ef2f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:56', '2020-10-13 19:45:58'),
(0x11126ce7a8584bb8aa94f12c2b303e64, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:45:58', '2020-10-13 19:45:59'),
(0x8fdd85ad71234b02afae05abaf85bfe9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:45:59', '2020-10-13 19:46:01'),
(0xe70a6bbf573544c1b4575de0850b12fd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:01', '2020-10-13 19:46:02'),
(0x799510c966114ee7abafb53b9aa1d9dd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:02', '2020-10-13 19:46:04'),
(0xa9f7572be5544a1f87409278a20c671c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:04', '2020-10-13 19:46:05'),
(0xb4a225fcc8834a5b8ad9f6146ac44be8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:05', '2020-10-13 19:46:07'),
(0x7124eb43467444a0b18995c1da47612f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:07', '2020-10-13 19:46:08'),
(0xc162396ff668450381fab42d7205c12e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:08', '2020-10-13 19:46:10'),
(0xca00d585660f40d7a0933db6a61f24cc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:10', '2020-10-13 19:46:11'),
(0xe79d81cb093a420b876be59bcc26d22f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:11', '2020-10-13 19:46:13'),
(0xd864288e27ab4c4c8e94c31b9660522d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:13', '2020-10-13 19:46:14'),
(0x643a54b71dfa4cdabaac653aca9fd218, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:14', '2020-10-13 19:46:16'),
(0x96e2946675b74150b5f54eeb21f235c8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:16', '2020-10-13 19:46:17'),
(0xc04d3ce631fb45619825c6ddc072b28e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:17', '2020-10-13 19:46:19'),
(0x639cdb431832409680d460f3e5b3652a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:19', '2020-10-13 19:46:20'),
(0xf66f74dd22a946f4a355b1b313544d22, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:20', '2020-10-13 19:46:22'),
(0xcaa4251eb3f146dfb72b8adb00864901, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:22', '2020-10-13 19:46:23'),
(0x219df4ea15fd4edc9e4e0bf5fd871aa8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:23', '2020-10-13 19:46:25'),
(0x93b32f4fefd24e58a4f4ef552dd1e173, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:25', '2020-10-13 19:46:26'),
(0x28bff91d3fb24935bf2a3523633580d4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:26', '2020-10-13 19:46:28'),
(0x0633717a429648c2872a0d0bc6c20805, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:28', '2020-10-13 19:46:29'),
(0x4e0cb580687a4fe49db012bad3340599, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:29', '2020-10-13 19:46:31'),
(0x528eb1415b34442b8762f56359e6c6b1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:31', '2020-10-13 19:46:32'),
(0xf1420e9c5ae045b9b0e71965dafe630b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:32', '2020-10-13 19:46:34'),
(0xfa39123e404a43699da98de4a2194d79, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:34', '2020-10-13 19:46:35'),
(0xb7a0e094a2bd4431af0746fe1904704a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:35', '2020-10-13 19:46:37'),
(0xdc3f2ea171744b7bbc9b62ade9b49aef, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:37', '2020-10-13 19:46:38'),
(0xa1a5827b0b8c4cb9a26dcdd3469a20a0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:38', '2020-10-13 19:46:40'),
(0xc41a87ca99154377a4183bc85ebee2a6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:40', '2020-10-13 19:46:41'),
(0x7f5278f8afe74a3685474f83c272c0af, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:41', '2020-10-13 19:46:42'),
(0x22740cfb5c164c68ada21bf178e90396, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:42', '2020-10-13 19:46:44'),
(0xadf7bcabb4bf43cea025c7f138773337, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:44', '2020-10-13 19:46:45'),
(0xa54bd679393b46b99bc7a7749274074c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:45', '2020-10-13 19:46:47'),
(0x373ee88d038a410c8e35c7f31787ee56, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:47', '2020-10-13 19:46:48'),
(0x05ddec707b5b449e8e30f0b7a348d624, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:48', '2020-10-13 19:46:50'),
(0x51b0f40352444f87923b8b4761699095, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:50', '2020-10-13 19:46:51'),
(0x5ee32e9631054235a6de91295f9ee0ac, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:51', '2020-10-13 19:46:53'),
(0xbfc1bc9a0de8449884a6e5af4583946d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:53', '2020-10-13 19:46:54'),
(0x91bc2166efe04676bede2e0c007e9dea, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:54', '2020-10-13 19:46:56'),
(0x3580dd45d13f4e0cb8e2064752eaca5d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:56', '2020-10-13 19:46:57'),
(0xf8eeaea4e0744e02913c5812b31f3b09, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:46:57', '2020-10-13 19:46:59'),
(0xef8ce7a9899a43fd82bbf2255fa472c5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:46:59', '2020-10-13 19:47:00'),
(0x5325edc722f044d2b7b0118e618fc3c1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:00', '2020-10-13 19:47:02'),
(0x401aacff2236422997f1aae6f0cdeea9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:02', '2020-10-13 19:47:03'),
(0xa598925dc3234d659fe49e6329e175f0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:03', '2020-10-13 19:47:05'),
(0xa17c6d975fa4407b860d9fc80e8323e1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:05', '2020-10-13 19:47:06'),
(0xd1c481f8de2f4a91af46419b1bae0e36, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:06', '2020-10-13 19:47:08'),
(0x416a86c0ba3f40eaba8d04299f87f4f6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:08', '2020-10-13 19:47:09'),
(0x00ab2bb3869140f788045b63a61d769e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:09', '2020-10-13 19:47:11'),
(0x7043361f97be46caa7508a602986b699, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:11', '2020-10-13 19:47:12'),
(0x95dcb56274fd49cdbd71a17a85f15d62, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:12', '2020-10-13 19:47:14'),
(0x6f8ec08e58da4a958a40dac09447e962, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:14', '2020-10-13 19:47:15'),
(0x38c7fb64d48d484f831d9e13ea57f1b4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:15', '2020-10-13 19:47:17'),
(0xc63020fab6864877bc1c688df090497f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:17', '2020-10-13 19:47:18'),
(0xc819fe68805c49a4b92bea1f1717031e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:18', '2020-10-13 19:47:20'),
(0xa03a7df7d4e74cdebf623513bb9e6be1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:20', '2020-10-13 19:47:21'),
(0x672c067adb484f9590408826a87981a3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:21', '2020-10-13 19:47:23'),
(0x8ed19eacc4b84c488c06b9e61e905458, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:23', '2020-10-13 19:47:24'),
(0xe8310046914c493f845d54208b3a0153, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:24', '2020-10-13 19:47:26'),
(0x042d36a4a5b44668b7966ecf948b1866, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:26', '2020-10-13 19:47:27'),
(0x286a4c3cda234cc1b10b917f28043421, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:27', '2020-10-13 19:47:29'),
(0xf1ca6845b2ae4cd5a0bb8a7030f26107, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:29', '2020-10-13 19:47:31'),
(0xcf910592556a43149ca0947081a64cba, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:31', '2020-10-13 19:47:35'),
(0xd1c1ed1ae19241b7b491504981a059e3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:35', '2020-10-13 19:47:36'),
(0xef69005c36bd41ad8f19118630524819, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:36', '2020-10-13 19:47:38'),
(0x557cb883d2ee4df1b102439e9e06ebf0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:38', '2020-10-13 19:47:39'),
(0x3e469973621e43acb3f9750662210b6c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:39', '2020-10-13 19:47:41'),
(0x1986b6fd25c6451f9a396e95f92bd207, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:41', '2020-10-13 19:47:42'),
(0x62e984bafe924d06861b4d80b332acaa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:42', '2020-10-13 19:47:44'),
(0x2c750d45ae6042e6aa1f52d327db86d8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:44', '2020-10-13 19:47:45'),
(0xd4ad5caabdc24d5a8502c7970f10fb9d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:45', '2020-10-13 19:47:48'),
(0x91be9ae157904670a656fb11b5f6c4d5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:48', '2020-10-13 19:47:49'),
(0x7727280ece5d435498523e65e0529f7f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:49', '2020-10-13 19:47:51'),
(0xa8a76d2802b940beade1473c530f8cd2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:51', '2020-10-13 19:47:51'),
(0x86957feb087a402e97f892ebeb3e1ac7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:51', '2020-10-13 19:47:54'),
(0x9ab1e006d895499ab018263108d9f42a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:54', '2020-10-13 19:47:55'),
(0x7b0cd32b41904c479c57dfd0e8f37502, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:55', '2020-10-13 19:47:57'),
(0x517b1bf96d494665bc71591b82fb50e2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:47:57', '2020-10-13 19:47:58'),
(0x7f242bf405af49e3a9170cc3f514b6de, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:47:58', '2020-10-13 19:48:00'),
(0x641c3c89927e44e6adec7b22466847d9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:00', '2020-10-13 19:48:01'),
(0xcf7488ffe15e438c80e3fd3f023ccf79, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:01', '2020-10-13 19:48:03'),
(0xcda8f003e124489eb6b4563c117131dd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:03', '2020-10-13 19:48:04'),
(0xa3f741af777d41f2842839945f2cd94b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:04', '2020-10-13 19:48:06'),
(0x9c97d7e1c0d449b29c401a8f5049413b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:06', '2020-10-13 19:48:07'),
(0x753c4731f1d540c6baa2cb2f9f2add8d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:07', '2020-10-13 19:48:09'),
(0x5d5fc511beab4d85bf4d8db847e0bdda, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:09', '2020-10-13 19:48:10'),
(0x41b5a27d25db49f3b54626b236bce8fe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:10', '2020-10-13 19:48:12'),
(0x103fef4e15af414dab1fc80251b75afb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:12', '2020-10-13 19:48:13'),
(0x627dc963c3bc44d895bb158f1c5cb92e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:13', '2020-10-13 19:48:14'),
(0x9e8822f268194e4095bccc1654c1e23d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:14', '2020-10-13 19:48:16'),
(0xc4f4e63b9b784fae80d13e6681282929, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:16', '2020-10-13 19:48:17'),
(0x33572ee1f45f435ab0eea1521ef86c30, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:17', '2020-10-13 19:48:19'),
(0x80b4cd57d3ab44d6b263dad55031b839, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:19', '2020-10-13 19:48:20'),
(0x655c4b82ac114b6c87cafa201e840dde, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:20', '2020-10-13 19:48:22'),
(0xe7d2a0759f724900a60234692b7b0414, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:22', '2020-10-13 19:48:23'),
(0xdb57b24f7e554c679ee0cd2b5c287703, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:23', '2020-10-13 19:48:25'),
(0xb854bcfdf8ef4778955c64de5042396e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:25', '2020-10-13 19:48:26'),
(0x3b148bfad92c448d815517ea1e9c1aad, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:26', '2020-10-13 19:48:28'),
(0xcdcd4d2a029443ebba63e1b4cd49d5d5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:28', '2020-10-13 19:48:29'),
(0x447b880588664f35afe2d7d81cd38f89, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:29', '2020-10-13 19:48:31'),
(0x36c52685a5fd4d94b5dcf70c015ac2a1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:31', '2020-10-13 19:48:32'),
(0xd0deb6638dc7433ba30c0b99b8129aaa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:32', '2020-10-13 19:48:34'),
(0x9f167646f2114f3d84a6fbcb450ff54f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:34', '2020-10-13 19:48:35'),
(0x3ad10a4668a441dda59b25646cb9737d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:35', '2020-10-13 19:48:37'),
(0x97eabc7265704bd183d29a038c9e7398, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:37', '2020-10-13 19:48:38'),
(0xcfe762c9a93f4167b236cbaf1f192496, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:38', '2020-10-13 19:48:40'),
(0x99b4a788fdd848bdb5a3e013807df94e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:40', '2020-10-13 19:48:41'),
(0xc4aba628168f429fa27cf3393b1325f3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:41', '2020-10-13 19:48:43'),
(0x023d73bae87047f18f131be9dfd2be1e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:43', '2020-10-13 19:48:44'),
(0x6576bde28b8f43a290fb0c17b62ca913, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:44', '2020-10-13 19:48:46'),
(0xd6af62b7eb3c4448ac95cae79505d0bb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:46', '2020-10-13 19:48:47'),
(0xdf7c00b42f6740869a1af6beb6b6d62a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:47', '2020-10-13 19:48:49'),
(0x3f1d6c8ad8b24c359aab1f9ab1b29310, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:49', '2020-10-13 19:48:50'),
(0x444cd6a6ffbe49e9b2705e434c41e5ac, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:50', '2020-10-13 19:48:52'),
(0x605daf582b6140a1905989e177cf06e0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:52', '2020-10-13 19:48:53'),
(0x6c8fa76cddbd4157b58aa79e8e350bcc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:53', '2020-10-13 19:48:55'),
(0xcd99e23de8284d6495c6cfa14eee20e4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:55', '2020-10-13 19:48:56'),
(0x8c960500d0c24a85aff96c585baa1b82, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:56', '2020-10-13 19:48:58'),
(0xf2b0bae38fb2434cb06ac630aae9fe16, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:48:58', '2020-10-13 19:48:59'),
(0x70f2bbb03c0a48b89109a5360a3042bc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:48:59', '2020-10-13 19:49:01'),
(0x4b579343a1c44399bb1e09ba596a2729, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:01', '2020-10-13 19:49:02'),
(0x075904e5b80c433aa90a779ad621ee0f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:02', '2020-10-13 19:49:04'),
(0x8bd1d44e6cc0403cb0c83aa0e4637d61, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:04', '2020-10-13 19:49:05'),
(0x4af6bfa392a549d8ac4b36d1e08a091c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:05', '2020-10-13 19:49:07'),
(0x73f610c9902a4007bfe0ceece2ec895b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:07', '2020-10-13 19:49:08'),
(0xf65bb4804f3540efb4bcfd4f8358dc2b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:08', '2020-10-13 19:49:10'),
(0x56fc0c11c13e4364a1e54b063f0de4fe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:10', '2020-10-13 19:49:11'),
(0xe1dfad38525641068face3c24f719f95, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:11', '2020-10-13 19:49:13'),
(0xf2339d07103a4b49a7d833080479fe8e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:13', '2020-10-13 19:49:14'),
(0x1ffba5354d1242ef81af5719bd4a005d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:14', '2020-10-13 19:49:16'),
(0xb3ea5e0e8b3a4674b2a55e0756a0dcb4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:16', '2020-10-13 19:49:17'),
(0xba61df379dea4854bb051f816597bdcf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:17', '2020-10-13 19:49:19'),
(0xfad5474c5c6b428895c57a36494023e5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:19', '2020-10-13 19:49:20'),
(0xcf27fc3965cd4c8ba21113f7dfc7359d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:20', '2020-10-13 19:49:22'),
(0x86900d0a314f4e9ea2caa8783c1e31b3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:22', '2020-10-13 19:49:23'),
(0xabb4fab700084642a647b557065e8693, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:23', '2020-10-13 19:49:25'),
(0xa44722a9c79841aca7cc9ce6a9268a19, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:25', '2020-10-13 19:49:26'),
(0x1bca65aea50e4e259c25dfd53d4ae3a7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:26', '2020-10-13 19:49:28'),
(0xa7af373581a045ed8253b77f6312c369, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:28', '2020-10-13 19:49:29'),
(0x49c5aed483104b0287b6aa1cf32772d4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:29', '2020-10-13 19:49:31'),
(0x0e351c5073c9478c9db23d1ecc3a096a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:31', '2020-10-13 19:49:32'),
(0xd425ceb4ac434bf8928e2e4acde288a0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:32', '2020-10-13 19:49:34'),
(0xa01deb0651bb43e79bbb8c1d51aaa917, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:34', '2020-10-13 19:49:35'),
(0x466676d715ef41a0ab01d6f64d8a1521, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:35', '2020-10-13 19:49:37'),
(0x57db3c6aa69541709ec6e87a24a89aea, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:37', '2020-10-13 19:49:38'),
(0xc437e32c626e4edbb16486f0098a00b7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:38', '2020-10-13 19:49:40'),
(0x2ae27a1d7aec4a1092094dccbd96a3c2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:40', '2020-10-13 19:49:41'),
(0xb769d932f3a149e28d7e096ac2cb0b51, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:41', '2020-10-13 19:49:43'),
(0xabd1dee38896467bb95c080307462f33, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:43', '2020-10-13 19:49:44'),
(0xacc9d56baa3b462a9958ef27978dabc9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:44', '2020-10-13 19:49:46'),
(0xddcea750b1dc4a02a27b33b9117b43a1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:46', '2020-10-13 19:49:47'),
(0xf3714605b7524bb6bf2aa3a91981d546, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:47', '2020-10-13 19:49:49'),
(0x90382c26fcb14d2c949689ab6ef13a54, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:49', '2020-10-13 19:49:50'),
(0xe454992c62a149439ecb5ce471d6574b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:50', '2020-10-13 19:49:52'),
(0xa4a31a47f9794a71b105878c93791021, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:52', '2020-10-13 19:49:53'),
(0xb6da57ac60074ab687de0adf3d813ebf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:53', '2020-10-13 19:49:55'),
(0xc2e60ca5f2aa49bab9f2cae804e1975c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:55', '2020-10-13 19:49:56'),
(0x5218d12a33cd497e93c21e6287b1e957, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:56', '2020-10-13 19:49:58'),
(0xf8b64f3b460845c98ce08c6f551ba9b4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:49:58', '2020-10-13 19:49:59'),
(0x58936afccfed42598dcd93598179216c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:49:59', '2020-10-13 19:50:01'),
(0xe4e423b0742048b4b2285b3dfaccb235, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:01', '2020-10-13 19:50:02'),
(0x703320bfe5b8433ea3673f424451d513, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:02', '2020-10-13 19:50:04'),
(0xd6c7c379b85341c99f45abef3137979f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:04', '2020-10-13 19:50:05'),
(0xfc98ad2b1c544194b5926a70634ba59e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:05', '2020-10-13 19:50:07'),
(0xf250eccaa1804900a6134b9db5bc3f35, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:07', '2020-10-13 19:50:08'),
(0x9afdb2e33924465285ec14fab5bdc00f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:08', '2020-10-13 19:50:10'),
(0xad3389f98e29456cb9e39172ff9a7a4b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:10', '2020-10-13 19:50:11'),
(0x2317a5147a7e443b93536d1633cde296, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:11', '2020-10-13 19:50:13'),
(0x093d687eb07749e1a1221ba932508771, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:13', '2020-10-13 19:50:14'),
(0xb670c36266274f11977ccf318d390610, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:14', '2020-10-13 19:50:16'),
(0xdcac8ae3ab364356ac6bc6fbad777366, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:16', '2020-10-13 19:50:17'),
(0xa5134020c25a4043b2e92cc39af2ee99, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:17', '2020-10-13 19:50:19'),
(0xf3c194bf991a48c9aee043949ab85145, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:19', '2020-10-13 19:50:20'),
(0xa90ae2d6bdbf4578b0ae2d770bc0b880, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:20', '2020-10-13 19:50:21'),
(0x14617de088094285b88518e8e74714c0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:21', '2020-10-13 19:50:23'),
(0x326b040b616a4f97a9317db0cbabb09b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:23', '2020-10-13 19:50:24'),
(0x5ddec00630f445939c0b2f6e4f0abbb5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:24', '2020-10-13 19:50:26'),
(0x2343c311a3de47f7a6dd2158e40cea29, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:26', '2020-10-13 19:50:27'),
(0xaea7b0a52f3d4b619b23397c1309fe19, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:27', '2020-10-13 19:50:29'),
(0x59e450802ba7470bab1b7438b73624ae, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:29', '2020-10-13 19:50:30'),
(0x9946968b2ea94a248b3a16fb400fa19d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:30', '2020-10-13 19:50:32'),
(0xa171eb7646ec4ce38e0c1208ab5b8597, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:32', '2020-10-13 19:50:33'),
(0xf6c155dad3ba4fc0bb0acbcfc555015f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:33', '2020-10-13 19:50:35'),
(0x9f33b59b9506469aa739bfd7d1fe2506, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:35', '2020-10-13 19:50:36'),
(0x2751c3bbf4c8455d912e98ffd190fafa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:36', '2020-10-13 19:50:38'),
(0xfeb723462aaa48059e18f15a73031b39, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:38', '2020-10-13 19:50:39'),
(0x343ca2e5d8f44222ad2d39d075d19669, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:39', '2020-10-13 19:50:41'),
(0x44fc3f0ea47145969cce3c7cc5737397, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:41', '2020-10-13 19:50:42'),
(0x0a946f7d6aea4565b15464eb63d9205d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:42', '2020-10-13 19:50:44'),
(0xf3142a48661047b58f9c7374adfed23a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:44', '2020-10-13 19:50:46'),
(0x7c4024a598574d0495dcc6ef26492595, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:46', '2020-10-13 19:50:48'),
(0x1cb4fafbb37b4e50b50c8342c2b9fa80, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:48', '2020-10-13 19:50:48'),
(0x2d151094dfab497baec0f0ed6f335863, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:48', '2020-10-13 19:50:50'),
(0x02a6d9fac7364a50802aa61a89f03dcf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:50', '2020-10-13 19:50:52'),
(0xade50daccd9c49c3a9f4c8a6a8473bf9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:52', '2020-10-13 19:50:54'),
(0xa353a5d674a140a493706829c56bddf3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:54', '2020-10-13 19:50:55'),
(0x463c50c7d70b4fdfb3745dd70740e17a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:55', '2020-10-13 19:50:57'),
(0x776fa4bc2b574f1caad68779457cf105, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:50:57', '2020-10-13 19:50:58'),
(0x32fb246875b94039912a2961ef7bc892, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:50:58', '2020-10-13 19:51:00'),
(0xca352d1c4c72457ba280e2da01fcf4cc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:00', '2020-10-13 19:51:01'),
(0x9c123c35e3a94888ad120b516f847f63, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:01', '2020-10-13 19:51:06'),
(0xda5ca0f30acd4954a9acfabe649aa4bc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:06', '2020-10-13 19:51:07'),
(0x98c2e42060ea4ee3a138d753f18b3700, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:07', '2020-10-13 19:51:09'),
(0x4b7dec95dd91414dbb8f944e5bfd1c8b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:09', '2020-10-13 19:51:10'),
(0x4e8ff734d7494302b7b1d48d37efa370, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:10', '2020-10-13 19:51:12'),
(0x3908c97a96f84873bf4aa29888040810, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:12', '2020-10-13 19:51:13'),
(0x7aa2b70ff73740bcb3cd2bb0a715e6c9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:13', '2020-10-13 19:51:15'),
(0xfb92d68620a54e16808b48bca2b7cb02, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:15', '2020-10-13 19:51:16'),
(0x81964764ef1e40d6b7607b7282b6dbf3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:16', '2020-10-13 19:51:18'),
(0xe3218ee61ba64c20b0499f65c7a6238a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:18', '2020-10-13 19:51:19'),
(0x07de9586c5224342849c3f714a33b3e9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:19', '2020-10-13 19:51:21'),
(0x416673dcf6e94480a396c0ae7764fc21, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:21', '2020-10-13 19:51:22'),
(0x53c32c11baca46ec892fe061e18d4490, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:22', '2020-10-13 19:51:24'),
(0x6acdebe5fd364a278565243e1c6e11cd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:24', '2020-10-13 19:51:25'),
(0x5aa981ed222b4c4a9cbb57404b10549b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:25', '2020-10-13 19:51:27'),
(0x77d1681bcc75491bb78a78a7391d5fc0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:27', '2020-10-13 19:51:28'),
(0xf3b55ff8993646c48622c5fae4149d83, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:28', '2020-10-13 19:51:30'),
(0x83d187376dfd4ef9977bfb64b11bb1cd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:30', '2020-10-13 19:51:31'),
(0x0b4ba07f023e46459d5aad8e9d20302a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:31', '2020-10-13 19:51:33'),
(0x99bc5f86d77646c9949a0ba9cae1e847, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:33', '2020-10-13 19:51:34'),
(0xa391de2c9eff4728acbc1f2865252968, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:34', '2020-10-13 19:51:36'),
(0xa5980007af9e43a59e2ce33e81069da2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:36', '2020-10-13 19:51:37'),
(0xe276a139b25f401ebb55ad32fe217e0b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:37', '2020-10-13 19:51:39'),
(0xd713121fdd9b406fa3d436535bb4635f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:39', '2020-10-13 19:51:40'),
(0xe0bad3e7695f41238af81a58c87a7b04, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:40', '2020-10-13 19:51:42'),
(0x2120adfd831c4331b4701182e84df9f3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:42', '2020-10-13 19:51:43'),
(0xa9c14c5bedd14e8882f75bc228f80991, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:43', '2020-10-13 19:51:45'),
(0x74f7c67222074a129902c84fd6da1c8f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:45', '2020-10-13 19:51:46'),
(0x5a7053e6e0fb474db2362668af6a847a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:46', '2020-10-13 19:51:48'),
(0x2d4fb4360f1c4a8f9965570b4dbb1678, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:48', '2020-10-13 19:51:49'),
(0xb8c9239531484bc0a5c98d2b3716a5a5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:49', '2020-10-13 19:51:51'),
(0xc3463e102a4a456dbbd131a25652c1bf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:51', '2020-10-13 19:51:52'),
(0xef93e1b1ae194a60aaf2c49f8628ed9f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:52', '2020-10-13 19:51:54');
INSERT INTO `WebInfo` (`Guid`, `WindowGuid`, `UrlHash`, `CaptionHash`, `Started`, `Stopped`) VALUES
(0x93640fab79524e2d9668eb811957bf32, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:54', '2020-10-13 19:51:55'),
(0x36fc222ece2a4aab88ce9aca0deb9153, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:55', '2020-10-13 19:51:57'),
(0xa45e7392f5a44d79b40b8619ea93fd79, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:51:57', '2020-10-13 19:51:58'),
(0xccfe75f67fab444fbaa4b0f066aef059, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:51:58', '2020-10-13 19:52:00'),
(0x16193d2779cf449eb73328140918b722, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:00', '2020-10-13 19:52:01'),
(0x19da5b94d14a47288413d56dc73f2688, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:01', '2020-10-13 19:52:03'),
(0x1fdfc98d4d5c422788fcbb34b1cc2f84, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:03', '2020-10-13 19:52:04'),
(0x0437083b50934d6bb8fec1f08975d26f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:04', '2020-10-13 19:52:06'),
(0xa2bcc994667247beac71280bfa188d8f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:06', '2020-10-13 19:52:07'),
(0xf6101368a48148708b46be9d323f028f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:07', '2020-10-13 19:52:09'),
(0xb1ff4bfaec1b46d2b0de00522b836cf9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:09', '2020-10-13 19:52:10'),
(0x6fbe880b531d4164930375d87334b2fa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:10', '2020-10-13 19:52:11'),
(0x125574ec38e84483b0691f424990b147, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:11', '2020-10-13 19:52:13'),
(0x87ddd50ad5bc4382bd280f0f73af87d5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:13', '2020-10-13 19:52:14'),
(0xd2747e8d1f184e1fa33b335cf512d327, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:14', '2020-10-13 19:52:16'),
(0x55ddecf2c6d247e68c6121dc86dc4f17, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:16', '2020-10-13 19:52:17'),
(0x65f6543fb38540d48b252d06d171e0d0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:17', '2020-10-13 19:52:19'),
(0x4c2b75361a5945c3a1855cb25e031090, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:19', '2020-10-13 19:52:20'),
(0x78a11d2ee2954048a1a7abf52b5f271b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:20', '2020-10-13 19:52:22'),
(0x9341fd727468400d89d46a25327380ec, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:22', '2020-10-13 19:52:23'),
(0x994fab5e22254215af9f072de6869c91, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:23', '2020-10-13 19:52:25'),
(0xb531f8b25f554ed3a0c64f77ad2aa42a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:25', '2020-10-13 19:52:26'),
(0x1cd95d0dbbb84a4ebfb4efee1d1a8590, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:26', '2020-10-13 19:52:28'),
(0xc41694e8e6ce40b18b11597800f349fe, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:28', '2020-10-13 19:52:29'),
(0x445fe1882cc54737b5f8e33b8fe819e5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:29', '2020-10-13 19:52:31'),
(0xde11fa5aefe243aa9f988e518e9c1bb3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:31', '2020-10-13 19:52:32'),
(0xd9d3543df5264c218ba0c1852dabc7a3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:32', '2020-10-13 19:52:34'),
(0xd1c00fd5df174a27be03d2fb82d2711e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:34', '2020-10-13 19:52:35'),
(0x20cea06ce6cf4261a6ca2f62a866932d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:35', '2020-10-13 19:52:37'),
(0xfdfdb52a24d7444c91a5e73004815430, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:37', '2020-10-13 19:52:38'),
(0xb0aac325536744c3ae3d4c7733ea0df9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:38', '2020-10-13 19:52:40'),
(0xfc48db0ebc7b45bfadb078782e7175ff, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:40', '2020-10-13 19:52:41'),
(0xf33b2a052eeb4a23b0f209be1f5e28a7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:41', '2020-10-13 19:52:43'),
(0xce59ba7a9b92494ca8bfddbf6ae113f7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:43', '2020-10-13 19:52:44'),
(0xf2f3cf611a314588b58680d1eee53b4d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:44', '2020-10-13 19:52:46'),
(0xc2eb9c9be4f54e5f81c84d81a8cdd415, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:46', '2020-10-13 19:52:47'),
(0x7493cc702ad94c218cf1e109fa69eac6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:47', '2020-10-13 19:52:49'),
(0x3286f85588f24784870bbd932d307a7a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:49', '2020-10-13 19:52:51'),
(0x798482869bba464482d88e7d32472f67, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:51', '2020-10-13 19:52:52'),
(0x4d798c4652bf46b6b61c410a0aa0a80f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:52', '2020-10-13 19:52:53'),
(0xa9ae8fa3f0804ac1b73d1b87d3504425, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:53', '2020-10-13 19:52:55'),
(0x0a35e0db4a35410bbf42d9075a48d3ff, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:55', '2020-10-13 19:52:56'),
(0xdd6c066e2d0c4f7f83637d5855ab295f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:56', '2020-10-13 19:52:58'),
(0x2b6987302ce34d4ca6cb22eb46f9e17b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:52:58', '2020-10-13 19:52:59'),
(0x6d8f576c42654e9d990825da11a5be72, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:52:59', '2020-10-13 19:53:01'),
(0x136e6a6c829842c2af7363fff2fd7882, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:01', '2020-10-13 19:53:02'),
(0xe7de1abdf5264e91b8cbfa33c4be313c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:02', '2020-10-13 19:53:04'),
(0x5624ae84ce6d41c9a8f3131d144a2575, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:04', '2020-10-13 19:53:05'),
(0xf90640b4d1ea44a6b849300fb253fbb4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:05', '2020-10-13 19:53:09'),
(0x759a4a8700084f6c9b698bc6e0321d73, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:09', '2020-10-13 19:53:12'),
(0xdad3ab07854e4634afc1854bd5a257cc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:12', '2020-10-13 19:53:13'),
(0xa6cfe1e2335f44e190455a3e72c4f980, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:13', '2020-10-13 19:53:15'),
(0x7bc69cf2c99c40d18109b292b1b5377c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:15', '2020-10-13 19:53:16'),
(0xb99194889d3f497e94c2430820b52a7e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:16', '2020-10-13 19:53:17'),
(0x98b4bbf534fb45ba8e5b209f3f5732ad, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:17', '2020-10-13 19:53:19'),
(0xaa4fd7c2fd0f4919908836e51c8c09ad, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:19', '2020-10-13 19:53:20'),
(0xfc2350b8c6fa48f48aa94d9d6aec3622, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:20', '2020-10-13 19:53:22'),
(0xe57685f658144818893c516b0306e818, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:22', '2020-10-13 19:53:23'),
(0x9508f44f0cb942dfa89e8575ceaefa0f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:23', '2020-10-13 19:53:25'),
(0x6194d2b1980b448d982658747e182da2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:25', '2020-10-13 19:53:26'),
(0xa9af66f22c794ad7bf62e9816fe8ab32, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:26', '2020-10-13 19:53:28'),
(0xe0ef8da2d19c442e8084b6d39e7e3637, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:28', '2020-10-13 19:53:29'),
(0x8ebb9fc4cd9445cea62fba9c6294bb17, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:29', '2020-10-13 19:53:31'),
(0xeee2cc6ac6904551b902e0b6b9588307, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:31', '2020-10-13 19:53:32'),
(0x498122a145a2479fb7a2db806ac76c55, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:32', '2020-10-13 19:53:34'),
(0x250a498c302b493d9725b671337aca7b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:34', '2020-10-13 19:53:35'),
(0x2d2fc07d77aa416d97fa305058c55df2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:35', '2020-10-13 19:53:37'),
(0x11f6ca36b6d64240b357b456a35f270a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:37', '2020-10-13 19:53:38'),
(0xaaeec0a3a9874c0aa7a9266e7acbe2a1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:38', '2020-10-13 19:53:40'),
(0x6bed5901be724c318d83276db10676cf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:40', '2020-10-13 19:53:42'),
(0x4c52160c0a614b1baec5953177eb859c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:42', '2020-10-13 19:53:47'),
(0xc63f97ff345f4245bd9e3886aff891d0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:47', '2020-10-13 19:53:48'),
(0x0bea53fd8af2494c83fa46735a45cb79, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:48', '2020-10-13 19:53:50'),
(0x827a7f4b0de24706ba65bc95bfc00180, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:50', '2020-10-13 19:53:51'),
(0x6868d2a0a58e4380ae31d83e9012e535, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:51', '2020-10-13 19:53:53'),
(0xb9a0480bdf6547ceba6233a484f73bb8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:53', '2020-10-13 19:53:54'),
(0x73f09a1cc8374fa3864ea5efb2e83ea8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:54', '2020-10-13 19:53:56'),
(0xc64eef9f27934cb393b24b3f00579c2a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:56', '2020-10-13 19:53:57'),
(0xf5640535ab624e46970b1899e9bae32e, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:53:57', '2020-10-13 19:53:59'),
(0xbaf698748331486cb7cce7e9eacb4a6b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:53:59', '2020-10-13 19:54:00'),
(0xe3460633f40b45b4922d7358b1dd197f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:00', '2020-10-13 19:54:02'),
(0x37a77d5d2920450a96892d394db952b0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:02', '2020-10-13 19:54:03'),
(0xc3393f6698f748b7943f9ce9f67eda87, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:03', '2020-10-13 19:54:05'),
(0x97c1ebe6042d46c298e6d428ab80925f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:05', '2020-10-13 19:54:06'),
(0xe089dcd9951245f19e50f96b0f1207bc, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:06', '2020-10-13 19:54:08'),
(0xb08c3692232a407c8d2dadb5331536d6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:08', '2020-10-13 19:54:09'),
(0xe5a6dd9819384f2fbc43b2549739f28a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:09', '2020-10-13 19:54:11'),
(0xcf1ddc6a57c44163a3119735d518fe00, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:11', '2020-10-13 19:54:12'),
(0x619863b3c4b341bab301987945883d85, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:12', '2020-10-13 19:54:13'),
(0x4d9936a5bcfa45cfbcfb754cecc2a749, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:13', '2020-10-13 19:54:15'),
(0x76b81cd0078b42c19f83cbb88c676181, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:15', '2020-10-13 19:54:16'),
(0xf3fb5aaa802543f3bf13875bc70b69ef, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:16', '2020-10-13 19:54:18'),
(0x0e40e1ba0ac24d63847dac7e3945618d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:18', '2020-10-13 19:54:19'),
(0x88e94ac450e847ce96499bcb76d10d9b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:19', '2020-10-13 19:54:21'),
(0xa2a64d594e624166847f7208dc79e300, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:21', '2020-10-13 19:54:22'),
(0x991d80cd611b4e88bd6f309b5a1d870a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:22', '2020-10-13 19:54:24'),
(0x8b87f815aa694fa7814bce28c21f3c88, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:24', '2020-10-13 19:54:25'),
(0x49719639aacf4445921a2e65793ef43c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:25', '2020-10-13 19:54:27'),
(0x1464f7707a944a34b1a3cb6123f2b73c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:27', '2020-10-13 19:54:28'),
(0x00545950e65e45c9a3e61d3123df2b8d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:28', '2020-10-13 19:54:30'),
(0x046d6a6c4220428b856c3b8a3a397808, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:30', '2020-10-13 19:54:31'),
(0x7967b629d59f4ec59a63728b81d54481, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:31', '2020-10-13 19:54:33'),
(0x6d92549e83f146e7a65ea67f534b8bcd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:33', '2020-10-13 19:54:34'),
(0x895de4483dbf4e59b78104a5f3c130b1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:34', '2020-10-13 19:54:36'),
(0x97af84d3413047ef83ea63f8bc573364, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:36', '2020-10-13 19:54:37'),
(0x9b7d7f0135194a1e9dd4001f4126bb14, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:37', '2020-10-13 19:54:39'),
(0x59c81c81a8104de188198abe5aa6f8b1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:39', '2020-10-13 19:54:40'),
(0xe8697645f2e14c7d98962c0aa98b59d6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:40', '2020-10-13 19:54:42'),
(0xb5dff5d7528446ee9470746b0ebb632d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:42', '2020-10-13 19:54:43'),
(0x6690242bf5c84e9990c7b914442f880f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:43', '2020-10-13 19:54:45'),
(0x985667774462400f884bc737b8934c72, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:45', '2020-10-13 19:54:46'),
(0x3eb615dbb486456ab5782341c084391a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:46', '2020-10-13 19:54:48'),
(0xd81b0ef8cccf475ab1d4aac5a92a3711, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:48', '2020-10-13 19:54:49'),
(0xbc43eaa8df824c508fafd44edeb15aa3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:49', '2020-10-13 19:54:51'),
(0x94de8c75d692411bbedf5484bc0da54b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:51', '2020-10-13 19:54:52'),
(0xfcdd9e2b48d149ab9914cacd9cef5f31, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:52', '2020-10-13 19:54:54'),
(0xcfbe98b468f64b7bbd1e533e6e244735, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:54', '2020-10-13 19:54:55'),
(0x410425bd2fb8482083d7c7f427a79457, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:55', '2020-10-13 19:54:57'),
(0x06792ce3d74049a19ce837a2b778ecef, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:54:57', '2020-10-13 19:54:58'),
(0x10d21654ef34418aaa4036ad14db2535, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:54:58', '2020-10-13 19:55:00'),
(0x28c8082c76bb444c9eb45e91243c81a4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:00', '2020-10-13 19:55:01'),
(0x5aec02d580d442608529d0be088bc163, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:01', '2020-10-13 19:55:03'),
(0xe4b84f756a214db6863fad76d9277596, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:03', '2020-10-13 19:55:04'),
(0x7782002bafb84835b079ace4ede14138, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:04', '2020-10-13 19:55:06'),
(0x34f65fa065c942f29b1f8c480aa112c0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:06', '2020-10-13 19:55:07'),
(0x80438b5e5d164595a347192f6d6ea548, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:07', '2020-10-13 19:55:09'),
(0xca33cedcf9f945dcb75e9c63676395ae, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:09', '2020-10-13 19:55:10'),
(0x22bf940a3ffa44db92c8338837703a8d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:10', '2020-10-13 19:55:12'),
(0xcc0b8d1ba59143ddaf3c3b8fe3f5b3fa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:12', '2020-10-13 19:55:13'),
(0xd6be5c915f134ba78ee64e5bad5ac6cb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:13', '2020-10-13 19:55:15'),
(0x3bf8ee2d2692454ca7f700a5adf645cb, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:15', '2020-10-13 19:55:16'),
(0xf83557de342349d1a3696001693caa84, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:16', '2020-10-13 19:55:18'),
(0x40030175085248849787e2ba2c1b1322, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:18', '2020-10-13 19:55:19'),
(0x3f99a3c5325140e681da3e52fb540e3c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:19', '2020-10-13 19:55:21'),
(0xeb839f0c70a7420490df38d0b8522ec7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:21', '2020-10-13 19:55:22'),
(0x7ebc0e09bc334aa8a92637df8cfacbf2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:22', '2020-10-13 19:55:24'),
(0xdb5db165b81c4f9786131ff213493cd1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:24', '2020-10-13 19:55:25'),
(0x7b83f5109bbb4844bac4662e00c5eb58, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:25', '2020-10-13 19:55:27'),
(0x3fa3ff424c4346c5ad1160e3681159a4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:27', '2020-10-13 19:55:28'),
(0x4eae714dfc5245b6849737523ddf66a2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:28', '2020-10-13 19:55:30'),
(0xc6ec1c7927c74a8ab96fa37391e686f5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:30', '2020-10-13 19:55:31'),
(0x4e26ea60697447ad8aa4e9be220689e3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:31', '2020-10-13 19:55:33'),
(0xa61104a590c24e55970cc67f1a656f28, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:33', '2020-10-13 19:55:34'),
(0x1946a22808b8413fa2f554f90177526f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:34', '2020-10-13 19:55:36'),
(0x8f9f1f45637b422586fb3acf783e0b92, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:36', '2020-10-13 19:55:37'),
(0x74b36c854e144a90b15cc853975d07c7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:37', '2020-10-13 19:55:38'),
(0xb8a695b0e2d846a781cd114cd5e2ffc9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:38', '2020-10-13 19:55:40'),
(0xd486748c06c949a284053e462dafeba7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:40', '2020-10-13 19:55:41'),
(0x40827e3c271e4e17960b105f3d2923f6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:41', '2020-10-13 19:55:42'),
(0x53ac373da9414f85b1eb3361a31b0d58, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:42', '2020-10-13 19:55:45'),
(0x4ad69243d009425ab4a10fdf9528e349, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:45', '2020-10-13 19:55:46'),
(0x28b75b225b264ee18716cd234ef51f5a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:46', '2020-10-13 19:55:47'),
(0x291e004463e24a2d86d07affbef04994, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:47', '2020-10-13 19:55:49'),
(0x2c49742ce58d49c2a38ef0e3ea8a489c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:49', '2020-10-13 19:55:51'),
(0xbdd8a2baf32143b8aa50a47b400db01a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:51', '2020-10-13 19:55:53'),
(0xd9910225e3b84d50b68bb1eb97972c2d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:53', '2020-10-13 19:55:53'),
(0xa58120ca034c4bc5aac3ae056e332d77, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:53', '2020-10-13 19:55:55'),
(0xf400e5f52d8c4709ac6cb04751dcfba6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:55', '2020-10-13 19:55:56'),
(0xe237ee44d32e43dab98838b28d42ff94, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:56', '2020-10-13 19:55:58'),
(0xe12131da11a84bf5826f7e0115fc7747, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:55:58', '2020-10-13 19:55:59'),
(0xf2c1b35415d64750a4c535c8200d504a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:55:59', '2020-10-13 19:56:01'),
(0xe9a709991cd44166834e7769e2f2faab, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:01', '2020-10-13 19:56:02'),
(0xac06f1ba6f7f4a0b8efb31ced55909d1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:02', '2020-10-13 19:56:04'),
(0x48439968e1b94b9b846c7fdfe32aabcf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:04', '2020-10-13 19:56:05'),
(0x7a1fe831085545ce86705c449c901588, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:05', '2020-10-13 19:56:07'),
(0xa90011ce48284f3a9d6fa6aa06d71a71, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:07', '2020-10-13 19:56:08'),
(0xdfaec9adefa64432a3996ad78403238c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:08', '2020-10-13 19:56:10'),
(0x35eee1da685e4492a7e96720875366ba, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:10', '2020-10-13 19:56:11'),
(0x985173e044334d44a71ab4e42739ac27, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:11', '2020-10-13 19:56:13'),
(0x503e3b3f7c404058bc1469599011bf65, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:13', '2020-10-13 19:56:14'),
(0x883950a08fcd43f4a0d189c1a507a305, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:14', '2020-10-13 19:56:16'),
(0x477bf503967c4259afb886e6ae22ec61, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:16', '2020-10-13 19:56:17'),
(0xba83148e074f41bcab793e18757ce23c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:17', '2020-10-13 19:56:19'),
(0x99da61d4b9e945fb9efe6088f2f3eadf, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:19', '2020-10-13 19:56:20'),
(0x3c123bf508b94d47ad0c4a4f6fcbc93a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:20', '2020-10-13 19:56:22'),
(0x4c382e5fd723459cbc445856aaa729ff, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:22', '2020-10-13 19:56:23'),
(0x7ec84e9d4ccf4198a0cc869e0ef905f0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:23', '2020-10-13 19:56:26'),
(0xb85f92064f8e4519bb56e678ebeec20b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:26', '2020-10-13 19:56:27'),
(0x7fd8400490af4afcb2c16ec0826e3418, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:27', '2020-10-13 19:56:29'),
(0xa7581c69000c45cba243de0a85143b83, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:29', '2020-10-13 19:56:30'),
(0xd5f9dc20035c444f9d65774c51ad3585, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:30', '2020-10-13 19:56:32'),
(0x668f150eb00b4adfa88f0bf82eed6ee2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:32', '2020-10-13 19:56:33'),
(0xd0306a13dae84f09ab837b0263d44a9d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:33', '2020-10-13 19:56:35'),
(0xb3471e64704f4f3ab638fb50e1170687, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:35', '2020-10-13 19:56:36'),
(0x92723bd8553d4a458e8626c572dcd531, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:36', '2020-10-13 19:56:38'),
(0xb801c18bfe0740aa89ee88990b3fe996, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:38', '2020-10-13 19:56:39'),
(0x787ae7610e5f4c1fb8f85c86b98dbb92, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:39', '2020-10-13 19:56:41'),
(0x8753e34912c948838f64e441316aa516, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:41', '2020-10-13 19:56:42'),
(0x570ec6a743384f24a29a0569f5239e27, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:42', '2020-10-13 19:56:44'),
(0xda4d380fe2c840249f06e5cd216e4783, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:44', '2020-10-13 19:56:45'),
(0xf18b3a8dff88466cb443a2f51195b577, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:45', '2020-10-13 19:56:47'),
(0x743f0ec1ab8b44b189e0146ccaf486d9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:47', '2020-10-13 19:56:48'),
(0x4510c1716443434abbe09daf97bf9b99, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:48', '2020-10-13 19:56:50'),
(0x52e19398bfc34cf49ffd95f473bfaa81, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:50', '2020-10-13 19:56:51'),
(0x97d12647294e425eba0af1e017fe4269, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:51', '2020-10-13 19:56:53'),
(0xd9d955c0aca4494cab3896550a58c4c6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:53', '2020-10-13 19:56:54'),
(0x1f149baf84b74ca8b8cc80b67960e7dd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:54', '2020-10-13 19:56:56'),
(0xf5ca085befee4a7dbdc78b2d2ca7cb8b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:56', '2020-10-13 19:56:57'),
(0x074f327830c34b67bd60b657c2234c40, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:56:57', '2020-10-13 19:56:59'),
(0x3cc9640380f5426faf8161582e3ec4a7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:56:59', '2020-10-13 19:57:00'),
(0xbc5b40bc06c94b5395847a56b1c11478, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:00', '2020-10-13 19:57:02'),
(0x7e3972e404d94f9eac91db51313a874b, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:02', '2020-10-13 19:57:03'),
(0x119d9a84a5dc45b69b78b723b31d9161, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:03', '2020-10-13 19:57:05'),
(0xc9c45d2f4402415c8f6afd587189e4c9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:05', '2020-10-13 19:57:06'),
(0x89d3d52077174149bc7409d64ec1327d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:06', '2020-10-13 19:57:08'),
(0x8d8d1be73111420099eefcb9008e4268, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:08', '2020-10-13 19:57:09'),
(0xb244fc145d5945a5a1e59d3f17ef66ab, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:09', '2020-10-13 19:57:11'),
(0x7f4c1b9c87b14f0d9deebd6bd7e9de06, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:11', '2020-10-13 19:57:12'),
(0x4f501d56b93c4a24bd522a44953769db, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:12', '2020-10-13 19:57:14'),
(0x5abc439ad379427381e6029a14636927, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:14', '2020-10-13 19:57:15'),
(0x117ddca0f7784975966bdb271aa13ab6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:15', '2020-10-13 19:57:17'),
(0x01c929ab79564d07b0a214a1596bd2e5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:17', '2020-10-13 19:57:18'),
(0x87265cf565af4ea78625fe5b69c328d9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:18', '2020-10-13 19:57:20'),
(0x7c81ce8241d143e28a7739712ffb2aa8, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:20', '2020-10-13 19:57:21'),
(0x7c2a5704c3c84517b45b5cc6fe93d868, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:21', '2020-10-13 19:57:23'),
(0xae584d2cc3d74eb7922e58c1065eed5c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:23', '2020-10-13 19:57:24'),
(0x22c6e07cffaa44f282ba64c2fcc3591f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:24', '2020-10-13 19:57:26'),
(0xb8619b08729e4d7baca43c56e48f25d4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:26', '2020-10-13 19:57:27'),
(0x5d6e21730e134041bc841bd99e8d22d7, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:27', '2020-10-13 19:57:29'),
(0xd084deca628044db9eefc0c8bdff41e2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:29', '2020-10-13 19:57:30'),
(0xe70df243bfc046eeac215097bde7d9b6, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:30', '2020-10-13 19:57:31'),
(0x4f764207f78749f287027c8e37260a93, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:31', '2020-10-13 19:57:33'),
(0x1457ed92d37443f78677e672347240a3, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:33', '2020-10-13 19:57:34'),
(0x19f8ed0477a04f388a7a7c3060a3ad7c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 19:57:34', '2020-10-13 19:57:35'),
(0x2385dbb6f6fc4821b5a54fb93ff40660, 0x2a1beb6b739b46adacc1da06476db4b6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xbc7e024ce07cc41ac3bfdef5a3c5b1c780b90e7c, '2020-10-13 19:57:35', '2020-10-13 19:57:35'),
(0xa1801b809c734c94ba4186efbfbf3c89, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x66e7d5b2bb1c3ab79bcc057cca13bc7437c5f2d7, '2020-10-13 20:18:06', '2020-10-13 20:34:08'),
(0x9a4ef13f4a6c44c389a625d7b0458776, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 20:34:08', '2020-10-13 20:34:10'),
(0x76c97ca74f9442df804dc1ddd767ff51, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 20:34:11', '2020-10-13 20:35:05'),
(0x32738e419e0f443794805dd4ab7d75d9, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 20:35:05', '2020-10-13 20:35:24'),
(0x63d180a1cbd347048739ac72d3191d53, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xa88543c3d80372c16947750ebb0e07b8583d8881, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 20:35:24', '2020-10-13 20:35:24'),
(0xf54c93d1e6ec4857946661bb789b9327, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 20:35:24', '2020-10-13 20:35:33'),
(0xe4081b63aab94624821437ea5071dde4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x7eab9030ffc4e831670f71ad364dd0b4d1c62d10, '2020-10-13 20:35:33', '2020-10-13 20:41:54'),
(0x1d3b7ff324f9451f8ce766d45023d05b, 0x2a1beb6b739b46adacc1da06476db4b6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 20:41:54', '2020-10-13 21:05:34'),
(0x2c04a88ca5174545a2c27dae22aff258, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0x6c330cad1a835512dd351b632a60687f35da22b6, '2020-10-13 21:15:41', '2020-10-13 21:15:51'),
(0x2b1c0e3052e74f81a8eac26f6aecac1f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:15:51', '2020-10-13 21:15:56'),
(0xe18e8513d8434570bc85db5d286b96cd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:15:56', '2020-10-13 21:16:14'),
(0x995ce743ce75415588943888d518045a, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x93e67f4152acf8211e7153704c9a652487c6f86d, 0x390ada858a44a78fd4686e3d0ad0174d32ac39f0, '2020-10-13 21:16:14', '2020-10-13 21:16:36'),
(0x5ca3e168004344fe90b7cd687c6200e1, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xb7c70898d90f5bb3a32353817e451b646b40299a, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:16:36', '2020-10-13 21:16:39'),
(0xd876a21254664805bb950a3584a926b0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:16:39', '2020-10-13 21:16:59'),
(0xc9d79d88a4c64c41b30ded87578c53bd, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:17:00', '2020-10-13 21:18:04'),
(0x61aade90ce5e40919b752318f8869e0d, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:18:05', '2020-10-13 21:19:14'),
(0x91d425f214dc4c0e9f2faeca95ddddba, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x610f6dedd1133686031dbce65e831cb8918f2934, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:19:15', '2020-10-13 21:19:16');
INSERT INTO `WebInfo` (`Guid`, `WindowGuid`, `UrlHash`, `CaptionHash`, `Started`, `Stopped`) VALUES
(0xd4a9298a3ec24bd5beed316a8f96a07c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:19:16', '2020-10-13 21:22:29'),
(0x6c124107f3fd43839b91d558cb05d007, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:22:30', '2020-10-13 21:22:36'),
(0x782a2cb1912a4ba79abb538a477bffc0, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:22:37', '2020-10-13 21:22:47'),
(0xd022e445a55949de98bc4339aad7d7e2, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xf44936009fb8518ea0e6009a5a4370e54ffe5aec, '2020-10-13 21:22:47', '2020-10-13 21:22:48'),
(0x42e2641f28104fa791ef70675d12203f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x399b37864956c5b516dc16fdfa815cb71d829571, 0xcfe408fc59930130662794382e042171d3b3f1f4, '2020-10-13 21:22:51', '2020-10-13 21:22:52'),
(0x447fe6fce38147f288d265e4776e6f1c, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x844d4bc730dd848f678ec6376d890d5ca915b71b, 0x436ef1f445e23fa7718d1fde9166715837738b3e, '2020-10-13 21:23:24', '2020-10-13 21:23:26'),
(0x5fb8be26532b437ca76f58566fd936fa, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x01c0a9ad3daf840bdc9236c054208f1c2c98dca6, 0x436ef1f445e23fa7718d1fde9166715837738b3e, '2020-10-13 21:23:26', '2020-10-13 21:23:27'),
(0xa976cc0234ac4676bc3f2f7acbeb2d41, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x02708d0c0a7d557b1bacfe51dc551ef8016d3654, 0x43135be03f9377f6cc19a20a496d387d831cf0bc, '2020-10-13 21:23:29', '2020-10-13 21:23:53'),
(0xe343a72ba3d04346bfb7b4730654a926, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x1b90bb3c7108d16143ec67e2986d74fe9965ad8d, 0x43135be03f9377f6cc19a20a496d387d831cf0bc, '2020-10-13 21:23:53', '2020-10-13 21:23:54'),
(0x4455a97473ad43a883fd566a11bea464, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x1b90bb3c7108d16143ec67e2986d74fe9965ad8d, 0x5117c4893555902e958a1f0283b32b2fbfea0c55, '2020-10-13 21:23:54', '2020-10-13 21:24:02'),
(0xd61012d2bd974ea38243afafbe9ec45f, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x63b21617542c04c778901b9cfe8aa5d957b13d2a, 0xd8fbd2ab47972ed3545d07c8c82ca91825576945, '2020-10-13 21:24:02', '2020-10-13 21:24:19'),
(0x033da35e528b4da985a3834a50e040e4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:24:19', '2020-10-13 21:24:46'),
(0xa7785a9ca47e4b4ab051ceca83e4d0c5, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x984d5209f3e45cb985a4bd1a0b03636cd9d995de, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:24:46', '2020-10-13 21:24:47'),
(0xb5ba40fd67dc4b389beb220538433f60, 0x64c5128e4bac458dba7a01e9bb569fb6, 0x04ace8a477590951e7a6f6aced3f17ce8c51bf24, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:24:47', '2020-10-13 21:24:48'),
(0xcb5ce60f429d421f8d4fd41ae2d4a224, 0x2a1beb6b739b46adacc1da06476db4b6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-13 21:25:17', '2020-10-13 21:57:19'),
(0x1f8ad590f372426585cbaa68d0cb3aa4, 0x64c5128e4bac458dba7a01e9bb569fb6, 0xadc83b19e793491b1c6ea0fd8b46cd9f32e592fc, 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca, '2020-10-14 09:10:13', '2020-10-14 09:12:36'),
(0x70ae1013600449c987a5e66d2b0fc7ee, 0x269c371f5e7b410189dad27fee11a364, 0xb3bd1ba7b9502b1e36493d1022425a553e50c80f, 0xa3ae6171693944abd6ea1ceb86b48ac7453fb0dc, '2021-01-28 12:03:09', '2021-01-28 12:03:12'),
(0x01336a52a79142059ccaf02629c89f30, 0x269c371f5e7b410189dad27fee11a364, 0xfa3357e8b465fed70041dc47e39ec9eac974e62d, 0xbbeec6fc8b45056a10a827d99770d92c2d7ceca6, '2021-01-28 12:03:14', '2021-01-28 12:03:14'),
(0xd1c17bfe88d64453861d40e8c08fca34, 0x269c371f5e7b410189dad27fee11a364, 0x6b982bbec32997016b53629e0b988b4e870d0bb7, 0x4c0ab2c3487611e7976cce892e56e3dabfe27f1f, '2021-01-28 12:03:15', '2021-01-28 12:03:18'),
(0x25c269aafbd349ddb096bfcee89877f1, 0x269c371f5e7b410189dad27fee11a364, 0x12b20e8e1f2bc69839950e92ff3658a4ab5c455e, 0x05b38cee8e9cfcdd6d4fe312eb9216294d0b62b8, '2021-01-28 12:03:19', '2021-01-28 12:03:27');

-- --------------------------------------------------------

--
-- Table structure for table `WebSiteUsage`
--

CREATE TABLE `WebSiteUsage` (
  `UserId` int(11) NOT NULL,
  `EnvironmentId` int(11) NOT NULL,
  `SiteHash` binary(20) NOT NULL,
  `Date` date NOT NULL,
  `Duration` int(11) NOT NULL COMMENT 'in seconds'
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `WebSiteUsage`
--

INSERT INTO `WebSiteUsage` (`UserId`, `EnvironmentId`, `SiteHash`, `Date`, `Duration`) VALUES
(1, 1, 0x1699c7ad35d1f4e6291a4132382a96baec3cd01b, '2020-10-08', 8),
(1, 1, 0xff58594ff80bdb3b712514846f85a18eb83f73c3, '2020-10-08', 13),
(1, 1, 0x88890a57e332265bdda997e12c4bd7fb3cb9e3df, '2020-10-08', 2165),
(1, 1, 0x88890a57e332265bdda997e12c4bd7fb3cb9e3df, '2020-10-09', 1),
(1, 1, 0xff58594ff80bdb3b712514846f85a18eb83f73c3, '2020-10-09', 22),
(1, 1, 0xfec388f3cd1fa41f5a99e528dd6f81864d75c715, '2020-10-09', 3),
(1, 1, 0x0e765241a0835990a8f76c7c79f4934aaea8262e, '2020-10-09', 1),
(1, 1, 0x2f5bf4c8e9ff1478738af00af07acf4ac79b1e25, '2020-10-09', 1),
(1, 1, 0x526472e87484a6e5cbddc84f4c4c21c477919045, '2020-10-09', 14),
(1, 1, 0x815f39b864f97845039c1b93b951eb2d149167d4, '2020-10-09', 1),
(1, 1, 0xa6b6ea31c49a8e944efe9ecbc072a26903a1461a, '2020-10-09', 1),
(1, 1, 0xa7207d810283316720d56ed0782a65f6ea6cd5a3, '2020-10-09', 1),
(1, 1, 0xa9f4ac60fe89fdd02172caa905ee7e8480fd54e9, '2020-10-09', 1),
(1, 1, 0xb1fcd00894298cb4fcf3a18bde5a4c6fb903f620, '2020-10-09', 2),
(1, 1, 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45, '2020-10-09', 6),
(1, 1, 0xbc98c951ea25665ad1ef073def053abf77ef2488, '2020-10-09', 1),
(1, 1, 0xc0b137fe2d792459f26ff763cce44574a5b5ab03, '2020-10-09', 0),
(1, 1, 0xce590478542dc31ca46fdb03fd9d738312895654, '2020-10-09', 1),
(1, 1, 0xd41fc059154357d444178f7ac77df1f0ed6b9df7, '2020-10-09', 1),
(1, 1, 0xd83afca58503372cfd3ee7e834951ea824ee9b58, '2020-10-09', 2),
(1, 1, 0xda39a3ee5e6b4b0d3255bfef95601890afd80709, '2020-10-09', 2),
(1, 1, 0xf170b1bf39804f864862b232d55ff7ca4e38f400, '2020-10-09', 2),
(1, 1, 0xf80dce0a1fc1d20cedc0b3e8658738d3234b8f9f, '2020-10-09', 1),
(1, 1, 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47, '2020-10-09', 10),
(1, 1, 0x7c95da8de958794a170d9faf8db3734a1ccbebe3, '2020-10-09', 6),
(1, 1, 0x1699c7ad35d1f4e6291a4132382a96baec3cd01b, '2020-10-09', 0),
(1, 1, 0x53a0acfad59379b3e050338bf9f23cfc172ee787, '2020-10-09', 10299),
(1, 1, 0xb7c70898d90f5bb3a32353817e451b646b40299a, '2020-10-09', 3301),
(1, 1, 0x5a0dc96971fd50c9a21bb63cdbe01ed7b91a5b24, '2020-10-09', 83),
(1, 1, 0x233e8b1a2006b46649a087c951ade7c7c8ebb6b0, '2020-10-09', 1),
(1, 1, 0x27d5482eebd075de44389774fce28c69f45c8a75, '2020-10-09', 1),
(1, 1, 0x2c43e294fe0fe52758ee6e20cedd08b0ec307779, '2020-10-09', 1),
(1, 1, 0x3ee57b4507506d647a8856c04265400b9415720f, '2020-10-09', 15),
(1, 1, 0x5e942a2261672f81ad3519b878a9265eb44fdeba, '2020-10-09', 1),
(1, 1, 0x750e25058ed56191867cb989beb2530c92625bad, '2020-10-09', 1),
(1, 1, 0x77b5f8e343a90f6f597751021fb8b7a08fe83083, '2020-10-09', 1),
(1, 1, 0x80f6b1db5d2c25e15a77836728a708218a092cbc, '2020-10-09', 1),
(1, 1, 0x84a516841ba77a5b4648de2cd0dfcb30ea46dbb4, '2020-10-09', 1),
(1, 1, 0x9feb8a8d922dd8462f4d39d9a85c6ae9d0ab5a67, '2020-10-09', 1),
(1, 1, 0xab64f1e6e57fa1c39db22503d35e0024fab34aaf, '2020-10-09', 57),
(1, 1, 0xc3437dbc7c1255d3a21d444d86ebf2e9234c22bd, '2020-10-09', 2),
(1, 1, 0xca20728d35f00c3a4c21b1fc8b0086b59f89df2d, '2020-10-09', 1),
(1, 1, 0x1b6dab4518af9b2f0c58f09e19b0f2da79f78135, '2020-10-09', 1),
(1, 1, 0x292e58d313ac9474590eb00b90cc74ee4263b707, '2020-10-09', 4),
(1, 1, 0xbe058d58089e0529acae1549f12a48343aaea971, '2020-10-09', 74),
(1, 1, 0xc49cb75a0af2b654da9b8a7fcb7f572b8156e040, '2020-10-09', 230),
(1, 1, 0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40, '2020-10-09', 14),
(1, 1, 0x50ff8d618689e132e35b05254a0a05177c2dc451, '2020-10-09', 1414),
(1, 1, 0x1989e3dba454827b9f1939a5a411cd65e240de27, '2020-10-10', 64),
(1, 1, 0x50ff8d618689e132e35b05254a0a05177c2dc451, '2020-10-10', 4),
(1, 1, 0x53a0acfad59379b3e050338bf9f23cfc172ee787, '2020-10-10', 11311),
(1, 1, 0xa31a4424ec1a4c4e803f6b4d7aba1e20a70f3502, '2020-10-10', 0),
(1, 1, 0xb7c70898d90f5bb3a32353817e451b646b40299a, '2020-10-10', 325),
(1, 1, 0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40, '2020-10-10', 7),
(1, 1, 0x3ee57b4507506d647a8856c04265400b9415720f, '2020-10-10', 7),
(1, 1, 0xdc63cc3474960576683ca95ffb148f19368f424e, '2020-10-10', 12537),
(1, 1, 0x53a0acfad59379b3e050338bf9f23cfc172ee787, '2020-10-11', 6108),
(1, 1, 0x6e675c102f9197f3428f8bc6907b641acc70e43a, '2020-10-11', 6),
(1, 1, 0x7a81af3e591ac713f81ea1efe93dcf36157d8376, '2020-10-11', 1),
(1, 1, 0xb7c70898d90f5bb3a32353817e451b646b40299a, '2020-10-11', 1397),
(1, 1, 0xbc65cc84eca78f31b502dc3e82b16ead3107aed7, '2020-10-11', 6),
(1, 1, 0xc6d2dea0b1cc83f45a971ca9fb578485f76c58a0, '2020-10-11', 1),
(1, 1, 0xdaca73fd8efefacf6c9e2a70fc77a055a5d1084c, '2020-10-11', 0),
(1, 1, 0x1989e3dba454827b9f1939a5a411cd65e240de27, '2020-10-11', 18),
(1, 1, 0x22b20a306d2e726aa9752c154bd69decb2ee27ec, '2020-10-11', 13),
(1, 1, 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47, '2020-10-11', 1),
(1, 1, 0x7c95da8de958794a170d9faf8db3734a1ccbebe3, '2020-10-11', 2),
(1, 1, 0x6837c6c2824bf8df56cd6c212597838c60a5b312, '2020-10-11', 7),
(1, 1, 0xba3aed88e2e55db3d9daa30c0f975ece02915caf, '2020-10-11', 1),
(1, 1, 0x9da7f482c51d870378c4761406b009123ab577e8, '2020-10-11', 3),
(1, 1, 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45, '2020-10-11', 220),
(1, 1, 0xcc45b4543aa3f84c363e1c9c4c634b413f4cdd40, '2020-10-11', 86),
(1, 1, 0x0077e42d70d9b1e7c5acacb361a4f57943511dee, '2020-10-12', 3),
(1, 1, 0x53a0acfad59379b3e050338bf9f23cfc172ee787, '2020-10-12', 11981),
(1, 1, 0x5efb4ac2212f109ebc889dc2a735f791dfc4119a, '2020-10-12', 1),
(1, 1, 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47, '2020-10-12', 5),
(1, 1, 0x86c3ca8b140117de670af2511d2af8eed915b159, '2020-10-12', 3),
(1, 1, 0x987b18732a9b59a9b1639b04b680983a081aae0b, '2020-10-12', 3),
(1, 1, 0xb7c70898d90f5bb3a32353817e451b646b40299a, '2020-10-12', 87),
(1, 1, 0xc49cb75a0af2b654da9b8a7fcb7f572b8156e040, '2020-10-12', 1233),
(2, 2, 0x53a0acfad59379b3e050338bf9f23cfc172ee787, '2020-10-12', 897),
(2, 2, 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47, '2020-10-12', 4),
(2, 2, 0xb358bf33c4b994ed990b456c3d6dd8a27fa6896f, '2020-10-12', 1),
(2, 2, 0xb7c70898d90f5bb3a32353817e451b646b40299a, '2020-10-12', 14),
(2, 2, 0x7c95da8de958794a170d9faf8db3734a1ccbebe3, '2020-10-12', 2),
(2, 2, 0x1699c7ad35d1f4e6291a4132382a96baec3cd01b, '2020-10-13', 2),
(2, 2, 0x22b20a306d2e726aa9752c154bd69decb2ee27ec, '2020-10-13', 1),
(2, 2, 0x42ee94c176f83f52dac3232607f805855db2e28e, '2020-10-13', 1),
(2, 2, 0x459ee91d2c2d9045d63a0dbaaa20ffb519537d9e, '2020-10-13', 132),
(2, 2, 0x516b9783fca517eecbd1d064da2d165310b19759, '2020-10-13', 1),
(2, 2, 0x53a0acfad59379b3e050338bf9f23cfc172ee787, '2020-10-13', 17460),
(2, 2, 0x5b078ae6536d843dc4085af2dc42c81253c02c46, '2020-10-13', 18),
(2, 2, 0x658887e67468a7e0149b4efa56c04e066cabbd80, '2020-10-13', 101),
(2, 2, 0x6837c6c2824bf8df56cd6c212597838c60a5b312, '2020-10-13', 3),
(2, 2, 0x72ccf9723a0e199147589ad7a90e54f41ad1abfb, '2020-10-13', 1),
(2, 2, 0x7bbe0cb5519c0f0aa71f5379c537c0dd2b175a47, '2020-10-13', 15),
(2, 2, 0x7c95da8de958794a170d9faf8db3734a1ccbebe3, '2020-10-13', 1),
(2, 2, 0x844d4bc730dd848f678ec6376d890d5ca915b71b, '2020-10-13', 830),
(2, 2, 0xb7c70898d90f5bb3a32353817e451b646b40299a, '2020-10-13', 515),
(2, 2, 0xbaea954b95731c68ae6e45bd1e252eb4560cdc45, '2020-10-13', 51),
(2, 2, 0xd205122590dddf9adca9a07accdfb87a1142ca2c, '2020-10-13', 2),
(2, 2, 0xda39a3ee5e6b4b0d3255bfef95601890afd80709, '2020-10-13', 2),
(2, 2, 0xfef23ac0ffc59b2b2e43cb345848eec3cf0c90b8, '2020-10-13', 1),
(2, 2, 0x2e4a3747418a6da627fb2222179aafaa34eb8cc6, '2020-10-13', 2),
(2, 2, 0xc0ea2c7e25b9117b9692a862308b7e9b341294e8, '2020-10-13', 1),
(2, 2, 0x01c0a9ad3daf840bdc9236c054208f1c2c98dca6, '2020-10-13', 1),
(2, 2, 0x240d4a02450f4a59822d6b6463e23f1df37aa4f0, '2020-10-13', 1),
(2, 2, 0x710fa1c5f7fb5454dea23e55e1a0b43908929400, '2020-10-13', 1),
(2, 2, 0x53a0acfad59379b3e050338bf9f23cfc172ee787, '2020-10-14', 143);

-- --------------------------------------------------------

--
-- Table structure for table `Window`
--

CREATE TABLE `Window` (
  `Guid` binary(16) NOT NULL,
  `ProcessGuid` binary(16) NOT NULL,
  `StartEventId` int(11) NOT NULL,
  `Started` datetime NOT NULL,
  `StopEventId` int(11) DEFAULT NULL,
  `Stopped` datetime DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Window`
--

INSERT INTO `Window` (`Guid`, `ProcessGuid`, `StartEventId`, `Started`, `StopEventId`, `Stopped`) VALUES
(0xcca7b50b2af549a4aa144c70d2f0e3f1, 0xf0d45efc5c4846ac8982dca7402e6568, 0, '2020-10-08 19:25:10', 0, '2020-10-08 21:15:00'),
(0x01ed35a7f831451dad1d0fd44913b7b1, 0xf0cb946bcca545749f308287df11f189, 0, '2020-10-08 21:11:18', 0, '2020-10-11 21:25:31'),
(0x0f628a3e8e1d4d659d438f37f3cff3f3, 0x787d68836b5a4f5ca45c8cb7a57b3394, 0, '2020-10-08 21:11:19', 0, '2020-10-10 09:55:20'),
(0x86671a5db7104a18aef0140573bddf21, 0xf0cb946bcca545749f308287df11f189, 0, '2020-10-08 21:11:22', 0, '2020-10-09 16:10:38'),
(0x7b93bc98b9ac4f05b9eb07fa678297a8, 0x15ae6bf9a1fc45febc35fb185d5f4891, 0, '2020-10-08 21:11:23', 0, '2020-10-11 21:25:31'),
(0x45be7e26b6b349ac874c0c448dda9a48, 0x17eb69dce8c242cd80fe31416f7b955d, 0, '2020-10-08 19:25:02', 0, '2020-10-09 16:20:37'),
(0x81fee9c292ee41249d33dc501d805e66, 0xf487012d2a4642b2973ceb5aeac58bb7, 0, '2020-10-08 21:49:26', 0, '2020-10-09 16:10:38'),
(0x75b7e61c300748999e49595634c9bbfd, 0xbbea3d07c3574e83a537d0c2096f0075, 0, '2020-10-08 19:31:36', 0, '2020-10-12 17:31:18'),
(0x1ff55c9ca85e468990db64f6a8fcb7cd, 0xa926b9785bd64c73839d760d67e292c6, 0, '2020-10-08 19:25:00', 0, '2020-10-09 09:30:36'),
(0x94bda59bbb3d44cbba3d07cadb8d61a5, 0xf487012d2a4642b2973ceb5aeac58bb7, 0, '2020-10-09 09:57:41', 0, '2020-10-09 10:00:37'),
(0x346c0bf1c14f4754867e67a6b58a5b03, 0xea392a20eefb422a9b04ffd6c4220384, 0, '2020-10-09 09:57:44', 0, '2020-10-09 10:00:37'),
(0xce2e502eefd74b668a57d94e3ae32e11, 0xb478adcc2f2a428f9c295f30c49381f4, 0, '2020-10-09 09:57:49', 0, '2020-10-09 10:00:37'),
(0x8cd9607c314e4b8f8a9d55a51a94da26, 0xf89c00d8012441a2b1a07517f4c27d0e, 0, '2020-10-09 09:57:53', 0, '2020-10-09 10:00:37'),
(0xb438d11f4b584cc1babcba64fe6eba41, 0xe14360a59e6b4c92b76f8f0f338012b2, 0, '2020-10-09 09:57:54', 0, '2020-10-09 10:00:37'),
(0x9227a256e94140b6bf1bb943ebdc42a6, 0xf76bc811dd114dc49bf886c6186790de, 0, '2020-10-09 09:58:12', 0, '2020-10-12 17:31:18'),
(0xa32730f915fb4940860e455cec5c39d8, 0xf76bc811dd114dc49bf886c6186790de, 0, '2020-10-09 09:58:41', 0, '2020-10-09 10:00:37'),
(0x308a7e7ddfd743fcb62e8544c3e7762d, 0xf76bc811dd114dc49bf886c6186790de, 0, '2020-10-09 09:59:20', 0, '2020-10-09 10:00:37'),
(0x5cc13856d53341e68e5eb87dbd100b2b, 0x1966456e4e5f470a8b2bf72bb2766ec5, 0, '2020-10-09 09:59:51', 0, '2020-10-10 09:55:20'),
(0xc7511c35475c47d69b11702fd9df52b9, 0xf8708719d97541ddbaa85215210efda8, 0, '2020-10-09 10:37:42', 0, '2020-10-09 10:40:37'),
(0xa5632aa12dbe4b97a2e02232dc92b00a, 0xdf4a2782fa824913b8742b98e8841912, 0, '2020-10-09 10:38:05', 0, '2020-10-10 17:05:20'),
(0x80f6c041c1c5491dada07799653ca038, 0xf76bc811dd114dc49bf886c6186790de, 0, '2020-10-09 11:33:58', 0, '2020-10-09 11:40:37'),
(0x1472c69fcfd44425a0d4ed15c7dd64b4, 0x586bf14dbd564b58b26e0885e07301cc, 0, '2020-10-09 14:05:20', 0, '2020-10-09 14:10:37'),
(0xd77f238a2b7d4076b58f6ffbc8cf007f, 0x1966456e4e5f470a8b2bf72bb2766ec5, 0, '2020-10-09 16:02:52', 0, '2020-10-09 16:10:38'),
(0x3c2a5e122bf54ce8a5931ca4dc7f998f, 0x586bf14dbd564b58b26e0885e07301cc, 0, '2020-10-09 16:04:41', 0, '2020-10-10 20:55:20'),
(0xa5b7ef0391dd4560a47612f408592e41, 0xf0cb946bcca545749f308287df11f189, 0, '2020-10-09 16:05:27', 0, '2020-10-09 16:10:38'),
(0x030b4cb4de834d58a7079e4cf0fcb444, 0x4e813afe1958447ca003fec5e5b0da06, 0, '2020-10-09 16:06:52', 0, '2020-10-09 16:10:38'),
(0xddf28a0e228446709d8f30bdd1f66218, 0x8e58ef144790438285d9bca633794763, 0, '2020-10-09 16:06:57', 0, '2020-10-09 16:10:38'),
(0x34b7e981d1e3472493638f894497d471, 0xf5419f93d8a443e19012d0c74e8e20b5, 0, '2020-10-09 16:07:14', 0, '2020-10-09 16:10:38'),
(0x857585919ded4474889fa5f47c6cf833, 0x545c77367da849c289fd6ddae59b78b4, 0, '2020-10-09 16:07:30', 0, '2020-10-10 17:25:20'),
(0x48ccfbb6fe2a4fc68a8f35eecdec20e8, 0x34c87e459fc348eca16b508a04202a52, 0, '2020-10-09 16:07:34', 0, '2020-10-09 16:10:38'),
(0xb307f9dd235145df9c750f7ba6284e16, 0x1966456e4e5f470a8b2bf72bb2766ec5, 0, '2020-10-10 08:41:45', 0, '2020-10-10 08:45:19'),
(0x6e34d0b4d2e14599a48bb9eab55aeb35, 0x586bf14dbd564b58b26e0885e07301cc, 0, '2020-10-10 09:54:41', 0, '2020-10-11 20:45:31'),
(0x753ca8610e5548e885dc4b714b25a973, 0xaf07cedf6ea64173a025c6fe90ad8b66, 0, '2020-10-10 17:20:33', 0, '2020-10-10 20:55:20'),
(0xb5c9ab9aec454e9ea3b3fac5a9dac0a0, 0xf1f8b1f80c994c63a38220ded843af93, 0, '2020-10-11 17:12:49', 0, '2020-10-11 17:15:30'),
(0x14fbefd9a24e4defa0c1727de0df4ffe, 0xcc48d14765f74f08947fdea01ca34054, 0, '2020-10-11 17:13:16', 0, '2020-10-11 17:15:30'),
(0x9cd0a78a9cae4e0981892a92d40c7acb, 0xf0cb946bcca545749f308287df11f189, 0, '2020-10-11 18:15:52', 0, '2020-10-11 18:25:31'),
(0x0e2c28222e6547aabe4253acbda4ca17, 0x41c30c52c0094cee970a423779022f0c, 0, '2020-10-11 21:16:53', 0, '2020-10-11 21:25:31'),
(0xa23762ab99654d278f7c3ed4be11e741, 0xd54f810643b843b097e6101a7d1c3426, 0, '2020-10-11 21:17:18', 0, '2020-10-11 21:25:31'),
(0xb822a076fd7541cda3d6ced62c4743b4, 0x703dd846e6214b66bfc2017e0f0bc1be, 0, '2020-10-11 21:17:36', 0, '2020-10-12 15:31:18'),
(0x00a8aed527a14aa49bfd301e35fb752b, 0xf97f138c406a45abb536abf4db8aa07e, 0, '2020-10-12 11:36:50', 0, '2020-10-12 11:41:18'),
(0xb3a5b17bd0704336aec4894a4fbdf903, 0xfb541464807c4d7f9a4465efb8aec1bf, 0, '2020-10-12 12:39:28', 0, '2020-10-12 12:41:18'),
(0x7a3654ca37c04706a470fae818853006, 0x474cfe5fcfb04cc487b43d0e8d0549c0, 0, '2020-10-12 12:39:44', 0, '2020-10-12 12:41:18'),
(0x8331fc3b0ee648a484836998a3b24e10, 0x34831d84ea39471ab9609e05d662e714, 0, '2020-10-12 15:29:24', 0, '2020-10-12 15:31:18'),
(0x262ebd3c0923487596e661f19afa246d, 0x420604f6fa8644b3b014bc68b88044a2, 0, '2020-10-12 15:29:42', 0, '2020-10-12 15:31:18'),
(0xc24e47add0a842d0a0c718e780d25a08, 0x3bfafc25e46a470cbcf099cbf4e4e39b, 0, '2020-10-12 17:57:21', 0, '2020-10-12 18:07:14'),
(0xbce64f6e22b1459b81cd78df0cfe1abb, 0x3bfafc25e46a470cbcf099cbf4e4e39b, 0, '2020-10-12 17:57:22', 0, '2020-10-12 18:07:14'),
(0x0ca6854fce8f4c888430831a6404651b, 0xa4e44d77c18f404a905bdf7e49aebecd, 0, '2020-10-12 17:57:29', 3, '2020-10-12 18:47:55'),
(0x942a6705ba474df2bbf3aac143604455, 0x250b1d5c1e414ba494f6955070b4e887, 0, '2020-10-12 17:57:32', 3, '2020-10-12 18:47:55'),
(0xb55ebbb911cd49cfbe2d44d94d6d6223, 0x65217029392f486dac58cfec066de8ab, 0, '2020-10-12 17:57:33', 0, '2020-10-12 18:07:14'),
(0x456cf95465044df48b67bb2b16333d4c, 0x3bfafc25e46a470cbcf099cbf4e4e39b, 0, '2020-10-12 17:57:36', 3, '2020-10-12 18:47:55'),
(0xeb0c64f212a34be999bfb2c81c8ea6da, 0xd6224ed729aa4d08b48ec8d246989f16, 0, '2020-10-12 17:57:38', 0, '2020-10-12 18:07:14'),
(0xb2c28a1a08ca4092ac68448fbcba8093, 0xf6457e2981904b1e80b425396cf8dce4, 0, '2020-10-12 18:03:53', 0, '2020-10-12 18:17:14'),
(0x60ecd2caf63547868441544eea6a9c58, 0x474e734484714d749e3679fa487d43b3, 0, '2020-10-12 18:38:32', 3, '2020-10-12 18:47:55'),
(0xde37aa5f6773486f9ca06b246b3273fd, 0xbba0aaec49394737a79fd92b1585f71f, 0, '2020-10-12 18:46:51', 3, '2020-10-12 18:47:55'),
(0xda83fce51e9f4b95b46b0d21ebbef85b, 0x83a000b462bc4f30ba65020ad15f47f9, 0, '2020-10-12 18:47:01', 3, '2020-10-12 18:47:55'),
(0xc01b357f98674ceb8fc34ceb6d32f4ba, 0x6c3e828e664848f695948b11118d8d65, 0, '2020-10-12 18:47:06', 3, '2020-10-12 18:47:55'),
(0xfe150bd1a0504ffa9cda7e8c2cf1a81b, 0x052eed3f32a649f89d2f3d22143acbef, 0, '2020-10-12 18:47:23', 3, '2020-10-12 18:47:55'),
(0x2a935be5d33b41cd848121f31a34013e, 0x9e5188ec16d547f6bd9c961ba873698c, 0, '2020-10-12 18:47:28', 3, '2020-10-12 18:47:55'),
(0xf7579135180642f3a17d2f700ee75d9c, 0x9e5188ec16d547f6bd9c961ba873698c, 0, '2020-10-12 18:47:32', 3, '2020-10-12 18:47:55'),
(0x5941a9df219344949513ebc5923a1a59, 0x9e5188ec16d547f6bd9c961ba873698c, 0, '2020-10-12 18:47:35', 3, '2020-10-12 18:47:55'),
(0xde9bf652c8834755a3036332e1d80c9a, 0x9e5188ec16d547f6bd9c961ba873698c, 0, '2020-10-12 18:47:46', 3, '2020-10-12 18:47:55'),
(0x5752d45455234ebca3bea1cf5944656b, 0x9e5188ec16d547f6bd9c961ba873698c, 0, '2020-10-12 18:47:50', 3, '2020-10-12 18:47:55'),
(0x57ef37e07659480799e3437878514c0c, 0x1a62e6a355394204916f24711a9950d0, 0, '2020-10-12 18:48:21', 0, '2020-10-12 18:58:08'),
(0x64c5128e4bac458dba7a01e9bb569fb6, 0xabdc009d91c44b109dc89b386b3dba5a, 0, '2020-10-12 18:48:24', 0, '2020-10-14 09:20:50'),
(0x3658b1980cbc40e783b6e6f50d8212f5, 0x1a62e6a355394204916f24711a9950d0, 0, '2020-10-12 18:48:27', 0, '2020-10-12 18:58:08'),
(0x4f496ad0637241ab8ef1005cfdfe806d, 0x36ce1708268f4f9f80cdeaa0d8fc105d, 0, '2020-10-12 18:48:30', 0, '2020-10-13 14:00:04'),
(0x2a1beb6b739b46adacc1da06476db4b6, 0xc74acd592f314f74933edb8ec878dcbb, 0, '2020-10-12 19:28:42', 0, '2020-10-13 22:00:04'),
(0xa371a0c6ba2745ae8d104110dcfb5a66, 0xabdc009d91c44b109dc89b386b3dba5a, 0, '2020-10-12 22:34:15', 0, '2020-10-12 22:43:00'),
(0xbdc18b36147d4cd490068f2a92322880, 0xaa31d5ba2463493587f19a09ec847810, 0, '2021-01-15 18:52:13', 3, '2021-01-15 18:52:37'),
(0x403c4a5dc9064309b4287497744efba0, 0x241a2ffcbdde4c96befd5365fe35701f, 0, '2021-01-15 18:52:20', 3, '2021-01-15 18:52:37'),
(0x4e9b98319db94464b67520aec7f23c4f, 0x67699d28113f4aef84d810bc58756782, 0, '2021-01-15 18:52:21', 3, '2021-01-15 18:52:37'),
(0x92600a156a57462ba50dac646e4c9bfc, 0xb58b6dec98de40de98a9cec1d546992b, 0, '2021-01-15 18:52:33', 3, '2021-01-15 18:52:37'),
(0x3fa0a0061d64434ea2f09147656e57f3, 0x1b59c1c98151467996a93f9bdab55138, 0, '2021-01-15 18:55:02', 0, '2021-01-15 19:04:28'),
(0x72467c33bb5f41249d50cf7d1cec3696, 0xe91d3ef83b08464a8241551cd311fac0, 0, '2021-01-15 18:55:03', 0, '2021-01-15 19:04:28'),
(0xc32a0ad4fb584e29bce23b441dde0524, 0xc8906ea579ad4724a90f386d6297ba1b, 0, '2021-01-15 18:55:09', 0, '2021-01-15 19:04:28'),
(0xac96cbb344f74c8983b01937d6000af8, 0xc8906ea579ad4724a90f386d6297ba1b, 0, '2021-01-15 18:55:10', 0, '2021-01-15 19:04:28'),
(0x844ef552a4354e70b439d37b402c02fc, 0xa077a91d2d084baeaa36aed40a8ee6ba, 0, '2021-01-15 18:55:33', 0, '2021-01-15 19:04:28'),
(0x1acded27dfac4d8dae7967abc57c5329, 0xe91d3ef83b08464a8241551cd311fac0, 0, '2021-01-15 18:55:37', 0, '2021-01-15 19:04:28'),
(0x7233397134bf436592cea6f137704e4d, 0xce891a4db48949ae9015815424c1a384, 0, '2021-01-15 18:59:26', 0, '2021-01-15 19:04:28'),
(0x4ac06d4ebacd4e848fbf3e4137c9784d, 0xc8906ea579ad4724a90f386d6297ba1b, 0, '2021-01-15 18:59:38', 0, '2021-01-15 19:04:28'),
(0xf61a652d4c5e4888b84df0d28c4cec6a, 0x6d161cc52de9412f803df0ce719d347c, 0, '2021-01-15 18:59:40', 0, '2021-01-15 19:04:28'),
(0xe542db60692c416f9d0042b69d0fd2be, 0x7f366c9f7e2a482eae8fdb46835c7d24, 0, '2021-01-15 21:06:23', 0, '2021-01-15 21:16:22'),
(0xbf32ea112fe4486c8cadeb91bd5eee19, 0x17dbe6ad9aa648c18ba2750715748bbc, 0, '2021-01-15 21:06:24', 0, '2021-01-15 22:16:22'),
(0x04c74e5d3b5d4d0e8706a8558a5f84fc, 0xe442b482722e43ffa852f274bd050f35, 0, '2021-01-15 21:06:28', 0, '2021-01-15 21:16:22'),
(0xa38be478c28646929a959cecacb497cd, 0x0b20679c400a49899716318ee08e791f, 0, '2021-01-15 21:06:34', 0, '2021-01-15 21:16:22'),
(0x45fa22da23e048b890fedf53f8700e94, 0xef17fe7e1d1444d58fcb0b0a2f00d7e2, 0, '2021-01-15 21:06:38', 0, '2021-01-15 21:16:22'),
(0x48a8baa174714ac9ba51c309ebd04f81, 0xa00d2bb1f6a749daa74262787ad88330, 0, '2021-01-15 21:06:40', 0, '2021-01-15 21:16:22'),
(0x3786bc3371be4fe19471ca23967d6148, 0x8378b4f4de5d4b04813bd280736c4a86, 0, '2021-01-15 21:06:55', 0, '2021-01-15 21:16:22'),
(0x8fbc89dab4e84799ad671edc9fd7170a, 0x6935acdb00bb4a58b2b84e2336b74bb0, 0, '2021-01-15 21:07:36', 0, '2021-01-15 22:16:22'),
(0x1fa43a30482f4745adf8f8264d90ac26, 0xdf6e67900a8745c38a7d8cc1eeec25db, 0, '2021-01-15 22:10:06', 0, '2021-01-15 22:16:22'),
(0x5ad20f4b9c8d4993a0459d0f7f07fc0a, 0x2ac7d173b30c4acf9c6ffdc88ed1cdf4, 0, '2021-01-15 22:11:02', 0, '2021-01-15 22:16:22'),
(0xac2ec6bc86714c3cb55ff9a819ad4aab, 0xef17fe7e1d1444d58fcb0b0a2f00d7e2, 0, '2021-01-15 22:12:03', 0, '2021-01-15 22:36:22'),
(0x9c729f4b4bd84c879212ba4cbaaa963b, 0xcb6cbc254ac0467fa9d7a3905976a2b9, 0, '2021-01-15 22:35:25', 0, '2021-01-15 23:06:22'),
(0x95153000e6a44885b1feb226eb7ef498, 0xef17fe7e1d1444d58fcb0b0a2f00d7e2, 0, '2021-01-15 23:01:05', 0, '2021-01-15 23:06:22'),
(0x7be98828267a4ba9bbc84d0bee038250, 0x8ddcbc5bcd214dd688dfc2c9d1018849, 0, '2021-01-28 03:30:48', 3, '2021-01-28 03:32:39'),
(0x9a60d31229b144d89f037e8a70156203, 0xca9ec5d38869450bbd9a5a67589e4380, 0, '2021-01-28 03:30:49', 3, '2021-01-28 03:32:39'),
(0x01574df1124747d0b03b7c50fff5e867, 0xbca24a8fbdf04e2baecf47dce7c99b60, 0, '2021-01-28 03:31:07', 3, '2021-01-28 03:32:39'),
(0x2cbf6ed461024173b6907e2b2902c239, 0x37cfdb04862a4f43a5f18694ed5dcf3f, 0, '2021-01-28 03:32:21', 3, '2021-01-28 03:32:39'),
(0x1f71efecedc141fa84284fef57d7c23c, 0x4a4455532c1b49e19650ce6799560e0d, 0, '2021-01-28 03:32:26', 3, '2021-01-28 03:32:39'),
(0xdb863a1091ee43f2baf3b3efe8498382, 0x54544b6df3934a76a959456436119aba, 0, '2021-01-28 03:32:29', 3, '2021-01-28 03:32:39'),
(0xa405435f1cf54550b2fb396b6314f8cb, 0x37cfdb04862a4f43a5f18694ed5dcf3f, 0, '2021-01-28 03:32:32', 3, '2021-01-28 03:32:39'),
(0x437cce1179084a0182935aa2f5b74923, 0x7bfb7e59bcde4df9aa9e8ee87b47482b, 0, '2021-01-28 03:32:34', 3, '2021-01-28 03:32:39'),
(0x4ef751fb7361424eaf18e999cfd4481d, 0x9014c0db451a478ab0c1356c08ca86ba, 0, '2021-01-28 03:33:51', 3, '2021-01-28 03:39:54'),
(0x57fe57945c0f4981a6248f1f03d4a1d1, 0xad15734e2296488e97d3798254921eba, 0, '2021-01-28 03:34:34', 3, '2021-01-28 03:39:54'),
(0x6a8b0f630abe4060a679aee50164fa87, 0xc2d4d0418c3d47ce8dc0bc34433bcc7f, 0, '2021-01-28 03:34:40', 3, '2021-01-28 03:39:54'),
(0x97820623191047b98e9af511fe9b5536, 0xc2d4d0418c3d47ce8dc0bc34433bcc7f, 0, '2021-01-28 03:35:08', 3, '2021-01-28 03:39:54'),
(0x79bf9344dac546dbbb8f2b8a2887fec3, 0xc2d4d0418c3d47ce8dc0bc34433bcc7f, 0, '2021-01-28 03:35:13', 3, '2021-01-28 03:39:54'),
(0xb161c89ffc674380a2092c5c48394c59, 0xc2d4d0418c3d47ce8dc0bc34433bcc7f, 0, '2021-01-28 03:35:27', 3, '2021-01-28 03:39:54'),
(0x1a9188693564458682bd0fa8eaacd1c6, 0xc2d4d0418c3d47ce8dc0bc34433bcc7f, 0, '2021-01-28 03:35:31', 3, '2021-01-28 03:39:54'),
(0xa0a21c37e4c74e51821792a89782c19a, 0xc2d4d0418c3d47ce8dc0bc34433bcc7f, 0, '2021-01-28 03:35:33', 3, '2021-01-28 03:39:54'),
(0xd4e914ccb8004bb2ac15d1b14fefbafe, 0xc2d4d0418c3d47ce8dc0bc34433bcc7f, 0, '2021-01-28 03:35:37', 3, '2021-01-28 03:39:54'),
(0xc190001e156f4a558acdba4ba3959ab2, 0x75568f451cd041189c66f3a379e5ffe5, 0, '2021-01-28 03:39:41', 3, '2021-01-28 03:39:54'),
(0x92d94a06d1c748bfbe2b883b439ed856, 0xb5e8f73f895a438ba297d8b753bf0fd2, 0, '2021-01-28 03:40:12', 3, '2021-01-28 03:42:01'),
(0x42dd78fc408044e2ac3cfe33b86fe72a, 0xb5e8f73f895a438ba297d8b753bf0fd2, 0, '2021-01-28 03:40:13', 3, '2021-01-28 03:42:01'),
(0xb7cf07be3a1844309c2d99bd1d56e2d9, 0xc78c60b32a084b7398e311970a796a5f, 0, '2021-01-28 03:40:17', 3, '2021-01-28 03:42:01'),
(0x9dab3dfb70c94f09a24560d532dabc8f, 0x51134a05099647f7b0c5a27a73285a24, 0, '2021-01-28 03:40:25', 3, '2021-01-28 03:42:01'),
(0x2ca29fb0ff684109a75a2102aeae7ccb, 0xbc82b6d2c5a04c6c9db5f43f22c97a8d, 0, '2021-01-28 03:41:28', 3, '2021-01-28 03:42:01'),
(0xbc469d61abd64932b73d4dfbd0d3a389, 0x5d930731c1d74a77931508bca9f10946, 0, '2021-01-28 10:30:01', 3, '2021-01-28 10:36:03'),
(0x3e5622e26067475b9b8a33eb07042980, 0x5d930731c1d74a77931508bca9f10946, 0, '2021-01-28 10:30:02', 3, '2021-01-28 10:36:03'),
(0xa5f10717da62438294c9b652e18338eb, 0x92bf9ae30d254a5292629ba1e0dbd197, 0, '2021-01-28 10:30:07', 3, '2021-01-28 10:36:03'),
(0x200910d5c4da4d6988d5bec8e0e1ee93, 0xde44ef2a42634a79876dde25cc154edc, 0, '2021-01-28 10:30:22', 3, '2021-01-28 10:36:03'),
(0xcca3ffc17f684a06ab69d102001b05e4, 0x161a7443e7c040348fdcb8851370c867, 0, '2021-01-28 10:38:46', 3, '2021-01-28 10:43:22'),
(0x4941c42c7c3b4b7cbfa56e882c45d3a3, 0x161a7443e7c040348fdcb8851370c867, 0, '2021-01-28 10:38:47', 3, '2021-01-28 10:43:22'),
(0x6b0752986e3444188872b44ab8134280, 0xcbde6ca97a9a416f8fa8b015bcaf2cbd, 0, '2021-01-28 10:38:51', 3, '2021-01-28 10:43:22'),
(0xce7d14ecd7a9450fbf4f7ed20250fc09, 0x6f03c205f4af4b428131433b0f1481f1, 0, '2021-01-28 10:39:08', 3, '2021-01-28 10:43:22'),
(0x8f1a77ad7bca4a54b6dff91165981f8b, 0x159a9a9d92244e46a0352be6f0933b58, 0, '2021-01-28 10:39:10', 3, '2021-01-28 10:43:22'),
(0x94d2302dabe749c3bee766a8c6d1a22f, 0x26cfc6de59f24b31a8a8432a2c9b284c, 0, '2021-01-28 10:43:06', 3, '2021-01-28 10:43:22'),
(0x955de16c7fad4d768a813be504b975fb, 0xee4e4987072b498f95529ce3e22e0448, 0, '2021-01-28 11:54:50', 3, '2021-01-28 11:58:04'),
(0x3fb5695fdd2c4c57b6c65a4e718df33e, 0x49bd737467d1433b86b27216da8478d7, 0, '2021-01-28 11:54:54', 3, '2021-01-28 11:58:04'),
(0xe9d54ba364304a879ec181d0005c2965, 0x161de9a2e17a4baeb82cb5aeafc06d5a, 0, '2021-01-28 11:54:55', 3, '2021-01-28 11:58:04'),
(0x2923dc85d46341a4a33e7e0945905b3e, 0x49bd737467d1433b86b27216da8478d7, 0, '2021-01-28 11:54:59', 3, '2021-01-28 11:58:04'),
(0x1fbf43ca3507488295c1d0182d57c49a, 0x4c0d3478817f4ba7b225a3aec49bdc84, 0, '2021-01-28 11:55:01', 3, '2021-01-28 11:58:04'),
(0xd3a9312f4ada4046b774d483693a570c, 0x79622a51bd344a5eb78ed56bad5eac89, 0, '2021-01-28 11:55:11', 3, '2021-01-28 11:58:04'),
(0xbc82ce5d2fc640cd87aee91eb074e2c9, 0xcaa61ae65a1d4859a887d08a0d2c3410, 0, '2021-01-28 11:55:25', 3, '2021-01-28 11:58:04'),
(0xb323c58bc8084ace8c7bdac20f936822, 0x49bd737467d1433b86b27216da8478d7, 0, '2021-01-28 11:56:09', 3, '2021-01-28 11:58:04'),
(0x780eb663867f489d94411635c535d170, 0x19f87730bc9d4f5a9733504fb143c5d6, 0, '2021-01-28 11:56:12', 3, '2021-01-28 11:58:04'),
(0xaaff84013e5944e6a6ad56185fc28de4, 0x19f87730bc9d4f5a9733504fb143c5d6, 0, '2021-01-28 11:57:15', 3, '2021-01-28 11:58:04'),
(0xdadb191a1bd640b5809a72e0113ebdb7, 0x19f87730bc9d4f5a9733504fb143c5d6, 0, '2021-01-28 11:57:20', 3, '2021-01-28 11:58:04'),
(0x5bbb941409ba41db87145802d56b84b8, 0x12354d88d17f46c68d00f7d205991b20, 0, '2021-01-28 11:57:35', 3, '2021-01-28 11:58:04'),
(0x02c45f6ba2dc4643a8a45d03acf64964, 0x919194b00a3749208ae02948c6c0ec38, 0, '2021-01-28 11:57:44', 3, '2021-01-28 11:58:04'),
(0x76332a6ae006405a925b20bb28c44d05, 0x684c11f52a444aafb5027ff5a4c645d7, 0, '2021-01-28 11:59:21', 2, '2021-01-28 11:59:22'),
(0x6eb953a3bb6740259cd5c56b8cdb824d, 0x684c11f52a444aafb5027ff5a4c645d7, 0, '2021-01-28 11:59:22', 3, '2021-01-28 12:01:04'),
(0x89941cf87a5c48e7a434fd129932c97f, 0x77bc592004044230b631f9398abede71, 0, '2021-01-28 11:59:23', 3, '2021-01-28 12:01:04'),
(0x8a493e56c055436eba8da952c0ac8070, 0x77bc592004044230b631f9398abede71, 0, '2021-01-28 11:59:25', 3, '2021-01-28 12:01:04'),
(0x63c0cacb59a1419badb5e3bc54d3d42b, 0x77bc592004044230b631f9398abede71, 0, '2021-01-28 11:59:28', 3, '2021-01-28 12:01:04'),
(0x6d80cc7d2612480ba91aebae6d34deb8, 0xb22d40a651ad476ba1229d6f99f342dc, 0, '2021-01-28 11:59:33', 3, '2021-01-28 12:01:04'),
(0xe276314f5d3c4b62bd130a5e8805d271, 0x64ee65ecdd28408da3768c4fda8fe7d0, 0, '2021-01-28 12:00:27', 3, '2021-01-28 12:01:04'),
(0x23ac468c34904223882048b5831dbde9, 0x684c11f52a444aafb5027ff5a4c645d7, 0, '2021-01-28 12:01:04', 3, '2021-01-28 12:01:04'),
(0xf5d6604c76304798bdef66693f102960, 0x47d53f92fef349808b41adb66b2edd6c, 0, '2021-01-28 12:12:22', 3, '2021-01-28 12:15:14'),
(0x557d9d8cb58b46bcb9b00ef83aba6927, 0x47d53f92fef349808b41adb66b2edd6c, 0, '2021-01-28 12:12:24', 3, '2021-01-28 12:15:14'),
(0xc82aa04204114de081f27a79996fc4b8, 0xc535d308e631415a98f97e0fe0406428, 0, '2021-01-28 12:13:06', 3, '2021-01-28 12:15:14'),
(0xc267f0dc6f4a4242a9eedabc4a2b1127, 0x2c826702392445cf96558cb10f7b3b9c, 0, '2021-01-28 12:13:13', 3, '2021-01-28 12:15:14'),
(0x6abd1d13a27a457ba845929dd8889c46, 0xf286d2ee7e844964b661536ec28146ac, 0, '2021-01-28 12:13:59', 3, '2021-01-28 12:15:14'),
(0x44d64f8a21d844ea8e480d0ab440ed3f, 0x16312e7c1b9144cf808229c6304fbba1, 0, '2021-01-28 12:14:16', 3, '2021-01-28 12:15:14'),
(0xe40c91cb9bd34a95ac11f35130abb744, 0xa1afa7e0667c4e8289427506b7739840, 0, '2021-01-28 12:31:49', 3, '2021-01-28 12:35:16'),
(0x7b97ec98254b46e1ad88a32983fd581e, 0xa1afa7e0667c4e8289427506b7739840, 0, '2021-01-28 12:31:50', 3, '2021-01-28 12:35:16'),
(0x1c8214d53f1c4558bea713ea0f9b31e6, 0x5e0e3c79dac84647981f76f0bb59c784, 0, '2021-01-28 12:31:53', 3, '2021-01-28 12:35:16'),
(0x6ee09a80abd24d81b902df2cf078c6c0, 0x9931a6a494254af2b1b72b4dd7011169, 0, '2021-01-28 12:31:54', 3, '2021-01-28 12:35:16'),
(0x1499ec87f55f4a089c518af47525199c, 0x079fb8cbee41482f8bb4cfdc7beb7c02, 0, '2021-01-28 12:31:58', 3, '2021-01-28 12:35:16'),
(0x8dd21a7a001d4388a160c796ce4e0ae1, 0x8eaeca05485d44378622319c2f7bb488, 0, '2021-01-28 12:32:03', 3, '2021-01-28 12:35:16'),
(0x1a1cfa6e980547ab83443b5325fe6cb7, 0xd0c0d4bc03344e69beed13840ef290cb, 0, '2021-01-28 12:32:04', 3, '2021-01-28 12:35:16'),
(0x21b6b67332a848d4aa01ad7ef1fadcbc, 0x4659dd9be0e74beeac8a7671cb4ca9ef, 0, '2021-01-28 12:32:06', 3, '2021-01-28 12:35:16'),
(0x39067525936a460eba7692aa11d0b066, 0x36248c82247d4b4ba85e54986bf25941, 0, '2021-01-28 12:32:34', 3, '2021-01-28 12:35:16'),
(0x574ca4d9d39c47639117f945ded61511, 0x4a53c214329d4083b3d3d3fab53ce684, 0, '2021-01-28 12:34:57', 3, '2021-01-28 12:35:16'),
(0x0e0640b0477a491395afc89bde9f0a2c, 0xfa80335ae26f4490a493a47238114b98, 0, '2021-01-28 12:35:00', 3, '2021-01-28 12:35:16'),
(0x90fb06040b7e4d9d9ce33bdb2965be90, 0xa6603ab975694e68b89ec7796e65495f, 0, '2021-01-28 12:35:03', 3, '2021-01-28 12:35:16'),
(0x41cbcc9486da46a3bb03edc7e71b3d1f, 0x963f70a51b344e81a98a67c8b2971308, 0, '2021-01-28 12:02:17', 3, '2021-01-28 12:03:57'),
(0x4f3812c662ce4d7ba90cf2ab5fba6977, 0xb8f07fb266fe404e8056891c75b586e5, 0, '2021-01-28 12:02:46', 3, '2021-01-28 12:03:57'),
(0x95797fc913ea46efb76bff5e3ced0967, 0xb8f07fb266fe404e8056891c75b586e5, 0, '2021-01-28 12:02:46', 3, '2021-01-28 12:03:57'),
(0x1c0185fcda6b490bb1c576efb0d3643f, 0xb8f07fb266fe404e8056891c75b586e5, 0, '2021-01-28 12:02:52', 3, '2021-01-28 12:03:57'),
(0x269c371f5e7b410189dad27fee11a364, 0xf77049c7d53a4375b671f7d9b2710416, 0, '2021-01-28 12:03:08', 3, '2021-01-28 12:03:57'),
(0x84cc2244dc2347798d2f1252348c79b8, 0xb410a4a4ddbe4c22ac7a2c7ae84ff184, 0, '2021-01-28 12:03:51', 3, '2021-01-28 12:03:57'),
(0xaed67f98169b4251b7e4d4a59d9d3f8b, 0xb410a4a4ddbe4c22ac7a2c7ae84ff184, 0, '2021-01-28 12:03:53', 3, '2021-01-28 12:03:57'),
(0x9dfa068e27fc47cba841e5e489dcd3b4, 0x210da323a32d4174a5695780c87c943f, 0, '2021-01-28 12:36:48', 2, '2021-01-28 12:36:48'),
(0x2f8fbe54f3254748b48a772842669fe7, 0x210da323a32d4174a5695780c87c943f, 0, '2021-01-28 12:36:48', 3, '2021-01-28 12:37:40'),
(0x19d111544f014b1994e4f61795298df2, 0x874e24ac8e1942c895bfb59bc7242141, 0, '2021-01-28 12:36:50', 3, '2021-01-28 12:37:40'),
(0xdeeee00afecd49119ea605668c473ea9, 0x82daefa3d4974250bab477e9fca02a1d, 0, '2021-01-28 12:37:13', 3, '2021-01-28 12:37:40'),
(0x60806d3b2f4846a7bb3fdba235516ad9, 0x210da323a32d4174a5695780c87c943f, 0, '2021-01-28 12:37:40', 3, '2021-01-28 12:37:40'),
(0x75a333fa11bb4a51bea705db420b02b6, 0x11a3eebfa1384c6381fec118ae063bd9, 0, '2021-01-28 12:41:28', 2, '2021-01-28 12:41:29'),
(0xd9895d99cc39414db987fbc6d63a39ff, 0x11a3eebfa1384c6381fec118ae063bd9, 0, '2021-01-28 12:41:29', 3, '2021-01-28 12:41:35'),
(0x917e924c2e5747bda80b72c3deb34a75, 0x11a3eebfa1384c6381fec118ae063bd9, 0, '2021-01-28 12:41:31', 3, '2021-01-28 12:41:35'),
(0x9ad031df870c4e9f8c029751a1c26445, 0x2874542bb7dd4154a0be2b214df080c2, 0, '2021-01-28 12:43:28', 2, '2021-01-28 12:43:29'),
(0xdb754a772cb74107a167539e0c13cc86, 0x2874542bb7dd4154a0be2b214df080c2, 0, '2021-01-28 12:43:29', 3, '2021-01-28 12:44:03'),
(0x1c31741f3ab94b3bbcff08c3fc7ffbaf, 0xe39d9633645f49e39643517e9ee50c7d, 0, '2021-01-28 12:43:32', 3, '2021-01-28 12:44:03'),
(0xa6fdcdd852d34201a19a202dfe1da889, 0xb9094caa0c29473bbb04b18a7f8cfc19, 0, '2021-01-28 12:43:32', 3, '2021-01-28 12:44:03'),
(0x55c90497dd1a47f7b6c3627b1e310498, 0x2874542bb7dd4154a0be2b214df080c2, 0, '2021-01-28 12:44:03', 3, '2021-01-28 12:44:03'),
(0x530d8237a81345b5b7c578707bd237f3, 0x7cbade68f86444fb9ab7f99386ac6502, 0, '2021-01-28 12:53:38', 0, '2021-01-28 12:56:22'),
(0x1e918d2794a140dc95f87b61a91de2f4, 0x39d56c6d5e5e4bc09818f740a3dbdca3, 0, '2021-01-28 12:53:40', 0, '2021-01-28 13:16:22'),
(0xf421ea8919684f6d91c4ae10c9130370, 0xbead9cbc3a714956a0dd92b1aef57cfe, 2, '2021-01-28 12:49:05', 2, '2021-01-28 12:49:05'),
(0xe14d38bfb70d436ab7a1a1c3f04c6e3e, 0xa837f524fdd94d6b830440b9a461aa9c, 0, '2021-01-28 12:49:06', 3, '2021-01-28 12:53:11'),
(0x03c218016ea3441591e17b2950b80096, 0x8cd4cb75e9224344b9ae9611d210025b, 0, '2021-01-28 12:49:07', 3, '2021-01-28 12:53:11'),
(0xa18b89a79ecb43eb9abd41c8c8ee5991, 0x6e1a042be684410881d8709b1f1392ec, 0, '2021-01-28 12:52:45', 2, '2021-01-28 12:52:46'),
(0x7f03314a1c454223977d3869c1e69ce3, 0x6e1a042be684410881d8709b1f1392ec, 0, '2021-01-28 12:52:46', 3, '2021-01-28 12:53:11'),
(0x41a6ec74352349999da727e0e97c7e5f, 0x9dcd1a12b75a443e90f19409763f98be, 0, '2021-01-28 12:52:51', 3, '2021-01-28 12:53:11'),
(0x8fe1a4c1cf394b65a3a1b466cd298c14, 0x9dcd1a12b75a443e90f19409763f98be, 0, '2021-01-28 12:52:54', 2, '2021-01-28 12:52:55'),
(0x7ddacdcc2ba449fa98f0751d06c3f9ab, 0x9dcd1a12b75a443e90f19409763f98be, 0, '2021-01-28 12:52:58', 2, '2021-01-28 12:52:59'),
(0xaf2b0e9dabb84a4c86f0206c691e5312, 0x6e1a042be684410881d8709b1f1392ec, 0, '2021-01-28 12:53:05', 3, '2021-01-28 12:53:11'),
(0x3783a9d230104a2ba79cfae4f2baaad8, 0xbc3086d25a924f338dc4783ffe81a318, 0, '2021-01-28 12:56:46', 2, '2021-01-28 12:56:48'),
(0x9710282a9e644902a28b97ac9116dec4, 0xbc3086d25a924f338dc4783ffe81a318, 0, '2021-01-28 12:56:48', 3, '2021-01-28 12:57:45'),
(0x864155301f87455681259453d7339757, 0xbcfb568981cc4edba83ea50a10515757, 0, '2021-01-28 12:56:51', 3, '2021-01-28 12:57:45'),
(0xb09d2629428744478a22c70c8647ce55, 0xbcfb568981cc4edba83ea50a10515757, 0, '2021-01-28 12:56:57', 3, '2021-01-28 12:57:45'),
(0xca457c82a0db4950aea030e1edaaf5a4, 0xbc3086d25a924f338dc4783ffe81a318, 0, '2021-01-28 12:57:45', 3, '2021-01-28 12:57:45'),
(0x3719e65ce036451ebe5be6bfdf295737, 0x3b983370302c48c294d8a703e190b294, 0, '2021-01-28 13:00:05', 3, '2021-01-28 13:03:04'),
(0x2c00fbace80b45b5aee1a238fa656c88, 0x3b983370302c48c294d8a703e190b294, 0, '2021-01-28 13:01:36', 3, '2021-01-28 13:03:04'),
(0x50b52e6681204895857c529e83373193, 0xb1177f6a64404703acdf6e3e7526bd84, 0, '2021-01-28 13:02:57', 2, '2021-01-28 13:02:58'),
(0x2d387a261a354bea89e4c137099288ee, 0xb1177f6a64404703acdf6e3e7526bd84, 0, '2021-01-28 13:02:58', 3, '2021-01-28 13:03:04'),
(0x76161bedf406413885cd7504e34f753f, 0xb1177f6a64404703acdf6e3e7526bd84, 0, '2021-01-28 13:03:00', 3, '2021-01-28 13:03:04'),
(0x6b0a58cf057c4ea2aed41fd96b566d74, 0xa120261d83d8459b92e092ac6ed65507, 0, '2021-01-28 13:36:03', 0, '2021-01-28 13:46:02'),
(0xc3ce29268bed4010a7ca7d49a13d733a, 0x8f27ce39eb764446b9cb2a5459433288, 0, '2021-01-28 13:36:05', 3, '2021-01-28 13:48:00'),
(0x9c1dbb3039104378a28ee169a4bc8c17, 0xe4eb098c61db4533a92c336080a6cc92, 0, '2021-01-28 13:36:08', 0, '2021-01-28 13:46:02'),
(0xab1ac155cad64eea85509da07ebdee8a, 0x8453ccf3d6104d36bac625d8a7d20937, 0, '2021-01-28 13:36:09', 0, '2021-01-28 13:46:02'),
(0x2176279362554be68df6ecff656241bb, 0xd7211c7827cb458f99d69b05fbdb2e20, 0, '2021-01-28 13:36:10', 0, '2021-01-28 13:46:02'),
(0x4c310df532aa4d308f6572f8069f2e30, 0x8453ccf3d6104d36bac625d8a7d20937, 0, '2021-01-28 13:36:13', 0, '2021-01-28 13:46:02'),
(0x9ffd9e0bedac42939c4b5c8d3d5ce17b, 0x543b5052e082458cad2e3020a9ee6fa5, 0, '2021-01-28 13:36:17', 3, '2021-01-28 13:48:00'),
(0x64d95300da7148ed89b835b0aaf9e6a4, 0xb52d47f9322146c8b757bb7bb5f73a61, 0, '2021-01-28 13:41:36', 0, '2021-01-28 13:46:02'),
(0xdf9f4afd5499418b8cbd23c3ea10c3c5, 0x8453ccf3d6104d36bac625d8a7d20937, 0, '2021-01-28 13:45:54', 3, '2021-01-28 13:48:00'),
(0x5030b89a475d4258b537a8aa9151d658, 0x7b14d7b1bb48413b94548bce5f4e4bc7, 0, '2021-01-28 13:47:13', 3, '2021-01-28 13:48:00'),
(0xd56833f63bb146f2a78e71857796d0b3, 0x300bf0457a604292bad4a4c27ea5b1bc, 0, '2021-01-28 13:48:07', 0, '2021-01-28 13:58:07'),
(0x43dc13a8fef5438391334b942e516cb3, 0x300bf0457a604292bad4a4c27ea5b1bc, 0, '2021-01-28 13:48:08', 0, '2021-01-28 16:18:07'),
(0x0a1b7a8e3e774abdbe96e4954ef37101, 0x3cba7e88497949d3b9c965869283207c, 0, '2021-01-28 15:25:03', 0, '2021-01-28 16:18:07');

-- --------------------------------------------------------

--
-- Table structure for table `WindowCaption`
--

CREATE TABLE `WindowCaption` (
  `Id` int(11) NOT NULL,
  `WindowGuid` binary(16) NOT NULL,
  `Timestamp` datetime NOT NULL,
  `CaptionHash` binary(20) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `WindowCaption`
--

INSERT INTO `WindowCaption` (`Id`, `WindowGuid`, `Timestamp`, `CaptionHash`) VALUES
(19412, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-08 21:11:18', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19413, 0x0f628a3e8e1d4d659d438f37f3cff3f3, '2020-10-08 21:11:19', 0xbce06414177f72ab70e6387b6af9f8ceef0d6049),
(19414, 0x86671a5db7104a18aef0140573bddf21, '2020-10-08 21:11:22', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19415, 0x7b93bc98b9ac4f05b9eb07fa678297a8, '2020-10-08 21:11:23', 0xc234a876817076973c4a1d48801cc0c69056a97a),
(19416, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-08 21:49:26', 0xc68313d5b8d498cba66410a8aa59956d7cd9a270),
(19417, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-09 09:23:35', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19418, 0x94bda59bbb3d44cbba3d07cadb8d61a5, '2020-10-09 09:57:41', 0x30d3d479ada60b285e9f67693340da75d3074380),
(19419, 0x346c0bf1c14f4754867e67a6b58a5b03, '2020-10-09 09:57:44', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19420, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-09 09:57:44', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19421, 0x346c0bf1c14f4754867e67a6b58a5b03, '2020-10-09 09:57:47', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19422, 0xce2e502eefd74b668a57d94e3ae32e11, '2020-10-09 09:57:49', 0x861d556d11407f728c2a1fdd71238fcbc92be417),
(19423, 0x8cd9607c314e4b8f8a9d55a51a94da26, '2020-10-09 09:57:53', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19424, 0xb438d11f4b584cc1babcba64fe6eba41, '2020-10-09 09:57:54', 0x861d556d11407f728c2a1fdd71238fcbc92be417),
(19425, 0x9227a256e94140b6bf1bb943ebdc42a6, '2020-10-09 09:58:12', 0xa36890402c9aadaa656cdc2333870781ddd88210),
(19426, 0xa32730f915fb4940860e455cec5c39d8, '2020-10-09 09:58:41', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19427, 0x308a7e7ddfd743fcb62e8544c3e7762d, '2020-10-09 09:59:20', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19428, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-09 09:59:50', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19429, 0x5cc13856d53341e68e5eb87dbd100b2b, '2020-10-09 09:59:51', 0xe7b39d044b44da5a01767e01180198049f9a69c0),
(19430, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-09 09:59:53', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19431, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-09 10:37:07', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19432, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-09 10:37:40', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19433, 0xc7511c35475c47d69b11702fd9df52b9, '2020-10-09 10:37:42', 0x84a0ae1279ad6744cda5c78f82cf226605cf9ea5),
(19434, 0xa5632aa12dbe4b97a2e02232dc92b00a, '2020-10-09 10:38:05', 0x239604f66a8526b306cc96ecac6077a748a52527),
(19435, 0x80f6c041c1c5491dada07799653ca038, '2020-10-09 11:33:58', 0x4b55c22fe5cbd069a3b933084a56513486ad9673),
(19436, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-09 11:38:28', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19437, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-09 14:05:15', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19438, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-09 14:05:16', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19439, 0x1472c69fcfd44425a0d4ed15c7dd64b4, '2020-10-09 14:05:20', 0xc7f73bb54d928922c3838bb789ee9fb8a5b1eb37),
(19440, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-09 16:02:47', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19441, 0xd77f238a2b7d4076b58f6ffbc8cf007f, '2020-10-09 16:02:52', 0x25e6862f03e947e62feccc08da8f82e1672df77b),
(19442, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-09 16:04:39', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19443, 0x3c2a5e122bf54ce8a5931ca4dc7f998f, '2020-10-09 16:04:41', 0x9e774ec7821954304b14d55b57cda21fb7ad82a3),
(19444, 0xa5b7ef0391dd4560a47612f408592e41, '2020-10-09 16:05:27', 0x85dfa32c97d8618d1bea083609e2c8a29845abe5),
(19445, 0x030b4cb4de834d58a7079e4cf0fcb444, '2020-10-09 16:06:52', 0x68074b808a6b4cb6bfdef8565357226035058dd9),
(19446, 0xddf28a0e228446709d8f30bdd1f66218, '2020-10-09 16:06:57', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19447, 0x86671a5db7104a18aef0140573bddf21, '2020-10-09 16:07:00', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19448, 0x34b7e981d1e3472493638f894497d471, '2020-10-09 16:07:14', 0xf90905a5a596c7e61ccf4398d40a07135503a74d),
(19449, 0x857585919ded4474889fa5f47c6cf833, '2020-10-09 16:07:30', 0x68074b808a6b4cb6bfdef8565357226035058dd9),
(19450, 0x48ccfbb6fe2a4fc68a8f35eecdec20e8, '2020-10-09 16:07:34', 0xf90905a5a596c7e61ccf4398d40a07135503a74d),
(19451, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-09 17:38:16', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19452, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-09 20:03:07', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19453, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-10 08:38:16', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19454, 0xb307f9dd235145df9c750f7ba6284e16, '2020-10-10 08:41:45', 0xda93edccee355fc37299b8a267b8aa21314028a3),
(19455, 0x6e34d0b4d2e14599a48bb9eab55aeb35, '2020-10-10 09:54:41', 0x16b6e0c696afc500fe76af1de5165a0563e80afc),
(19456, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-10 09:55:46', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19457, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-10 11:25:52', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19458, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-10 13:05:23', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19459, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-10 14:08:54', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19460, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-10 15:35:57', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19461, 0x753ca8610e5548e885dc4b714b25a973, '2020-10-10 17:20:33', 0xf90905a5a596c7e61ccf4398d40a07135503a74d),
(19462, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-10 20:50:21', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19463, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-11 17:11:23', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19464, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-11 17:11:51', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19465, 0xb5c9ab9aec454e9ea3b3fac5a9dac0a0, '2020-10-11 17:12:49', 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac),
(19466, 0x14fbefd9a24e4defa0c1727de0df4ffe, '2020-10-11 17:13:16', 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3),
(19467, 0x9cd0a78a9cae4e0981892a92d40c7acb, '2020-10-11 18:15:52', 0x3708503c7482a457e0890c79ea974f5f55e42998),
(19468, 0x0e2c28222e6547aabe4253acbda4ca17, '2020-10-11 21:16:53', 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac),
(19469, 0xa23762ab99654d278f7c3ed4be11e741, '2020-10-11 21:17:18', 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3),
(19470, 0xb822a076fd7541cda3d6ced62c4743b4, '2020-10-11 21:17:36', 0x934c3707686055a00809e88af9c94a5dc9f3645d),
(19471, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-11 21:17:58', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19472, 0x01ed35a7f831451dad1d0fd44913b7b1, '2020-10-11 21:18:02', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19473, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-12 08:32:46', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19474, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-12 09:04:29', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19475, 0x00a8aed527a14aa49bfd301e35fb752b, '2020-10-12 11:36:50', 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3),
(19476, 0xb3a5b17bd0704336aec4894a4fbdf903, '2020-10-12 12:39:28', 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac),
(19477, 0x7a3654ca37c04706a470fae818853006, '2020-10-12 12:39:44', 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3),
(19478, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-12 13:39:29', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19479, 0x8331fc3b0ee648a484836998a3b24e10, '2020-10-12 15:29:24', 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac),
(19480, 0x262ebd3c0923487596e661f19afa246d, '2020-10-12 15:29:42', 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3),
(19481, 0x75b7e61c300748999e49595634c9bbfd, '2020-10-12 17:25:49', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19482, 0xc24e47add0a842d0a0c718e780d25a08, '2020-10-12 17:57:21', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19483, 0xbce64f6e22b1459b81cd78df0cfe1abb, '2020-10-12 17:57:22', 0xe931cb5b030b0b23b76dc4c2cda72c59d8286727),
(19484, 0xc24e47add0a842d0a0c718e780d25a08, '2020-10-12 17:57:25', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19485, 0x0ca6854fce8f4c888430831a6404651b, '2020-10-12 17:57:29', 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca),
(19486, 0x942a6705ba474df2bbf3aac143604455, '2020-10-12 17:57:32', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19487, 0xb55ebbb911cd49cfbe2d44d94d6d6223, '2020-10-12 17:57:33', 0xbce06414177f72ab70e6387b6af9f8ceef0d6049),
(19488, 0x456cf95465044df48b67bb2b16333d4c, '2020-10-12 17:57:36', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19489, 0xeb0c64f212a34be999bfb2c81c8ea6da, '2020-10-12 17:57:38', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19490, 0xb2c28a1a08ca4092ac68448fbcba8093, '2020-10-12 18:03:53', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19491, 0x942a6705ba474df2bbf3aac143604455, '2020-10-12 18:38:30', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19492, 0x456cf95465044df48b67bb2b16333d4c, '2020-10-12 18:38:31', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19493, 0x60ecd2caf63547868441544eea6a9c58, '2020-10-12 18:38:32', 0x68074b808a6b4cb6bfdef8565357226035058dd9),
(19494, 0x942a6705ba474df2bbf3aac143604455, '2020-10-12 18:45:52', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19495, 0xde37aa5f6773486f9ca06b246b3273fd, '2020-10-12 18:46:51', 0xae3a122d13659d401f9237f1ea3f0c8dbd1d3dac),
(19496, 0x456cf95465044df48b67bb2b16333d4c, '2020-10-12 18:47:01', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19497, 0xda83fce51e9f4b95b46b0d21ebbef85b, '2020-10-12 18:47:01', 0x700869dc5e37deb64f3dc9bf4596ad870260953e),
(19498, 0xc01b357f98674ceb8fc34ceb6d32f4ba, '2020-10-12 18:47:06', 0xcf9b77061f7b3126b49d50a6fa68f7ca8c26b7a3),
(19499, 0xfe150bd1a0504ffa9cda7e8c2cf1a81b, '2020-10-12 18:47:23', 0xbc0792d8dc81e8aa30b987246a5ce97c40cd6833),
(19500, 0x2a935be5d33b41cd848121f31a34013e, '2020-10-12 18:47:28', 0x9b36bb572313d09c828142f3e5fd6c5d647f6da1),
(19501, 0xf7579135180642f3a17d2f700ee75d9c, '2020-10-12 18:47:32', 0xfd701b814e2f2bc7e9d28c51a98bc061e7d100e8),
(19502, 0x5941a9df219344949513ebc5923a1a59, '2020-10-12 18:47:35', 0xec09ef5518870dc1c12ab00f949d224b7a329397),
(19503, 0xde9bf652c8834755a3036332e1d80c9a, '2020-10-12 18:47:46', 0xec09ef5518870dc1c12ab00f949d224b7a329397),
(19504, 0x5752d45455234ebca3bea1cf5944656b, '2020-10-12 18:47:50', 0xe86d6956c2fad54938e3bc8f2087e0ec793c9ed8),
(19505, 0x57ef37e07659480799e3437878514c0c, '2020-10-12 18:48:21', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19506, 0x64c5128e4bac458dba7a01e9bb569fb6, '2020-10-12 18:48:24', 0xdfd8c9ae0685b730be6f0e814c37f271ac9a04ca),
(19507, 0x3658b1980cbc40e783b6e6f50d8212f5, '2020-10-12 18:48:27', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19508, 0x4f496ad0637241ab8ef1005cfdfe806d, '2020-10-12 18:48:30', 0x68074b808a6b4cb6bfdef8565357226035058dd9),
(19509, 0x2a1beb6b739b46adacc1da06476db4b6, '2020-10-12 19:28:42', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19510, 0x2a1beb6b739b46adacc1da06476db4b6, '2020-10-12 22:29:06', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19511, 0xa371a0c6ba2745ae8d104110dcfb5a66, '2020-10-12 22:34:15', 0x5ad76e5ffade2083650ab49c4fd3126889c0aa79),
(19512, 0x2a1beb6b739b46adacc1da06476db4b6, '2020-10-13 10:25:27', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19513, 0x2a1beb6b739b46adacc1da06476db4b6, '2020-10-13 15:44:54', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19514, 0x2a1beb6b739b46adacc1da06476db4b6, '2020-10-13 19:57:35', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19515, 0x2a1beb6b739b46adacc1da06476db4b6, '2020-10-13 21:05:34', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19516, 0x2a1beb6b739b46adacc1da06476db4b6, '2020-10-13 21:57:19', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19517, 0xbdc18b36147d4cd490068f2a92322880, '2021-01-15 18:52:13', 0xfd6c3ebf7befca9f8208f86c76e4d4180303745c),
(19518, 0x403c4a5dc9064309b4287497744efba0, '2021-01-15 18:52:20', 0xa8b54e27fa2fc066b9966aec17674105e91b5c83),
(19519, 0x4e9b98319db94464b67520aec7f23c4f, '2021-01-15 18:52:21', 0xe45b0d851ef773141d62688300d7eef70b835628),
(19520, 0x92600a156a57462ba50dac646e4c9bfc, '2021-01-15 18:52:33', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19521, 0x3fa0a0061d64434ea2f09147656e57f3, '2021-01-15 18:55:02', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19522, 0x72467c33bb5f41249d50cf7d1cec3696, '2021-01-15 18:55:03', 0xe45b0d851ef773141d62688300d7eef70b835628),
(19523, 0xc32a0ad4fb584e29bce23b441dde0524, '2021-01-15 18:55:09', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19524, 0xac96cbb344f74c8983b01937d6000af8, '2021-01-15 18:55:10', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19525, 0x844ef552a4354e70b439d37b402c02fc, '2021-01-15 18:55:33', 0xfd6c3ebf7befca9f8208f86c76e4d4180303745c),
(19526, 0x1acded27dfac4d8dae7967abc57c5329, '2021-01-15 18:55:37', 0xc7f73bb54d928922c3838bb789ee9fb8a5b1eb37),
(19527, 0x3fa0a0061d64434ea2f09147656e57f3, '2021-01-15 18:59:21', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19528, 0x7233397134bf436592cea6f137704e4d, '2021-01-15 18:59:26', 0xbce06414177f72ab70e6387b6af9f8ceef0d6049),
(19529, 0x4ac06d4ebacd4e848fbf3e4137c9784d, '2021-01-15 18:59:38', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19530, 0xf61a652d4c5e4888b84df0d28c4cec6a, '2021-01-15 18:59:40', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19531, 0xe542db60692c416f9d0042b69d0fd2be, '2021-01-15 21:06:23', 0x3f53c0c37c8bac3f42aea7ae88964453d55fa3ef),
(19532, 0xbf32ea112fe4486c8cadeb91bd5eee19, '2021-01-15 21:06:24', 0xfd6c3ebf7befca9f8208f86c76e4d4180303745c),
(19533, 0x04c74e5d3b5d4d0e8706a8558a5f84fc, '2021-01-15 21:06:28', 0x8bab4a28897ba36e90981fcea3873bddae54d39f),
(19534, 0xa38be478c28646929a959cecacb497cd, '2021-01-15 21:06:34', 0xbce06414177f72ab70e6387b6af9f8ceef0d6049),
(19535, 0x45fa22da23e048b890fedf53f8700e94, '2021-01-15 21:06:38', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19536, 0x48a8baa174714ac9ba51c309ebd04f81, '2021-01-15 21:06:40', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19537, 0x3786bc3371be4fe19471ca23967d6148, '2021-01-15 21:06:55', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19538, 0x8fbc89dab4e84799ad671edc9fd7170a, '2021-01-15 21:07:36', 0x8442c4fc6d2003c97d8dd741c082d1fbd73594b2),
(19539, 0x1fa43a30482f4745adf8f8264d90ac26, '2021-01-15 22:10:06', 0xc7f73bb54d928922c3838bb789ee9fb8a5b1eb37),
(19540, 0x5ad20f4b9c8d4993a0459d0f7f07fc0a, '2021-01-15 22:11:02', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19541, 0xac2ec6bc86714c3cb55ff9a819ad4aab, '2021-01-15 22:12:03', 0x87217c070a6681c89e1dd5985f1befb31c6f5e00),
(19542, 0x9c729f4b4bd84c879212ba4cbaaa963b, '2021-01-15 22:35:25', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19543, 0x95153000e6a44885b1feb226eb7ef498, '2021-01-15 23:01:05', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19544, 0x7be98828267a4ba9bbc84d0bee038250, '2021-01-28 03:30:48', 0x3f53c0c37c8bac3f42aea7ae88964453d55fa3ef),
(19545, 0x9a60d31229b144d89f037e8a70156203, '2021-01-28 03:30:49', 0xfd6c3ebf7befca9f8208f86c76e4d4180303745c),
(19546, 0x01574df1124747d0b03b7c50fff5e867, '2021-01-28 03:31:07', 0x8442c4fc6d2003c97d8dd741c082d1fbd73594b2),
(19547, 0x2cbf6ed461024173b6907e2b2902c239, '2021-01-28 03:32:21', 0x87217c070a6681c89e1dd5985f1befb31c6f5e00),
(19548, 0x1f71efecedc141fa84284fef57d7c23c, '2021-01-28 03:32:26', 0xc7f73bb54d928922c3838bb789ee9fb8a5b1eb37),
(19549, 0xdb863a1091ee43f2baf3b3efe8498382, '2021-01-28 03:32:29', 0xbce06414177f72ab70e6387b6af9f8ceef0d6049),
(19550, 0xa405435f1cf54550b2fb396b6314f8cb, '2021-01-28 03:32:32', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19551, 0x437cce1179084a0182935aa2f5b74923, '2021-01-28 03:32:34', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19552, 0x4ef751fb7361424eaf18e999cfd4481d, '2021-01-28 03:33:51', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19553, 0x57fe57945c0f4981a6248f1f03d4a1d1, '2021-01-28 03:34:34', 0x8442c4fc6d2003c97d8dd741c082d1fbd73594b2),
(19554, 0x6a8b0f630abe4060a679aee50164fa87, '2021-01-28 03:34:40', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19555, 0x97820623191047b98e9af511fe9b5536, '2021-01-28 03:35:08', 0x1cee310db88def77acd00a370e1182c62176751b),
(19556, 0x79bf9344dac546dbbb8f2b8a2887fec3, '2021-01-28 03:35:13', 0x1cee310db88def77acd00a370e1182c62176751b),
(19557, 0xb161c89ffc674380a2092c5c48394c59, '2021-01-28 03:35:27', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19558, 0x1a9188693564458682bd0fa8eaacd1c6, '2021-01-28 03:35:31', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19559, 0xa0a21c37e4c74e51821792a89782c19a, '2021-01-28 03:35:33', 0x867031b7fb705418af7ec58953a84060043aa5c7),
(19560, 0xd4e914ccb8004bb2ac15d1b14fefbafe, '2021-01-28 03:35:37', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19561, 0xc190001e156f4a558acdba4ba3959ab2, '2021-01-28 03:39:41', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19562, 0x92d94a06d1c748bfbe2b883b439ed856, '2021-01-28 03:40:12', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19563, 0x42dd78fc408044e2ac3cfe33b86fe72a, '2021-01-28 03:40:13', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19564, 0xb7cf07be3a1844309c2d99bd1d56e2d9, '2021-01-28 03:40:17', 0x8442c4fc6d2003c97d8dd741c082d1fbd73594b2),
(19565, 0x9dab3dfb70c94f09a24560d532dabc8f, '2021-01-28 03:40:25', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19566, 0x2ca29fb0ff684109a75a2102aeae7ccb, '2021-01-28 03:41:28', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19567, 0xbc469d61abd64932b73d4dfbd0d3a389, '2021-01-28 10:30:01', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19568, 0x3e5622e26067475b9b8a33eb07042980, '2021-01-28 10:30:02', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19569, 0xa5f10717da62438294c9b652e18338eb, '2021-01-28 10:30:07', 0x8442c4fc6d2003c97d8dd741c082d1fbd73594b2),
(19570, 0x200910d5c4da4d6988d5bec8e0e1ee93, '2021-01-28 10:30:22', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19571, 0xcca3ffc17f684a06ab69d102001b05e4, '2021-01-28 10:38:46', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19572, 0x4941c42c7c3b4b7cbfa56e882c45d3a3, '2021-01-28 10:38:47', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19573, 0x6b0752986e3444188872b44ab8134280, '2021-01-28 10:38:51', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19574, 0xce7d14ecd7a9450fbf4f7ed20250fc09, '2021-01-28 10:39:08', 0x46c7bedee2079e4db6baa34e516d3fc324506a20),
(19575, 0x8f1a77ad7bca4a54b6dff91165981f8b, '2021-01-28 10:39:10', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19576, 0x94d2302dabe749c3bee766a8c6d1a22f, '2021-01-28 10:43:06', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19577, 0x955de16c7fad4d768a813be504b975fb, '2021-01-28 11:54:50', 0xfd6c3ebf7befca9f8208f86c76e4d4180303745c),
(19578, 0x3fb5695fdd2c4c57b6c65a4e718df33e, '2021-01-28 11:54:54', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19579, 0xe9d54ba364304a879ec181d0005c2965, '2021-01-28 11:54:55', 0xbce06414177f72ab70e6387b6af9f8ceef0d6049),
(19580, 0x2923dc85d46341a4a33e7e0945905b3e, '2021-01-28 11:54:59', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19581, 0x1fbf43ca3507488295c1d0182d57c49a, '2021-01-28 11:55:01', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19582, 0xd3a9312f4ada4046b774d483693a570c, '2021-01-28 11:55:11', 0x8442c4fc6d2003c97d8dd741c082d1fbd73594b2),
(19583, 0xbc82ce5d2fc640cd87aee91eb074e2c9, '2021-01-28 11:55:25', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19584, 0xb323c58bc8084ace8c7bdac20f936822, '2021-01-28 11:56:09', 0x87217c070a6681c89e1dd5985f1befb31c6f5e00),
(19585, 0x780eb663867f489d94411635c535d170, '2021-01-28 11:56:12', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19586, 0xaaff84013e5944e6a6ad56185fc28de4, '2021-01-28 11:57:15', 0x1fdd1f8f26717db98e393bc64eab0d792e0c9f83),
(19587, 0xdadb191a1bd640b5809a72e0113ebdb7, '2021-01-28 11:57:20', 0x1fdd1f8f26717db98e393bc64eab0d792e0c9f83),
(19588, 0x5bbb941409ba41db87145802d56b84b8, '2021-01-28 11:57:35', 0x8442c4fc6d2003c97d8dd741c082d1fbd73594b2),
(19589, 0x02c45f6ba2dc4643a8a45d03acf64964, '2021-01-28 11:57:44', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19590, 0x76332a6ae006405a925b20bb28c44d05, '2021-01-28 11:59:21', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19591, 0x6eb953a3bb6740259cd5c56b8cdb824d, '2021-01-28 11:59:22', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19592, 0x89941cf87a5c48e7a434fd129932c97f, '2021-01-28 11:59:23', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19593, 0x8a493e56c055436eba8da952c0ac8070, '2021-01-28 11:59:25', 0x32faaecac742100f7753f0c1d0aa0add01b4046b),
(19594, 0x89941cf87a5c48e7a434fd129932c97f, '2021-01-28 11:59:27', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19595, 0x63c0cacb59a1419badb5e3bc54d3d42b, '2021-01-28 11:59:28', 0x500d1ad82b2a9e532e251e94d31de3f8a5cf4174),
(19596, 0x6d80cc7d2612480ba91aebae6d34deb8, '2021-01-28 11:59:33', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19597, 0x89941cf87a5c48e7a434fd129932c97f, '2021-01-28 12:00:22', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19598, 0xe276314f5d3c4b62bd130a5e8805d271, '2021-01-28 12:00:27', 0x87888589df2fb330a3cb379486bd9946462e45c2),
(19599, 0x23ac468c34904223882048b5831dbde9, '2021-01-28 12:01:04', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19600, 0xf5d6604c76304798bdef66693f102960, '2021-01-28 12:12:22', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19601, 0x557d9d8cb58b46bcb9b00ef83aba6927, '2021-01-28 12:12:24', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19602, 0xc82aa04204114de081f27a79996fc4b8, '2021-01-28 12:13:06', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19603, 0xc267f0dc6f4a4242a9eedabc4a2b1127, '2021-01-28 12:13:13', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19604, 0x6abd1d13a27a457ba845929dd8889c46, '2021-01-28 12:13:59', 0x8442c4fc6d2003c97d8dd741c082d1fbd73594b2),
(19605, 0x44d64f8a21d844ea8e480d0ab440ed3f, '2021-01-28 12:14:16', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19606, 0xe40c91cb9bd34a95ac11f35130abb744, '2021-01-28 12:31:49', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19607, 0x7b97ec98254b46e1ad88a32983fd581e, '2021-01-28 12:31:50', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19608, 0x1c8214d53f1c4558bea713ea0f9b31e6, '2021-01-28 12:31:53', 0xf54265a61dee6add95b1cdfcf884cb823cc415eb),
(19609, 0x6ee09a80abd24d81b902df2cf078c6c0, '2021-01-28 12:31:54', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19610, 0x1499ec87f55f4a089c518af47525199c, '2021-01-28 12:31:58', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19611, 0x8dd21a7a001d4388a160c796ce4e0ae1, '2021-01-28 12:32:03', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19612, 0x1a1cfa6e980547ab83443b5325fe6cb7, '2021-01-28 12:32:04', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19613, 0x21b6b67332a848d4aa01ad7ef1fadcbc, '2021-01-28 12:32:06', 0xc68313d5b8d498cba66410a8aa59956d7cd9a270),
(19614, 0x39067525936a460eba7692aa11d0b066, '2021-01-28 12:32:34', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19615, 0x574ca4d9d39c47639117f945ded61511, '2021-01-28 12:34:57', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19616, 0x0e0640b0477a491395afc89bde9f0a2c, '2021-01-28 12:35:00', 0xef979001e2b0653e396fb5f4feefd8a58cb130df),
(19617, 0x8dd21a7a001d4388a160c796ce4e0ae1, '2021-01-28 12:35:02', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19618, 0x90fb06040b7e4d9d9ce33bdb2965be90, '2021-01-28 12:35:03', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19619, 0x8dd21a7a001d4388a160c796ce4e0ae1, '2021-01-28 12:35:14', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19620, 0x41cbcc9486da46a3bb03edc7e71b3d1f, '2021-01-28 12:02:17', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19621, 0x4f3812c662ce4d7ba90cf2ab5fba6977, '2021-01-28 12:02:46', 0x3f4e898ebf91ddc4fc2e93862c37927fda7f0b9d),
(19622, 0x95797fc913ea46efb76bff5e3ced0967, '2021-01-28 12:02:46', 0x934c3707686055a00809e88af9c94a5dc9f3645d),
(19623, 0x1c0185fcda6b490bb1c576efb0d3643f, '2021-01-28 12:02:52', 0x934c3707686055a00809e88af9c94a5dc9f3645d),
(19624, 0x269c371f5e7b410189dad27fee11a364, '2021-01-28 12:03:08', 0xd0f53a38081a02ca70b90d627b26df3460aa8399),
(19625, 0x84cc2244dc2347798d2f1252348c79b8, '2021-01-28 12:03:51', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19626, 0xaed67f98169b4251b7e4d4a59d9d3f8b, '2021-01-28 12:03:53', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19627, 0x9dfa068e27fc47cba841e5e489dcd3b4, '2021-01-28 12:36:48', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19628, 0x2f8fbe54f3254748b48a772842669fe7, '2021-01-28 12:36:48', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19629, 0x19d111544f014b1994e4f61795298df2, '2021-01-28 12:36:50', 0x500d1ad82b2a9e532e251e94d31de3f8a5cf4174),
(19630, 0xdeeee00afecd49119ea605668c473ea9, '2021-01-28 12:37:13', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19631, 0x60806d3b2f4846a7bb3fdba235516ad9, '2021-01-28 12:37:40', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19632, 0x75a333fa11bb4a51bea705db420b02b6, '2021-01-28 12:41:28', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19633, 0xd9895d99cc39414db987fbc6d63a39ff, '2021-01-28 12:41:29', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19634, 0x917e924c2e5747bda80b72c3deb34a75, '2021-01-28 12:41:31', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19635, 0x9ad031df870c4e9f8c029751a1c26445, '2021-01-28 12:43:28', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19636, 0xdb754a772cb74107a167539e0c13cc86, '2021-01-28 12:43:29', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19637, 0x1c31741f3ab94b3bbcff08c3fc7ffbaf, '2021-01-28 12:43:32', 0x500d1ad82b2a9e532e251e94d31de3f8a5cf4174),
(19638, 0xa6fdcdd852d34201a19a202dfe1da889, '2021-01-28 12:43:32', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19639, 0x55c90497dd1a47f7b6c3627b1e310498, '2021-01-28 12:44:03', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19640, 0x530d8237a81345b5b7c578707bd237f3, '2021-01-28 12:53:38', 0xf54265a61dee6add95b1cdfcf884cb823cc415eb),
(19641, 0x1e918d2794a140dc95f87b61a91de2f4, '2021-01-28 12:53:40', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19642, 0xf421ea8919684f6d91c4ae10c9130370, '2021-01-28 12:49:05', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19643, 0xe14d38bfb70d436ab7a1a1c3f04c6e3e, '2021-01-28 12:49:06', 0x500d1ad82b2a9e532e251e94d31de3f8a5cf4174),
(19644, 0x03c218016ea3441591e17b2950b80096, '2021-01-28 12:49:07', 0x3f4e898ebf91ddc4fc2e93862c37927fda7f0b9d),
(19645, 0xa18b89a79ecb43eb9abd41c8c8ee5991, '2021-01-28 12:52:45', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19646, 0x7f03314a1c454223977d3869c1e69ce3, '2021-01-28 12:52:46', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19647, 0x41a6ec74352349999da727e0e97c7e5f, '2021-01-28 12:52:51', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19648, 0x8fe1a4c1cf394b65a3a1b466cd298c14, '2021-01-28 12:52:54', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19649, 0x7ddacdcc2ba449fa98f0751d06c3f9ab, '2021-01-28 12:52:58', 0x3bf0f4bc7abb208090f83abfb12dbe406a976093),
(19650, 0xaf2b0e9dabb84a4c86f0206c691e5312, '2021-01-28 12:53:05', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19651, 0x3783a9d230104a2ba79cfae4f2baaad8, '2021-01-28 12:56:46', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19652, 0x9710282a9e644902a28b97ac9116dec4, '2021-01-28 12:56:48', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19653, 0x864155301f87455681259453d7339757, '2021-01-28 12:56:51', 0x3f4e898ebf91ddc4fc2e93862c37927fda7f0b9d),
(19654, 0xb09d2629428744478a22c70c8647ce55, '2021-01-28 12:56:57', 0x4a8c15758f800b132562a8c0bbe0d98cf8b91f45),
(19655, 0xca457c82a0db4950aea030e1edaaf5a4, '2021-01-28 12:57:45', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19656, 0x3719e65ce036451ebe5be6bfdf295737, '2021-01-28 13:00:05', 0x7d86a4dd428235602d3a451901479723b6d49d16),
(19657, 0x2c00fbace80b45b5aee1a238fa656c88, '2021-01-28 13:01:36', 0x7ae16a4d76fbaa7104f9e4a6946046d413e23793),
(19658, 0x50b52e6681204895857c529e83373193, '2021-01-28 13:02:57', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19659, 0x2d387a261a354bea89e4c137099288ee, '2021-01-28 13:02:58', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19660, 0x76161bedf406413885cd7504e34f753f, '2021-01-28 13:03:00', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19661, 0x6b0a58cf057c4ea2aed41fd96b566d74, '2021-01-28 13:36:03', 0x3f53c0c37c8bac3f42aea7ae88964453d55fa3ef),
(19662, 0xc3ce29268bed4010a7ca7d49a13d733a, '2021-01-28 13:36:05', 0xfd6c3ebf7befca9f8208f86c76e4d4180303745c),
(19663, 0x9c1dbb3039104378a28ee169a4bc8c17, '2021-01-28 13:36:08', 0xc7f73bb54d928922c3838bb789ee9fb8a5b1eb37),
(19664, 0xab1ac155cad64eea85509da07ebdee8a, '2021-01-28 13:36:09', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19665, 0x2176279362554be68df6ecff656241bb, '2021-01-28 13:36:10', 0xbce06414177f72ab70e6387b6af9f8ceef0d6049),
(19666, 0x4c310df532aa4d308f6572f8069f2e30, '2021-01-28 13:36:13', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19667, 0x9ffd9e0bedac42939c4b5c8d3d5ce17b, '2021-01-28 13:36:17', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19668, 0x64d95300da7148ed89b835b0aaf9e6a4, '2021-01-28 13:41:36', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19669, 0xdf9f4afd5499418b8cbd23c3ea10c3c5, '2021-01-28 13:45:54', 0x87217c070a6681c89e1dd5985f1befb31c6f5e00),
(19670, 0x5030b89a475d4258b537a8aa9151d658, '2021-01-28 13:47:13', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19671, 0xd56833f63bb146f2a78e71857796d0b3, '2021-01-28 13:48:07', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19672, 0x43dc13a8fef5438391334b942e516cb3, '2021-01-28 13:48:08', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19673, 0x0a1b7a8e3e774abdbe96e4954ef37101, '2021-01-28 15:25:03', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19674, 0x0a1b7a8e3e774abdbe96e4954ef37101, '2021-01-28 16:18:06', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19675, 0x5d94f7f0616c427780d53ac6ba2dc050, '2021-03-07 12:17:52', 0xae52aaf365a17d712c2456c891a2d0fe5c44c884),
(19676, 0x24a5e171ac90493aa5c54afcff6cea69, '2021-03-07 12:17:53', 0x5cbd584046863bc7b753e57e8681a98a87f36f0f),
(19677, 0xb6dcdec78ecb48fba1dd5411259701ce, '2021-03-07 12:18:01', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19678, 0x0667edddac684c02a69bfb37ba35a944, '2021-03-07 12:18:02', 0x474c797713f37901928aafb6adbae0241d1750bd),
(19679, 0x2fc7f703b1a04ef9bf4d866c8074f61b, '2021-03-07 12:18:03', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19680, 0xb6dcdec78ecb48fba1dd5411259701ce, '2021-03-07 12:50:39', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19681, 0x68f43a4780474281ba16ecc5b77c4642, '2021-03-07 13:24:40', 0xe507d973f6b81e32f537e3a42847d1c8663d6d47),
(19682, 0x9d13dbdfe3f745908e62eb9f368cabcf, '2021-03-07 14:03:04', 0x3f53c0c37c8bac3f42aea7ae88964453d55fa3ef),
(19683, 0x086136ce78aa495d9c6b18dd7283bfd0, '2021-03-07 14:03:08', 0xfd6c3ebf7befca9f8208f86c76e4d4180303745c),
(19684, 0x03e01128fc6a4db58b16742d03b3c571, '2021-03-07 14:19:03', 0x16c7c95dec4da617735b7aff765457fd261a7da7),
(19685, 0xc2d3cb6cbd07453b8453cb5d5ad3d091, '2021-03-07 14:19:14', 0xc7f73bb54d928922c3838bb789ee9fb8a5b1eb37),
(19686, 0x16d19b3ed212475cb147fb8d706381c2, '2021-03-07 14:49:48', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19687, 0x16d19b3ed212475cb147fb8d706381c2, '2021-03-07 15:25:33', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19688, 0xe9e91c2d1b2d4a43b9407e6c7c2a5543, '2021-03-07 19:22:46', 0xe507d973f6b81e32f537e3a42847d1c8663d6d47),
(19689, 0x16d19b3ed212475cb147fb8d706381c2, '2021-03-07 20:30:45', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19690, 0x16d19b3ed212475cb147fb8d706381c2, '2021-03-07 20:40:29', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19691, 0x1bef22cab4344186a29699cd5c41a126, '2021-03-08 11:52:17', 0x87217c070a6681c89e1dd5985f1befb31c6f5e00),
(19692, 0x16d19b3ed212475cb147fb8d706381c2, '2021-03-08 14:00:21', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19693, 0x16d19b3ed212475cb147fb8d706381c2, '2021-03-08 19:45:58', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19694, 0xaa083b802e024194869e9365b3294f27, '2021-03-08 20:41:58', 0x3f53c0c37c8bac3f42aea7ae88964453d55fa3ef),
(19695, 0xacbcf2a606a844c69b06423c9129136b, '2021-03-08 20:41:59', 0xda39a3ee5e6b4b0d3255bfef95601890afd80709),
(19696, 0xb8ce7c354e1d4bbdb8d96b9a8518a2bd, '2021-03-08 20:42:01', 0xfd6c3ebf7befca9f8208f86c76e4d4180303745c);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `AccountUser`
--
ALTER TABLE `AccountUser`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `Activation`
--
ALTER TABLE `Activation`
  ADD PRIMARY KEY (`Guid`);

--
-- Indexes for table `ApplicationEvent`
--
ALTER TABLE `ApplicationEvent`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `ApplicationUsage`
--
ALTER TABLE `ApplicationUsage`
  ADD PRIMARY KEY (`UserId`,`EnvironmentId`,`ModuleId`,`Date`) USING BTREE;

--
-- Indexes for table `Architecture`
--
ALTER TABLE `Architecture`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `Caption`
--
ALTER TABLE `Caption`
  ADD PRIMARY KEY (`Hash`);

--
-- Indexes for table `Comment`
--
ALTER TABLE `Comment`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `Computer`
--
ALTER TABLE `Computer`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `Config`
--
ALTER TABLE `Config`
  ADD PRIMARY KEY (`Name`),
  ADD UNIQUE KEY `Name` (`Name`);

--
-- Indexes for table `Cpu`
--
ALTER TABLE `Cpu`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `DateRange`
--
ALTER TABLE `DateRange`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `Device`
--
ALTER TABLE `Device`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `DeviceCpu`
--
ALTER TABLE `DeviceCpu`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `DeviceType`
--
ALTER TABLE `DeviceType`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `Domain`
--
ALTER TABLE `Domain`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `Name` (`Name`);

--
-- Indexes for table `Environment`
--
ALTER TABLE `Environment`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `Event`
--
ALTER TABLE `Event`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `Label` (`Label`);

--
-- Indexes for table `ExternalDevice`
--
ALTER TABLE `ExternalDevice`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `Focus`
--
ALTER TABLE `Focus`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `Keystroke`
--
ALTER TABLE `Keystroke`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`),
  ADD UNIQUE KEY `KeystrokeIndex` (`WindowId`,`Timestamp`);

--
-- Indexes for table `Module`
--
ALTER TABLE `Module`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `OSVersion`
--
ALTER TABLE `OSVersion`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `Path`
--
ALTER TABLE `Path`
  ADD PRIMARY KEY (`Hash`),
  ADD UNIQUE KEY `Hash` (`Hash`);

--
-- Indexes for table `Process`
--
ALTER TABLE `Process`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `Screenshot`
--
ALTER TABLE `Screenshot`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `ScreenshotFile`
--
ALTER TABLE `ScreenshotFile`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `Hash` (`Hash`);

--
-- Indexes for table `Service`
--
ALTER TABLE `Service`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `ServiceBlock`
--
ALTER TABLE `ServiceBlock`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `Session`
--
ALTER TABLE `Session`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `SessionBlock`
--
ALTER TABLE `SessionBlock`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `SessionIdle`
--
ALTER TABLE `SessionIdle`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `Settings`
--
ALTER TABLE `Settings`
  ADD PRIMARY KEY (`Hash`);

--
-- Indexes for table `Site`
--
ALTER TABLE `Site`
  ADD PRIMARY KEY (`Hash`),
  ADD UNIQUE KEY `Url` (`Dns`);

--
-- Indexes for table `SiteCategory`
--
ALTER TABLE `SiteCategory`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `Url`
--
ALTER TABLE `Url`
  ADD PRIMARY KEY (`Hash`);

--
-- Indexes for table `User`
--
ALTER TABLE `User`
  ADD PRIMARY KEY (`Id`);

--
-- Indexes for table `WebInfo`
--
ALTER TABLE `WebInfo`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `WebSiteUsage`
--
ALTER TABLE `WebSiteUsage`
  ADD PRIMARY KEY (`UserId`,`EnvironmentId`,`SiteHash`,`Date`) USING BTREE;

--
-- Indexes for table `Window`
--
ALTER TABLE `Window`
  ADD PRIMARY KEY (`Guid`),
  ADD UNIQUE KEY `Guid` (`Guid`);

--
-- Indexes for table `WindowCaption`
--
ALTER TABLE `WindowCaption`
  ADD PRIMARY KEY (`Id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `Computer`
--
ALTER TABLE `Computer`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `Cpu`
--
ALTER TABLE `Cpu`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `Device`
--
ALTER TABLE `Device`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `DeviceCpu`
--
ALTER TABLE `DeviceCpu`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `DeviceType`
--
ALTER TABLE `DeviceType`
  MODIFY `Id` tinyint(4) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `Domain`
--
ALTER TABLE `Domain`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `Environment`
--
ALTER TABLE `Environment`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `Event`
--
ALTER TABLE `Event`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `Module`
--
ALTER TABLE `Module`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `OSVersion`
--
ALTER TABLE `OSVersion`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `Screenshot`
--
ALTER TABLE `Screenshot`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `ScreenshotFile`
--
ALTER TABLE `ScreenshotFile`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `SessionIdle`
--
ALTER TABLE `SessionIdle`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `SiteCategory`
--
ALTER TABLE `SiteCategory`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `User`
--
ALTER TABLE `User`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `WindowCaption`
--
ALTER TABLE `WindowCaption`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19697;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
