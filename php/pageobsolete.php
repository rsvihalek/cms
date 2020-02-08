<?php
include_once(__DIR__ . '/page.php');

class PageObsolete extends Page
{
  protected $scriptid = 0;

  public function __construct($scriptid)
  {
    // call parent implementation
    parent::__construct();

    $this->scriptid = $scriptid;
  }

  protected function loadLocalizedTexts()
  {
    global $environment;
    global $sessionlangid;

    // call parent implementation
    parent::loadLocalizedTexts();

    $select = "SELECT Variable, Text FROM " .
              "ScriptText st " .
              "WHERE (st.ScriptId IS NULL OR st.ScriptId=" . $this->scriptid . ") AND (LanguageId IS NULL OR LanguageId=" . $sessionlangid . ")";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    while (!empty($row))
    {
        $variable = $row['Variable'];
        $text =     $row['Text'];

        $this->texts[$variable] = $text;

        $row = sqlFetchRow($result);
    }
    sqlFreeResult($result);
  }
}
?>
