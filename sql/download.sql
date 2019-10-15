SELECT DATE(sr.Released) AS Released, sv.Label AS Version, srf.SetupUrl FROM
SetupReleaseFile srf LEFT OUTER JOIN SetupRelease sr ON srf.SetupReleaseId=sr.Id
LEFT OUTER JOIN SetupVersion sv ON sr.SetupVersionId=sv.Id
WHERE srf.Id=34
