<?php

// cloud.activitymon.com/v1/test.php
$scriptid = 22;

include_once('../../../db.php');
include_once('../../../actmon.php');

scriptStart($scriptid);

$select = "SELECT HEX(ActivationGuid) AS ActivationGuid, Xml FROM ActivityXml ORDER BY Received DESC LIMIT 1";
$result = sqlSelect($select);

$row = sqlFetchRow($result);
sqlFreeResult($result);

scriptStop();
?>
<html>
<body>

<form action="/v1/index.php" method="post">
act: <input type="text" name="act" id="act" value="<?php echo($row['ActivationGuid']); ?>" /><br>
distrib: <textarea name="distrib" id="distrib" rows="30" cols="140"><?php echo(htmlentities($row['Xml'])); ?></textarea><br>

<input type="submit" value="Zpracovat" />
</form>

</body>
</html>
