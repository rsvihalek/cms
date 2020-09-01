DELETE FROM Account WHERE Email='lojza@company.cz';
DELETE FROM AccountUser WHERE Login='lojza@company.cz';

-- ActivityMon Parental Control activation key
-- DELETE FROM Activation WHERE Guid=0x609e8421078547ae8dfb62fe4ac2f5eb;
DELETE FROM Purchase WHERE Guid=0xb9990c0772944803b3430047c2a66e6c;
DELETE FROM PurchaseShareIt WHERE PurchaseGuid=0xb9990c0772944803b3430047c2a66e6c;

DELETE FROM Purchase WHERE Guid=0x8c603bd25de94fc5961733609cd05db5;
DELETE FROM PurchaseShareIt WHERE PurchaseGuid=0x8c603bd25de94fc5961733609cd05db5;
