-- testConfirmation creates the following records
DELETE FROM AccountUser WHERE Login='xyz@domain.org';
DELETE FROM Account WHERE Email='xyz@domain.org';

DELETE FROM Subject WHERE Uuid=0xebf7bbfeb4284aa79cf26aa40b001f20;
DELETE FROM SubjectBilling WHERE Uuid=0x26fb43ea83194691be695c5d76ab4ff7;

ALTER TABLE `Account`
  MODIFY `Id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2000;
