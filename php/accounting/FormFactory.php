<?php
include_once(__DIR__ . '/FormControlReport.php');
include_once(__DIR__ . '/FormSummaryReport.php');
include_once(__DIR__ . '/FormVatReport.php');

function formInvalidate($dateString): void
{
  //$dateString = $date->format('Y-m-d');
  $update = sprintf("UPDATE Form SET Dirty=1 WHERE MinDate<='%s' AND MaxDate>'%s'",
                    $dateString,
                    $dateString);
  sqlExecute($update);
}

function formFromUuid($uuid, $accountId)
{
  $select = sprintf("SELECT Type, Year, Quarter, Month FROM Form WHERE Uuid=0x%s",
                    $uuid);
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (empty($row))
  {
    return null;
  }

  $type =    $row['Type'];
  $year =    $row['Year'];
  $quarter = $row['Quarter'];
  $month =   $row['Month'];
  switch ($type) {
  case 1: $form = new FormSummaryReport($accountId, $year, $month);   break;
  case 2: $form = new FormControlReport($accountId, $year, $quarter); break;
  case 3: $form = new FormVatReport($accountId, $year, $quarter);     break;
  # TODO: handle unknown form type
  }

  return $form;
}
?>