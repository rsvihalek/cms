<?php
include_once(__DIR__ . '/page.php');

class PageObsolete extends Page
{
  protected $scriptid = 0;

  public function __construct($scriptid)
  {
    parent::__construct();

    $this->scriptid = $scriptid;
  }

  public function invoke()
  {
    global $sessionlangid;

    $this->loadLocalizedTextsFromDb($sessionlangid);

    // call parent implementation
    parent::invoke();
  }

  protected function loadLocalizedTextsFromDb($langid)
  {
    global $environment;

    $select = "SELECT Variable, Text FROM " .
              "ScriptText st " .
              "WHERE (st.ScriptId IS NULL OR st.ScriptId=" . $this->scriptid . ") AND (LanguageId IS NULL OR LanguageId=" . $langid . ")";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
        $variable = $row['Variable'];
        $text = $row['Text'];

        $GLOBALS['fe_' . $variable] = $text;

        $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
  }
}
?>
