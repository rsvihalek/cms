/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

ALTER TABLE Invoice2Item
	ADD COLUMN `Order` TINYINT NOT NULL DEFAULT 1 AFTER `Vat`;

UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=3;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=4;
UPDATE Invoice2Item SET `Order`='4' WHERE  `Id`=5;
UPDATE Invoice2Item SET `Order`='5' WHERE  `Id`=6;
UPDATE Invoice2Item SET `Order`='6' WHERE  `Id`=7;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=9;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=10;
UPDATE Invoice2Item SET `Order`='4' WHERE  `Id`=11;
UPDATE Invoice2Item SET `Order`='5' WHERE  `Id`=12;
UPDATE Invoice2Item SET `Order`='6' WHERE  `Id`=13;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=18;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=19;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=21;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=22;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=24;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=25;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=28;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=36;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=37;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=39;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=40;
UPDATE Invoice2Item SET `Order`='4' WHERE  `Id`=41;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=43;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=44;
UPDATE Invoice2Item SET `Order`='2' WHERE  `Id`=46;
UPDATE Invoice2Item SET `Order`='3' WHERE  `Id`=47;
UPDATE Invoice2Item SET `Order`='4' WHERE  `Id`=48;

ALTER TABLE Siterequest
	CHANGE COLUMN `MethodId` `MethodId` TINYINT(4) NULL AFTER `RemoteAddrId`;
