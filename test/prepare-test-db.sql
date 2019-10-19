-- set accounts' passwords
UPDATE AccountUser SET PasswordMd5=UNHEX('dcd9e8f9a88f48220b1eea4773890537') WHERE Login='info@activitymon.com';

-- remove all user sessions
DELETE FROM AccountUserSession;
DELETE FROM CartItem;

-- remove all pending confirmations
DELETE FROM Confirmation;
DELETE FROM ConfirmationAccount;

-- empty log tables
DELETE FROM SiteRequest;
ALTER TABLE `SiteRequest`
	AUTO_INCREMENT=1;
DELETE FROM SiteRequestLog;
ALTER TABLE `SiteRequestLog`
	AUTO_INCREMENT=1;
