<?php
/*
 *  Activities page base class
 *
 *  (c) Copyright 2019 - 2022, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');
include_once(__DIR__ . '/../../dbact.php');

abstract class AccountStatus
{
  const NoSubscription = 0;
  const NoActivation = 1;
  const NoUser = 2;
  const Ready = 10;
}

class PageActivities extends Page
{
  protected $dbconn = null;

  // "today" by default
  protected $daterange = 0;

  protected $devices = null;

  protected $users = [];
  protected $useruuid = '';

  public function __construct()
  {
    global $account;
    global $session;

    parent::__construct();

    if (isset($account['dbid']))
    {
      $this->dbconn = new dbact($account['dbid']);
      $dbconn = $this->dbconn;
    }
  }

  public function handleAction($action)
  {
    if (!sessionIsAnonymous())
    {
      return $this->handleActivitiesAction($action);
    }

    return false;
  }

  protected function handleActivitiesAction($action)
  {
    global $environment;

    if ($action == "filter")
    {
      $dbconn = $this->dbconn;

      $this->daterange = $environment->getParam('daterange');
      $this->userid =    $environment->getParam('user');
      // TODO: handle computer

      // store filter in the database
      $insert = "INSERT INTO AccountUser (Id, AccountId, DateRangeId, UserId) VALUES (" .
              $session['userid'] . ", " .
              $account['id'] . ", " .
              $this->daterange . ", " .
              $this->userid . ") " .
              "ON DUPLICATE KEY UPDATE DateRangeId=VALUES(DateRangeId), UserId=VALUES(UserId)";
      $dbconn->execute($insert);

      return true;
    }

    return false;
  }

  protected function generateArgs(array &$args): void
  {
    if (isset($this->dbconn))
    {
      $this->generateActivitiesArgs($args);
    }

    // call parent implementation
    parent::generateArgs($args);
  }

  protected function generateActivitiesArgs(array &$args): void
  {
    global $account;
    global $session;

    // TODO: obtain computers
    $dbconn = $this->dbconn;

    // obtain account users
    $accountid = $account['id'];
    $select = "SELECT HEX(um.Uuid) AS Uuid, um.Name FROM (" .
              "SELECT UserId FROM UsageModule WHERE EnvironmentId IN (" .
              "SELECT EnvironmentId FROM Service WHERE ActivationGuid IN (" .
              "SELECT Guid FROM Activation WHERE AccountId=$accountid" .
              ") GROUP BY EnvironmentId" .
              ") GROUP BY UserId) ui LEFT OUTER JOIN User u ON ui.UserId=u.Id " .
              "LEFT OUTER JOIN UserMonitored um ON u.UserMonitoredUuid=um.Uuid " .
              "WHERE NOT u.UserMonitoredUuid IS NULL";
    $result = $dbconn->select($select);
    while ($row = $dbconn->fetchAssoc($result))
    {
      // obtain user information
      $uuid = $row['Uuid'];
      $name = $row['Name'];
      logDebug("User $name ($uuid) found...");

      $user = [
        'uuid' => $uuid,
        'name' => $name
      ];
      array_push($this->users, $user);
    }
    $dbconn->freeResult($result);
    $args['users'] = $this->users;

    // obtain new users
    $users = [];
    $select = "SELECT HEX(u.Uuid) AS Uuid, u.Name, u.Domain FROM User u " .
              "WHERE u.UserMonitoredUuid IS NULL AND u.Ignored=0";
    $result = $dbconn->select($select);
    while ($row = $dbconn->fetchAssoc($result))
    {
      // obtain user information
      $uuid =   $row['Uuid'];
      $name =   $row['Name'];
      $domain = $row['Domain'];
      logDebug("New user $domain\$name ($uuid) found...");

      $user = [
        'uuid' =>   $uuid,
        'name' =>   $name,
        'domain' => $domain,
      ];
      array_push($users, $user);
    }
    $dbconn->freeResult($result);
    $args['newusers'] = $users;

    // obtain filter settings
    $userid = $session['userid'];
    $select = "SELECT DateRangeId, UserUuid FROM AccountUser " .
              "WHERE (Id=$userid) AND (AccountId=$accountid)";
    $result = $dbconn->select($select);
    $row = $dbconn->fetchAssoc($result);
    $dbconn->freeResult($result);

    if (!empty($row))
    {
      $this->daterange = $row['DateRangeId'];
      $this->useruuid =  $row['UserUuid'];
    }

    if (empty($this->useruuid) && (count($this->users) > 0))
    {
      $this->useruuid = $this->users[0]['uuid'];
    }

    // obtain date/time ranges for the filter
    $select = "SELECT MIN(ua.Date) AS Start, MAX(ua.Date) AS End " .
              "FROM UsageModule ua LEFT OUTER JOIN User u ON ua.UserId=u.Id " .
              "WHERE u.AccountId=$accountid";
    $result = $dbconn->select($select);
    $row = $dbconn->fetchAssoc($result);
    $dbconn->freeResult($result);

    // prepare values for the date range UI
    $dateranges = [];
    $start = new DateTime($row['Start']);
    $end =   new DateTime($row['End']);
    $today = clone $end; // TODO: fill with proper value
    if (($end == $today) && ($start != $today)) // today
    {
      array_push($dateranges, 0);
    }
    $yesterday = clone $today;
    $yesterday->sub(DateInterval::createFromDateString('1 day'));
    if (($yesterday >= $start) && ($yesterday <= $end)) // yesterday
    {
      array_push($dateranges, 1);
    }
    // TODO: current week
    $interval = $start->diff($end);
    $days = $interval->format('%d');
    $last7days = clone $today;
    $last7days->sub(DateInterval::createFromDateString('7 day'));
    if ((($end > $last7days)) && ($days > 0)) // last 7 days
    {
      array_push($dateranges, 20);
    }
    // TODO: current month
    $args['dateranges'] = $dateranges;

    // pass the filter values into template engine
    $filter = [
      'daterange' => $this->daterange,
      'useruuid' =>  $this->useruuid,
    ];
    $args['filter'] = $filter;
  
/*    $pane .= "<form method='post'>\n" .
            "<input type='hidden' name='action' value='filter' />\n" .
            "<select name='daterange'>\n";
            "<select name='devices' size='5'>\n" .
            "<option value='' selected>&lt;všechna&gt;</option>\n";

    // show account computers
    $select = "SELECT d.Name AS Domain, c.Name AS Computer, os.Label AS OperatingSystem, ae.EnvironmentId FROM (" .
              "SELECT EnvironmentId FROM Service WHERE ActivationGuid IN (" .
              "SELECT Guid FROM Activation WHERE AccountId=" . $account['id'] .
              ") GROUP BY EnvironmentId) ae LEFT OUTER JOIN Environment e ON ae.EnvironmentId=e.Id " .
              "LEFT OUTER JOIN Domain d ON e.DomainId=d.Id " .
              "LEFT OUTER JOIN Computer c ON e.ComputerId=c.Id " .
              "LEFT OUTER JOIN OSVersion os ON e.OSVersionId=os.Id";
    $result = $dbconn->select($select);
    while ($row = $dbconn->fetchAssoc($result))
    {
      // obtain computer information
      $domain =   $row['Domain'];
      $computer = $row['Computer'];
      $os =       $row['OperatingSystem'];
      $envid =    $row['EnvironmentId'];

      $pane .= "<option value='" . $envid . "'>" . $domain . "/" . $computer . "</option>\n";
    }
    $dbconn->freeResult($result);

    $pane .= "</select>\n" .
            "<select name='user' size='5'>\n";

    // show account users
    foreach ($this->users as $user)
    {
      $pane .= "<option value='" . $user['id'] . "'";
      if ($this->userid == $user['id'])
      {
        $pane .= " selected";
      }
      $pane .= ">" . $user['domain'] . "/" . $user['name'] . "</option>\n";
    }

    $pane .= "</select>\n" .
            "<input type='submit' value='Filtrovat' />\n" .
            "</form>\n";*/
  }

  protected function getFilterWhere()
  {
    global $environment;

    $currentdatetime = $environment->getCurrentDateTime();
    $curdate = $currentdatetime->format('Y-m-d');

    // append date range filter
    $where = "";
    switch ($this->daterange) {

    default:
      // continue

    case 0: // today
      $where = "(Date='" . $curdate . "')";
      break;

    case 1: // yesterday
      $where = "(Date=DATE_SUB('" . $curdate . "', INTERVAL 1 DAY))";
      break;

    case 20: // last 7 days
      $where = "(Date>=DATE_SUB('" . $curdate . "', INTERVAL 6 DAY))";
      break;

    }

    // append user filter
    if (!empty($where))
    {
      $where .= " AND ";
    }
    $where .= "(UserId IN (";
    if (empty($this->useruuid))
    {
      $where .= "NULL";
    }
    else
    {
      $where .= "SELECT Id FROM User WHERE UserMonitoredUuid=0x$this->useruuid AND Ignored=0";
    }
    $where .= "))";

    return empty($where) ? "" : ("WHERE " . $where);
  }

  protected function getAccountStatus(): int
  {
    global $account;
    global $environment;

    $productid = 8; // Parental Cloud
    $accountid = $account['id'];
    $today = $environment->getCurrentDateTime();
    $today = $today->format('Y-m-d');

    // check if there are active subscriptions
    $select = "SELECT COUNT(*) AS ActiveSubscriptions FROM Subscription " .
              "WHERE ValidUntil>='$today' AND ProductId=$productid AND AccountId=$accountid";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $subscriptions = empty($row) ? 0 : $row['ActiveSubscriptions'];
    logDebug("Subscriptions: $subscriptions");
    if ($subscriptions == 0)
    {
      return AccountStatus::NoSubscription;
    }

    // there is some subscription available, check the activations
    $select = "SELECT COUNT(*) AS Activations FROM Activation WHERE SubscriptionGuid IN (" .
                "SELECT Guid FROM Subscription " .
                "WHERE ValidUntil>='$today' AND ProductId=$productid AND AccountId=$accountid" .
              ")";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    $activations = empty($row) ? 0 : $row['Activations'];
    logDebug("Activations: $activations");
    if ($activations == 0)
    {
      return AccountStatus::NoActivation;
    }

    // there are some activations available, check the number of users
    if (count($this->users) == 0)
    {
      return AccountStatus::NoUser;
    }

    return AccountStatus::Ready;
  }
}
?>