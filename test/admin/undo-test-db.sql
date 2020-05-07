-- testAdminOrdersAltersis creates the following records
DELETE FROM Invoice2Item WHERE InvoiceUuid=0xa5a89e4f84594aabbbf7c5193f696582;
DELETE FROM Invoice2 WHERE Uuid=0xa5a89e4f84594aabbbf7c5193f696582;
DELETE FROM Purchase WHERE Guid=0xac4eb8cc68ad44e186b6b9992570ea22;

-- regenerate PDF
DELETE FROM Invoice2File WHERE InvoiceUuid=0x233c68a59ed4473bbae3f861d5677505;
INSERT INTO Invoice2File (`Uuid`, `InvoiceUuid`, `FileNamedId`, `Order`, `Generated`)
    VALUES (0x233c68a59ed4473bbae3f861d5677505, 0x233c68a59ed4473bbae3f861d5677505, 25, 1, b'1');

UPDATE Purchase SET Canceled=NULL WHERE Guid=0x0A9A2754B5F711E992D6E353F5D54CFA;
UPDATE Purchase SET Canceled=NULL WHERE Guid=0x5B36F666B84111E992D6E353F5D54CFA;

DELETE FROM Site WHERE Dns='test.activitymon.com';

UPDATE Sequence SET Counter=10025 WHERE Uuid=0x3b04f845b6c1415588cf25055c0c340c;
UPDATE Sequence SET Counter=2000000 WHERE Uuid=0x09752a88a23a41e29781848cd0746997;

DELETE FROM Form;
DELETE FROM FormRow;
DELETE FROM FormList;
DELETE FROM FormListInvoice;
--DELETE FROM FormFile;
DELETE FROM FormSubject;
