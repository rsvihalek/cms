<?php
class xmlNode
{
  public $children = array();
  public $childCount = 0;

  public $name = '';
  public $value = '';
  public $attributes = array();

  public function __construct($name, $value='', $attributes=null)
  {
    $this->name = $name;
    $this->value = $value;
    $this->attibutes = $attributes;
  }

  public function addChild($name, $value='')
  {
    $child = new xmlNode($name, $value);
    $this->children[$this->childCount++] = $child;
    return $child;
  }

  public function appendValue($value)
  {
    $this->value .= $value;
  }
}

class xmlParser
{
  private $parser = null;
  private $nodes = array();
  private $nodesCount = 0;

  public function __construct()
  {
    // create and initialize XML parser
    $this->parser = xml_parser_create();
    xml_parser_set_option($this->parser, XML_OPTION_CASE_FOLDING, 0);    
    xml_set_object($this->parser, $this);
    xml_set_element_handler($this->parser, 'elementStart', 'elementEnd');
    xml_set_character_data_handler($this->parser, 'elementData');
  }

  public function __destruct()
  {
    // destroy XML parser
    if (isset($this->parser))
    {
      xml_parser_free($this->parser);
    }
  }

  public function parse($xml, $final=true)
  {
    // parse given XML
    $result = xml_parse($this->parser, $xml, $final);

    // log error if occured
    if (!$result)
    {
      logError("XML parser error: " . xml_error_string(xml_get_error_code($this->parser)));
      logError("  on line: " . xml_get_current_line_number($this->parser));
    }

    return $result;
  }

  public function getRoot()
  {
    return $this->nodes[0];
  }

  function elementStart($parser, $name, $attributes)
  {
    if ($this->nodesCount == 0)
    {
      $child = new xmlNode($name);
    }
    else
    {
      $child = $this->nodes[$this->nodesCount - 1]->addChild($name);
    }
    $child->attributes = $attributes;
    $this->nodes[$this->nodesCount++] = $child;
  }
  
  function elementEnd($parser, $name)
  {
    $this->nodesCount--;
  }

  function elementData($parser, $data)
  {
    $tag = $this->nodes[$this->nodesCount - 1];
    $tag->appendValue($data);
  }
}
?>
