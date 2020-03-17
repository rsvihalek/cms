<?php
include_once(__DIR__ . '/../../page.php');
include_once(__DIR__ . '/../../dbact.php');

class frontendActivitiesPage extends Page
{
  protected $dbconn = null;

  // "today" by default
  protected $daterange = 0;

  protected $devices = null;

  // select the first available user
  protected $userid = 0;

  public function __construct()
  {
    global $account;

    parent::__construct();

    if (isset($account['dbid']))
    {
      $this->dbconn = new dbact($account['dbid']);
    }
  }

  protected function title(): string
  {
    return $this->texts['Activities'];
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

  public function generateHead()
  {
    $output = parent::generateHead();
    $output .= "<script type='text/javascript' src='https://www.gstatic.com/charts/loader.js'></script>\n";

    return $output;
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
        // obtain filter settings
        global $account;
        global $session;
        if ($this->userid == 0)
        {
          $select = "SELECT DateRangeId, UserId FROM AccountUser " .
                    "WHERE (Id=" . $session['userid'] . ") AND (AccountId=" . $account['id'] . ")";
          $result = $dbconn->select($select);
          $row = $dbconn->fetchRow($result);
          $dbconn->freeResult($result);
          if (!empty($row))
          {
            $this->daterange = $row['DateRangeId'];
            $this->userid =    $row['UserId'];
          }
        }
  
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
        $select = "SELECT ui.UserId, u.Name AS User, d.Name AS Domain FROM (" .
                  "SELECT UserId FROM ApplicationUsage WHERE EnvironmentId IN (" .
                  "SELECT EnvironmentId FROM Service WHERE ActivationGuid IN (" .
                  "SELECT Guid FROM Activation WHERE AccountId=" . $account['id'] .
                  ") GROUP BY EnvironmentId" .
                  ") GROUP BY UserId) ui LEFT OUTER JOIN User u ON ui.UserId=u.Id " .
                  "LEFT OUTER JOIN Domain d ON u.DomainId=d.Id";
        $result = $dbconn->select($select);
        $row = $dbconn->fetchRow($result);
        while (!empty($row))
        {
          // obtain computer information
          $domain = $row['Domain'];
          $user =   $row['User'];
          $userid = $row['UserId'];

          if ($this->userid == 0)
          {
            $this->userid = $userid;
          }

          $pane .= "<option value='" . $userid . "'";
          if ($this->userid == $userid)
          {
            $pane .= " selected";
          }
          $pane .= ">" . $domain . "/" . $user . "</option>\n";
    
          $row = $dbconn->fetchRow($result);
        }
        $dbconn->freeResult($result);
  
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
      $output = "<p><a href='/page.php?path=aktivity'>Souhrn</a>";
      $output .= "<a href='/page.php?path=aktivity/aplikace'>Aplikace</a>";
      $output .= "<a href='/page.php?path=aktivity/webove-stranky'>Webové stránky</a>";
      $output .= "<a href='/page.php?path=aktivity/nastaveni'>Nastavení</a></p>";
      $output .= $this->generateActivitiesBody();
    }
    else
    {
      // TODO: show some info to the user
      $output = '';
    }

    return $output;
  }

  protected function generateActivitiesBody()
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
