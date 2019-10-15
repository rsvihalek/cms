DELIMITER //
CREATE PROCEDURE updateApplicationUsage(IN accountid INT)
BEGIN
    DECLARE startday DATE;
    DECLARE stopday DATE;
    DECLARE processday DATE;
    DECLARE mintime DATETIME;
    DECLARE maxtime DATETIME;

    START TRANSACTION;

    DROP TABLE IF EXISTS TempApps;

    CREATE TABLE IF NOT EXISTS `TempApps` (
    `SessionGuid` binary(16) NOT NULL,
    `ModuleId` int(11) NOT NULL DEFAULT '0',
    `Started` datetime NOT NULL,
    `Stopped` datetime NOT NULL
    ) ENGINE=MyISAM DEFAULT CHARSET=utf8;
    ALTER TABLE `TempApps`
    ADD PRIMARY KEY (`SessionGuid`,`ModuleId`) USING BTREE;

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
    
    DROP TABLE TempApps;

    COMMIT;
END//
DELIMITER ;

SELECT s.UserId, m.Id AS ModuleId, pth.Full AS Path FROM Process p
LEFT OUTER JOIN Session s ON p.SessionGuid=s.Guid
LEFT OUTER JOIN Module m ON p.ModuleId=m.Id
LEFT OUTER JOIN Path pth ON m.PathHash=pth.Hash
WHERE p.Modified=1
GROUP BY UserId, ModuleId

SELECT p.SessionGuid, p.ModuleId, pth.Full, SUM(TIMESTAMPDIFF(SECOND, f.Started, f.Stopped)) AS Duration FROM (Focus f
LEFT OUTER JOIN Window w ON f.WindowGuid=w.Guid
LEFT OUTER JOIN Process p ON w.ProcessGuid=p.Guid)
LEFT OUTER JOIN Module m ON p.ModuleId=m.Id
LEFT OUTER JOIN Path pth ON m.PathHash=pth.Hash
LEFT OUTER JOIN TempApps ta ON (p.SessionGuid=ta.SessionGuid AND IFNULL(p.ModuleId, 0)=ta.ModuleId)
WHERE NOT ta.SessionGuid IS NULL
GROUP BY ModuleId, SessionGuid
ORDER BY Duration DESC
