<?php
/*
 *  Form factory
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/FormControlReport.php');
include_once(__DIR__ . '/FormSummaryReport.php');
include_once(__DIR__ . '/FormVatReport.php');
include_once(__DIR__ . '/FormIncomeReport.php');
include_once(__DIR__ . '/FormHealthReport.php');
include_once(__DIR__ . '/FormSocialReport.php');
include_once(__DIR__ . '/FormAnnualReport.php');

function formInvalidate($dateString): void
{
  //$dateString = $date->format('Y-m-d');
  $update = sprintf("UPDATE Form SET Dirty=1 WHERE Saved IS NULL AND MinDate<='%s' AND MaxDate>'%s'",
                    $dateString,
                    $dateString);
  sqlExecute($update);
}

function formInvalidateAnnualReport(int $year): void
{
  $update = sprintf("UPDATE Form SET Dirty=1 WHERE Saved IS NULL AND Type=7 AND Year=%d",
                    $year);
  sqlExecute($update);
}

function formFromUuid($uuid, $accountId)
{
  $select = sprintf("SELECT Type FROM Form WHERE Uuid=0x%s",
                    $uuid);
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (empty($row))
  {
    return null;
  }

  $type = $row['Type'];
  switch ($type) {
  case 1: $form = new FormSummaryReport($accountId); break;
  case 2: $form = new FormControlReport($accountId); break;
  case 3: $form = new FormVatReport($accountId);     break;
  case 4: $form = new FormHealthReport($accountId);  break;
  case 5: $form = new FormSocialReport($accountId);  break;
  case 6: $form = new FormIncomeReport($accountId);  break;
  case 7: $form = new FormAnnualReport($accountId);  break;
  # TODO: handle unknown form type
  }
  $form->initializeUuid($uuid);

  return $form;
}
?>