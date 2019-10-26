-- testConfirmation creates the following records
DELETE FROM AccountUser WHERE Login='parental@shop.act';
DELETE FROM Account WHERE InvoiceEmail='parental@shop.act';

-- testOrder creates the following records
DELETE FROM InvoiceItem WHERE InvoiceGuid=UNHEX('add7bf73fc46499899a63b4368eef000');
DELETE FROM Invoice WHERE Guid=UNHEX('add7bf73fc46499899a63b4368eef000');
DELETE FROM Purchase WHERE Guid=UNHEX('c61a2cb47b0348b89f639441df4d7a62');

UPDATE Purchase SET Canceled=NULL WHERE Guid=0x0A9A2754B5F711E992D6E353F5D54CFA;
