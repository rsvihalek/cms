-- phpMyAdmin SQL Dump
-- version 4.8.5
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Oct 08, 2020 at 11:53 PM
-- Server version: 10.0.34-MariaDB
-- PHP Version: 7.2.2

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
  `DateRangeId` tinyint(4) NOT NULL DEFAULT '0',
  `UserId` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `AccountUser`
--

INSERT INTO `AccountUser` (`Id`, `AccountId`, `DateRangeId`, `UserId`) VALUES
(1, 1, 0, 1);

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
(0x0cd9421204f6489e83296002334b0b32, 0xd716e475f68511e88b94cef76c35c748, 1);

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
(1, 1, 4, '2020-10-08', 1545);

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
(0x9824c263d156a1d4242022da738dc2869ca7bcc1, 'Avast | Bezplatný antivirus a VPN | 100 % zdarma a intuitivní and 1 more page - Personal - Microsoft​ Edge');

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
(1, 'DESKTOP-M0V8HS9');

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
(1, 'Intel(R) Core(TM) i9-9820X CPU @ 3.30GHz', 'Intel64 Family 6 Model 85 Stepping 4');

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
(1, 0xd79ba4fb9cc83cd5213f1eccde95adbeb814f7ae, 1);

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
(1, 1, 0, 1);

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
(2, 'DESKTOP-M0V8HS9');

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
(1, 1, 0xbe2f1f5ec0ba49b196e7d1010549269b, 1, 1, 1);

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
(0x3accc9683ecf48478492df1f7b3e1ed2, 0x45be7e26b6b349ac874c0c448dda9a48, '2020-10-08 21:37:08', '2020-10-08 21:49:26');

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
  `Icon` blob COMMENT 'not used anywhere'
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
(6, 0xf5200eafd3ad904629cbb0f87a78a3c7211081fe, 2882440, '85.0.564.70', '85.0.85.0', 'Microsoft Edge', NULL);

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
(1, 'Windows 10, build 19041 (x64)', 1, 3, 1, 10, 0, 19041);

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
(0xf5200eafd3ad904629cbb0f87a78a3c7211081fe, 'C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe');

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
  `Modified` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Process`
--

INSERT INTO `Process` (`Guid`, `PID`, `ServiceGuid`, `ModuleId`, `ModuleError`, `SessionGuid`, `StartEventId`, `Started`, `StopEventId`, `Stopped`, `Modified`) VALUES
(0xf0d45efc5c4846ac8982dca7402e6568, 4844, 0xa45310079fb643d2bc66540389b482bf, 1, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-08 21:15:00', 0),
(0xf0cb946bcca545749f308287df11f189, 5312, 0xa45310079fb643d2bc66540389b482bf, 2, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-08 21:15:00', 0),
(0x787d68836b5a4f5ca45c8cb7a57b3394, 6152, 0xa45310079fb643d2bc66540389b482bf, 3, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-08 21:15:00', 0),
(0x15ae6bf9a1fc45febc35fb185d5f4891, 6740, 0xa45310079fb643d2bc66540389b482bf, 4, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 21:11:23', 0, '2020-10-08 21:44:59', 0),
(0x17eb69dce8c242cd80fe31416f7b955d, 9916, 0xa45310079fb643d2bc66540389b482bf, 5, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 19:24:59', 0, '2020-10-08 21:55:00', 0),
(0xf487012d2a4642b2973ceb5aeac58bb7, 792, 0xa45310079fb643d2bc66540389b482bf, 6, NULL, 0xc9c92f0ab0df40618e5310d60cf78755, 1, '2020-10-08 21:49:24', 0, '2020-10-08 21:55:00', 0);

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
  `PreviewData` blob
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
(0xa45310079fb643d2bc66540389b482bf, 0x0cd9421204f6489e83296002334b0b32, 0, 1);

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
(0x0b9c622dcde3431ea623e4523c76039d, 0xa45310079fb643d2bc66540389b482bf, 1, '2020-10-08 19:24:58', 0, '2020-10-08 21:55:00');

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
(0xc9c92f0ab0df40618e5310d60cf78755, 2, 1, 0xa45310079fb643d2bc66540389b482bf);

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
(0xea3e7ec4da9a49408c89e62b55799d71, 0xc9c92f0ab0df40618e5310d60cf78755, 17, '2020-10-08 20:42:59', 0, '2020-10-08 21:55:00');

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
(0x2f5bf4c8e9ff1478738af00af07acf4ac79b1e25, 'bing.com', NULL),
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
(0xff58594ff80bdb3b712514846f85a18eb83f73c3, 'avast.com', 23);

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
  `ModuleId` int(11) NOT NULL DEFAULT '0',
  `Started` datetime NOT NULL,
  `Stopped` datetime NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8;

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
(0x9cb9a2120f91dc8bb790b581ad04172075b98f73, 'https://www.avast.com/cs-cz/index#pc', 0xff58594ff80bdb3b712514846f85a18eb83f73c3);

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
(1, 'sviha', 2);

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
(0x0e4ef36f57d642c7aa051573ddb2cbb0, 0x81fee9c292ee41249d33dc501d805e66, 0x9cb9a2120f91dc8bb790b581ad04172075b98f73, 0x9824c263d156a1d4242022da738dc2869ca7bcc1, '2020-10-08 21:49:55', '2020-10-08 21:50:07');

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
(1, 1, 0xff58594ff80bdb3b712514846f85a18eb83f73c3, '2020-10-08', 13);

-- --------------------------------------------------------

--
-- Table structure for table `Window`
--

CREATE TABLE `Window` (
  `Guid` binary(16) NOT NULL,
  `HWND` int(11) NOT NULL,
  `ProcessGuid` binary(16) NOT NULL,
  `StartEventId` int(11) NOT NULL,
  `Started` datetime NOT NULL,
  `StopEventId` int(11) DEFAULT NULL,
  `Stopped` datetime DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=utf8 COLLATE=utf8_czech_ci;

--
-- Dumping data for table `Window`
--

INSERT INTO `Window` (`Guid`, `HWND`, `ProcessGuid`, `StartEventId`, `Started`, `StopEventId`, `Stopped`) VALUES
(0xcca7b50b2af549a4aa144c70d2f0e3f1, 525076, 0xf0d45efc5c4846ac8982dca7402e6568, 0, '2020-10-08 19:25:10', 0, '2020-10-08 21:15:00'),
(0x01ed35a7f831451dad1d0fd44913b7b1, 65760, 0xf0cb946bcca545749f308287df11f189, 0, '2020-10-08 21:11:18', 0, '2020-10-08 21:15:00'),
(0x0f628a3e8e1d4d659d438f37f3cff3f3, 66004, 0x787d68836b5a4f5ca45c8cb7a57b3394, 0, '2020-10-08 21:11:19', 0, '2020-10-08 21:15:00'),
(0x86671a5db7104a18aef0140573bddf21, 65880, 0xf0cb946bcca545749f308287df11f189, 0, '2020-10-08 21:11:22', 0, '2020-10-08 21:15:00'),
(0x7b93bc98b9ac4f05b9eb07fa678297a8, 394488, 0x15ae6bf9a1fc45febc35fb185d5f4891, 0, '2020-10-08 21:11:23', 0, '2020-10-08 21:44:59'),
(0x45be7e26b6b349ac874c0c448dda9a48, 2556792, 0x17eb69dce8c242cd80fe31416f7b955d, 0, '2020-10-08 19:25:02', 0, '2020-10-08 21:55:00'),
(0x81fee9c292ee41249d33dc501d805e66, 459774, 0xf487012d2a4642b2973ceb5aeac58bb7, 0, '2020-10-08 21:49:26', 0, '2020-10-08 21:55:00');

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
(19416, 0x81fee9c292ee41249d33dc501d805e66, '2020-10-08 21:49:26', 0xc68313d5b8d498cba66410a8aa59956d7cd9a270);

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
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `Cpu`
--
ALTER TABLE `Cpu`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `Device`
--
ALTER TABLE `Device`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `DeviceCpu`
--
ALTER TABLE `DeviceCpu`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `DeviceType`
--
ALTER TABLE `DeviceType`
  MODIFY `Id` tinyint(4) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `Domain`
--
ALTER TABLE `Domain`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `Environment`
--
ALTER TABLE `Environment`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `Event`
--
ALTER TABLE `Event`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `Module`
--
ALTER TABLE `Module`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `OSVersion`
--
ALTER TABLE `OSVersion`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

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
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `WindowCaption`
--
ALTER TABLE `WindowCaption`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19417;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
