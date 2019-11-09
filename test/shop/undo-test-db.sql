-- testConfirmation creates the following records
DELETE FROM AccountUser WHERE Login='parental@shop.act';
DELETE FROM Account WHERE InvoiceEmail='parental@shop.act';

-- testOrder creates the following records
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('add7bf73fc46499899a63b4368eef000');
DELETE FROM Invoice WHERE Guid=UNHEX('add7bf73fc46499899a63b4368eef000');
DELETE FROM Purchase WHERE Guid=UNHEX('c61a2cb47b0348b89f639441df4d7a62');

DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('847b6bdb402448929180e24ed4da99af');
DELETE FROM Invoice WHERE Guid=UNHEX('847b6bdb402448929180e24ed4da99af');
DELETE FROM Purchase WHERE Guid=UNHEX('ce1a12bfc5d1493eba29ebf5c6102024');
