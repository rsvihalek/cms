-- testConfirmation creates the following records
DELETE FROM AccountUser WHERE Login='parental@shop.act';
DELETE FROM Account WHERE InvoiceEmail='parental@shop.act';

-- testOrder creates the following records
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('add7bf73fc46499899a63b4368eef000');
DELETE FROM Invoice WHERE Guid=UNHEX('add7bf73fc46499899a63b4368eef000');
DELETE FROM Purchase WHERE Guid=UNHEX('c61a2cb47b0348b89f639441df4d7a62');

DELETE FROM Activation WHERE Guid=UNHEX('609e8421078547ae8dfb62fe4ac2f5eb');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('847b6bdb402448929180e24ed4da99af');
DELETE FROM Invoice WHERE Guid=UNHEX('847b6bdb402448929180e24ed4da99af');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('f645891cb33a4ff6be738a39170c3c5d');
DELETE FROM Invoice WHERE Guid=UNHEX('f645891cb33a4ff6be738a39170c3c5d');
DELETE FROM Purchase WHERE Guid=UNHEX('ce1a12bfc5d1493eba29ebf5c6102024');

-- ActivityMon Parental Control 1 month subscription
DELETE FROM Activation WHERE Guid=UNHEX('609e8421078547ae8dfb62fe4ac2f5eb');
DELETE FROM Subscription WHERE Guid=UNHEX('0dbf0671407844769a958f1cff332c7d');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('3cf1af345a6b4880bdcaca39cc5b2bf3');
DELETE FROM Invoice WHERE Guid=UNHEX('3cf1af345a6b4880bdcaca39cc5b2bf3');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('92f00e587b5d41e985af7662fe4f97ea');
DELETE FROM Invoice WHERE Guid=UNHEX('92f00e587b5d41e985af7662fe4f97ea');
DELETE FROM Purchase WHERE Guid=UNHEX('52f9aa66e339461e8aafb7dd4be8c281');
