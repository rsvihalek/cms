<?php
/*
 *  Resource query handling script
 *
 *  (c) Copyright 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../../environment/current.php');

// TODO: multiple resources can be requested
$resource = $environment->getParam('res');

switch($resource)
{
    case 'cloud-parental':
        $url = 'http://downloads.activitymon.com/2-2/RodicovskaKontrolaCz-2-2-0-177.exe';
        $size = 12483872;
        $version = '2.2.0.177';
        break;

    case 'cloud-parental-moncore':
        $url = 'http://downloads.activitymon.com/2-2/MonCoreSetup-2-2-0-177.exe';
        $size = 7094216;
        $version = '2.2.0.177';
        break;

    case 'mssql32':
        $url = 'http://downloads.activitymon.com/mssql/SQLEXPR2008_x86_ENU.exe';
        $size = 115763632;
        $version = '0.0.0.0';
        break;

    case 'mssql64':
        $url = 'http://downloads.activitymon.com/mssql/SQLEXPR2008_x64_ENU.exe';
        $size = 128331696;
        $version = '0.0.0.0';
        break;

    case 'MsSql2012x86':
        $url = 'http://downloads.activitymon.com/mssql/en_sql_server_2012_express_with_service_pack_4_x86_100066349.exe';
        $size = 251 * 1024 * 1024;
        $version = '0.0.0.0';
        break;

    case 'MsSql2012x64':
        $url = 'http://downloads.activitymon.com/mssql/en_sql_server_2012_express_with_service_pack_4_x64_100066349.exe';
        $size = 298 * 1024 * 1024;
        $version = '0.0.0.0';
        break;

/*    case 'MsSql2014x86':
        $url = 'http://downloads.activitymon.com/mssql/SQLEXPR2014_x86_ENU.exe';
        $size = 168 * 1024 * 1024;
        $version = '0.0.0.0';
        break;

    case 'MsSql2014x64':
        $url = 'http://downloads.activitymon.com/mssql/SQLEXPR2014_x64_ENU.exe';
        $size = 197 * 1024 * 1024;
        $version = '0.0.0.0';
        break;*/

    case 'MsSql2019x64':
        $url = 'http://downloads.activitymon.com/mssql/SQL2019-SSEI-Expr.exe';
        //$url = 'http://downloads.activitymon.com/mssql/en_sql_server_2019_express_x64.exe';
        $size = 7 * 1024 * 1024;
        $version = '0.0.0.0';
        break;
}

if (isset($url))
{
    $environment->setHttpHeader('Content-type: application/xml');
    echo('<?xml version="1.0" encoding="UTF-8" ?>' . PHP_EOL);
?>
<Resources>
  <Resource name="<?php echo($resource); ?>" version="<?php echo($version); ?>" size="<?php echo($size); ?>"><?php echo($url); ?></Resource>
</Resources>
<?php
}
?>