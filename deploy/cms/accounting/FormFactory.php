<?php
/*
 *  Form factory
 *
 *  (c) Copyright 2020 - 2023, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/FormControlReport.php');
include_once(__DIR__ . '/FormSummaryReport.php');
include_once(__DIR__ . '/FormVatReport.php');
include_once(__DIR__ . '/FormIncomeReport.php');
include_once(__DIR__ . '/FormIncomeReport2020.php');
include_once(__DIR__ . '/FormIncomeReport2021.php');
include_once(__DIR__ . '/FormHealthReport.php');
include_once(__DIR__ . '/FormHealthReport2020.php');
include_once(__DIR__ . '/FormHealthReport2021.php');
include_once(__DIR__ . '/FormSocialReport.php');
include_once(__DIR__ . '/FormSocialReport2020.php');
include_once(__DIR__ . '/FormSocialReport2021.php');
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
  $select = sprintf("SELECT Type, Year FROM Form WHERE Uuid=0x%s",
                    $uuid);
  $result = sqlSelect($select);
  $row = sqlFetchRow($result);
  sqlFreeResult($result);

  if (empty($row))
  {
    return null;
  }

  $type = $row['Type'];
  $year = $row['Year'];

  switch ($type) {
  case 1: $form = new FormSummaryReport($accountId);           break;
  case 2: $form = new FormControlReport($accountId);           break;
  case 3: $form = new FormVatReport($accountId);               break;
  case 4: $form = formHealthReportInstance($accountId, $year); break;
  case 5: $form = formSocialReportInstance($accountId, $year); break;
  case 6: $form = formIncomeReportInstance($accountId, $year); break;
  case 7: $form = new FormAnnualReport($accountId);            break;
  # TODO: handle unknown form type
  }
  $form->initializeUuid($uuid);

  return $form;
}

function formHealthReportInstance($accountId, $year)
{
  switch($year) {

    case 2020: return new FormHealthReport2020($accountId);
    case 2021: return new FormHealthReport2021($accountId);
  
    default:
      logWarning("formHealthReportInstance: unhandled year $year");
      // continue

    case 2022:
      return new FormHealthReport($accountId);

  }
}
function formHealthReport($accountId, $year)
{
  $form = formHealthReportInstance($accountId, $year);
  $form->initializeYear($year);
  return $form;
}

function formSocialReportInstance($accountId, $year)
{
  switch($year) {

    case 2020: return new FormSocialReport2020($accountId);
    case 2021: return new FormSocialReport2021($accountId);

    default:
      logWarning("formSocialReportInstance: unhandled year $year");
      // continue

    case 2022:
      return new FormSocialReport($accountId);

  }
}
function formSocialReport($accountId, $year)
{
  $form = formSocialReportInstance($accountId, $year);
  $form->initializeYear($year);
  return $form;
}

function formIncomeReportInstance($accountId, $year)
{
  switch($year) {

  case 2020: return new FormIncomeReport2020($accountId);
  case 2021: return new FormIncomeReport2021($accountId);

  default:
    logWarning("formIncomeReportInstance: unhandled year $year");
    // continue

  case 2022:
    return new FormIncomeReport($accountId);
  
  }
}
function formIncomeReport($accountId, $year)
{
  $form = formIncomeReportInstance($accountId, $year);
  $form->initializeYear($year);
  return $form;
}
?>