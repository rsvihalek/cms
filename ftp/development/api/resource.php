<?php

$notification_email="web_notifications@activitymon.com";

echo("<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n");
echo("<Resources>\n");

// create database connection
$connection = @mysql_connect("mysql5", "advsoft", "potapec", TRUE, 2);
mysql_query("use advsoft;", $connection);

// obtain resource identifier
$select = 'select Id from Resource where Name=\'' . $res . '\'';
//echo($select);
$result = mysql_query($select, $connection);
if ($row = mysql_fetch_assoc($result))
{
	$resid = $row['Id'];
}
mysql_free_result($result);

$select = 'select Url, Size, VersionHi, VersionLo from advsoft.Release where ResourceId=' . $resid . ';';
//echo($select);
$result = mysql_query($select, $connection);
if ($row = mysql_fetch_assoc($result))
{
	$url = $row['Url'];
	$size = $row['Size'];
	$verhi = $row['VersionHi'];
	$verlo = $row['VersionLo'];

	echo("\t<Resource name=\"" . $res . "\" size=\"" . $size . "\"");
	if (($verhi != 0) || ($verlo != 0))
	{
		echo(" version=\"" . ($verhi >> 16) . "." . ($verhi & 0xFFFF) . "." .
			($verlo >> 16) . "." . ($verlo & 0xFFFF) ."\"");
	}
	echo(">" . $url . "</Resource>\n");
}
mysql_free_result($result);

mysql_close($connection);

echo("</Resources>\n");

function xml_encode ($data)
{
//	$data = str_replace("&", "&amp;", $data);
	return $data;
}
?>
