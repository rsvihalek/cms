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
        
