SELECT ad.Name, ad.Password
FROM Activation a LEFT OUTER JOIN Subscription s ON a.SubscriptionGuid=s.Guid
LEFT OUTER JOIN ActivityDatabase ad ON s.DatabaseId=ad.Id
WHERE a.Guid=UNHEX('9906f504061511e98b94cef76c35c748') AND a.Deactivated IS NULL
