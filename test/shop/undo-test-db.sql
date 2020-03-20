-- testConfirmation creates the following records
DELETE FROM AccountUser WHERE Login='parental@shop.act';
DELETE FROM Account WHERE InvoiceEmail='parental@shop.act';

-- testOrder creates the following records
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('add7bf73fc46499899a63b4368eef000');
DELETE FROM Invoice WHERE Guid=UNHEX('add7bf73fc46499899a63b4368eef000');
DELETE FROM Purchase WHERE Guid=UNHEX('c61a2cb47b0348b89f639441df4d7a62');

-- ActivityMon Parental Control activation key
DELETE FROM Activation WHERE Guid=UNHEX('609e8421078547ae8dfb62fe4ac2f5eb');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('847b6bdb402448929180e24ed4da99af');
DELETE FROM Invoice WHERE Guid=UNHEX('847b6bdb402448929180e24ed4da99af');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('f645891cb33a4ff6be738a39170c3c5d');
DELETE FROM Invoice WHERE Guid=UNHEX('f645891cb33a4ff6be738a39170c3c5d');
DELETE FROM Purchase WHERE Guid=UNHEX('ce1a12bfc5d1493eba29ebf5c6102024');

-- ActivityMon Parental Control 1 month subscription
DELETE FROM Activation WHERE Guid=UNHEX('ffe0e83600744aacacab8175b7d726ee');
DELETE FROM Subscription WHERE Guid=UNHEX('0dbf0671407844769a958f1cff332c7d');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('3cf1af345a6b4880bdcaca39cc5b2bf3');
DELETE FROM Invoice WHERE Guid=UNHEX('3cf1af345a6b4880bdcaca39cc5b2bf3');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('92f00e587b5d41e985af7662fe4f97ea');
DELETE FROM Invoice WHERE Guid=UNHEX('92f00e587b5d41e985af7662fe4f97ea');
DELETE FROM Purchase WHERE Guid=UNHEX('52f9aa66e339461e8aafb7dd4be8c281');

-- ActivityMon Workstation activation key
DELETE FROM Activation WHERE Guid=UNHEX('ebc75cc059c349fb8255b9d47a3f685f');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('e7e8c2c0e5614e289ca0dd5d15853181');
DELETE FROM Invoice WHERE Guid=UNHEX('e7e8c2c0e5614e289ca0dd5d15853181');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('a35e19c15b3341bca60b530cd3e321bc');
DELETE FROM Invoice WHERE Guid=UNHEX('a35e19c15b3341bca60b530cd3e321bc');
DELETE FROM Purchase WHERE Guid=UNHEX('ba1f73f0c10d4cfca0dd40cf5a312c4c');

-- ActivityMon Server activation key
DELETE FROM Activation WHERE Guid=UNHEX('024b90e5deda4d488e764dff977f2a13');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('0f0effc0d40d46cdb20369486f068620');
DELETE FROM Invoice WHERE Guid=UNHEX('0f0effc0d40d46cdb20369486f068620');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('826d7540b6334d4cbf4a7bbef67eb9ba');
DELETE FROM Invoice WHERE Guid=UNHEX('826d7540b6334d4cbf4a7bbef67eb9ba');
DELETE FROM Purchase WHERE Guid=UNHEX('3f5ebd226efa40edbe3d6d0098c236b0');

-- ActivityMon Terminal Server activation key
DELETE FROM Activation WHERE Guid=UNHEX('776905a3dde94ca6b6f6b6435a1b8f20');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('d678825957bd413084741f0c21a9146e');
DELETE FROM Invoice WHERE Guid=UNHEX('d678825957bd413084741f0c21a9146e');
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('b2da7ad3668f4c7c82171bb696942936');
DELETE FROM Invoice WHERE Guid=UNHEX('b2da7ad3668f4c7c82171bb696942936');
DELETE FROM Purchase WHERE Guid=UNHEX('a6fe7511c74f4c7f9fca732ff8c06b06');

UPDATE Sequence SET Counter=10023 WHERE Uuid=0x3b04f845b6c1415588cf25055c0c340c;
UPDATE Sequence SET Counter=2000000 WHERE Uuid=0x09752a88a23a41e29781848cd0746997;
