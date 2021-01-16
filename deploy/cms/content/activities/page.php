<?php
/*
 *  Activities page base class
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');
include_once(__DIR__ . '/../../dbact.php');

class frontendActivitiesPage extends Page
{
  protected $dbconn = null;

  // "today" by default
  protected $daterange = 0;

  protected $devices = null;

  protected $users = [];
  protected $userid = 0;

  public function __construct()
  {
    global $account;
    global $session;

    parent::__construct();

    if (isset($account['dbid']))
    {
      $this->dbconn = new dbact($account['dbid']);
      $dbconn = $this->dbconn;

      // obtain account users
      $select = "SELECT ui.UserId, u.Name AS User, d.Name AS Domain FROM (" .
                "SELECT UserId FROM ApplicationUsage WHERE EnvironmentId IN (" .
                "SELECT EnvironmentId FROM Service WHERE ActivationGuid IN (" .
                "SELECT Guid FROM Activation WHERE AccountId=" . $account['id'] .
                ") GROUP BY EnvironmentId" .
                ") GROUP BY UserId) ui LEFT OUTER JOIN User u ON ui.UserId=u.Id " .
                "LEFT OUTER JOIN Domain d ON u.DomainId=d.Id";
      $result = $dbconn->select($select);
      while ($row = $dbconn->fetchRow($result))
      {
        // obtain computer information
        $domain = $row['Domain'];
        $name =   $row['User'];
        $userid = $row['UserId'];

        $user = [
          'id' =>     $userid,
          'domain' => $domain,
          'name' =>   $name
        ];
        array_push($this->users, $user);
      }
      $dbconn->freeResult($result);

      // obtain filter settings
      $select = "SELECT DateRangeId, UserId FROM AccountUser " .
                "WHERE (Id=" . $session['userid'] . ") AND (AccountId=" . $account['id'] . ")";
      $result = $dbconn->select($select);
      $row = $dbconn->fetchRow($result);
      $dbconn->freeResult($result);
      if (empty($row))
      {
        if (count($this->users))
        {
          $this->userid = $this->users[0];
        }
      }
      else
      {
        $this->daterange = $row['DateRangeId'];
        $this->userid =    $row['UserId'];
      }
    }

    $this->links['ActivitiesSummary'] = '';
    $this->links['ActivitiesApplications'] = '';
    $this->links['ActivitiesWebSites'] = '';
    $this->links['ActivitiesSettings'] = '';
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
      $this->daterange = $environment->getParam('daterange');
      $this->userid =    $environment->getParam('user');

      // store filter in the database
      // TODO: implement this

      return true;
    }

    return false;
  }

  protected function generateArgs(array &$args): void
  {
    parent::generateArgs($args);

    $script = [
      'type' => 'text/javascript',
      'src' =>  'https://www.gstatic.com/charts/loader.js',
    ];
    array_push($args['scripts'], $script);
  }

  private function dateRangeOption($id, $label)
  {
    $option = "<option value='" . $id . "'";
    if ($this->daterange == $id)
    {
      $option .= " selected";
    }
    $option .= ">" . $label . "</option>\n";
    return $option;
  }

  public function generateLeftPane()
  {
    global $account;
    global $session;

    $pane = "";
    if (!sessionIsAnonymous())
    {
      $dbconn = $this->dbconn;
      if (empty($dbconn))
      {
        // TODO: generate some information about needed registration, prices, etc.
      }
      else
      {
        $pane .= "<form method='post'>\n" .
                "<input type='hidden' name='action' value='filter' />\n" .
                "<select name='daterange'>\n";
        $pane .= $this->dateRangeOption(0, "dnes");
        $pane .= $this->dateRangeOption(1, "včera");
        $pane .= $this->dateRangeOption(20, "posledních 7 dnů");
  //      $pane .= $this->dateRangeOption(30, "tento týden");
  //      $pane .= $this->dateRangeOption(40, "tento měsíc");
        $pane .= "</select>\n" .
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
        $row = $dbconn->fetchRow($result);
        while (!empty($row))
        {
          // obtain computer information
          $domain =   $row['Domain'];
          $computer = $row['Computer'];
          $os =       $row['OperatingSystem'];
          $envid =    $row['EnvironmentId'];
    
          $pane .= "<option value='" . $envid . "'>" . $domain . "/" . $computer . "</option>\n";
    
          $row = $dbconn->fetchRow($result);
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
                "</form>\n";

        // store filter settings
        $insert = "INSERT INTO AccountUser (Id, AccountId, DateRangeId, UserId) VALUES (" .
                  $session['userid'] . ", " .
                  $account['id'] . ", " .
                  $this->daterange . ", " .
                  $this->userid . ") " .
                  "ON DUPLICATE KEY UPDATE DateRangeId=VALUES(DateRangeId), UserId=VALUES(UserId)";
        $dbconn->execute($insert);
      }
    }

    $pane .= parent::generateLeftPane();
    return $pane;
  }

  protected function generateBody(): string
  {
    if (isset($this->dbconn))
    {
      $output = "<p>";
      $output .= $this->generateALink('ActivitiesSummary', 'Souhrn') . '&nbsp;&nbsp;';
      $output .= $this->generateALink('ActivitiesApplications', 'Aplikace') . '&nbsp;&nbsp;';
      $output .= $this->generateALink('ActivitiesWebSites', 'Webové stránky') . '&nbsp;&nbsp;';
      $output .= $this->generateALink('ActivitiesSettings', 'Nastavení');
      $output .= "</p>";
      $output .= $this->generateActivitiesBody();
    }
    else
    {
      $this->setHttpStatus(403);
      $output = $this->loginForm();
    }

    return $output;
  }

  protected function generateActivitiesBody(): string
  {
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
    $where .= "(UserId=" . $this->userid . ")";

    return empty($where) ? "" : ("WHERE " . $where);
  }
}
?>