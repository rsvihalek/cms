update UpdateRequest ur LEFT OUTER JOIN UpdateVersion uv ON ur.AppVersion=uv.Label
SET ur.AppVersionId=uv.Id

SELECT AppVersion FROM `UpdateRequest` WHERE AppVersionId IS NULL GROUP BY AppVersion

SELECT sr.Id, sr.QueryString FROM UpdateRequest ur LEFT OUTER JOIN ScriptRequest sr ON ur.ScriptRequestId=sr.Id
WHERE AppVersionId IS NULL
2.0.2.139
2.1.0.154
2.1.0.155
2.1.0.156
2.1.0.157
2.1.0.158
