SELECT sr.SetupProductId, sr.Released, sv.Label AS Version, en.Id AS SetupEnId, en.SetupUrl AS SetupEnUrl,
cz.Id AS SetupCzId, cz.SetupUrl AS SetupCzUrl FROM (
  SELECT SetupProductId, DATE(MAX(Released)) AS Released, MAX(Serialized) AS VersionSerialized, MAX(sr.Id) AS Id FROM
  SetupRelease sr LEFT OUTER JOIN SetupVersion sv ON sr.SetupVersionId=sv.Id
  WHERE Published=1
  GROUP BY SetupProductId ORDER BY SetupProductId ASC
) sr 
LEFT OUTER JOIN SetupVersion sv ON sr.VersionSerialized=sv.Serialized
LEFT OUTER JOIN SetupReleaseFile en ON (sr.Id=en.SetupReleaseId AND en.LanguageId=0)
LEFT OUTER JOIN SetupReleaseFile cz ON (sr.Id=cz.SetupReleaseId AND cz.LanguageId=1)
LEFT OUTER JOIN SetupProduct sp ON sr.SetupProductId=sp.Id
WHERE sp.Name=
ORDER BY SetupProductId ASC
