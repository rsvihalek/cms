<?php
/*
 *  XML helper
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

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

function xmlData($node)
{
  $data = $node->nodeName;

  $appendvalue = 1;
  $childnodes = $node->childNodes;
  for ($i = 0; $i < $childnodes->length; ++$i)
  {
    $item = $childnodes->item($i);
    if ($item->nodeType == XML_ELEMENT_NODE)
    {
      $data .= xmlData($item);
      $appendvalue = 0;
    }
  }

  if ($appendvalue)
  {
    $data .= $node->nodeValue;
  }

  return $data;
}

function xmlSign($doc, $root)
{
  // obtain data to sign
  $data = xmlData($root);
//  logDebug2($data);

  // prepare private key
  $privatekey = "-----BEGIN RSA PRIVATE KEY-----\n" .
                "MIIBygIBAAJhANNNtLZSohNhmIfRw6N53Zcmd9ui8wf23uNtehptCWueHmCaXqXg\n" .
                "zPyOOplbwt72iJiB56wfNsmB8DW34vQcT+MwUCCjIPYgClCJ60wnQ2/n2sG+LySn\n" .
                "nzh7d8Jtx3rB4wIDAQABAmAlPUah80I5JDQbi65s+ydAYjkxbjBisPFrJ3ojeh/0\n" .
                "5XL5F3uixFGcGPze1jsrzErIaqc/wwaTThq5cCdBUBKDutfDTy9pvNCceZhNxqen\n" .
                "5KBCHDpasWpkLJdKlJ8dRtECMQD15EqcYfEEtAANbuzdRAtkcgm5xgF1kEUEUuiK\n" .
                "c/Hf4meIfjgqHmZl8ROZFGyzTYUCMQDb/Wp5DxityFodI5OaHi2gLnujOAac+LCR\n" .
                "RmAr+uwrhWyw4hDNU1aThv1hhAzZ2kcCMQDK3UblEDTdkXe9nXeT8VCI1UDK4N5R\n" .
                "VO5r687oc1HpSQvr416I+T23+xYVJHGt2FUCME6xGKwTNV28pFd2CW+AygtZdUqO\n" .
                "WPc/klF1HiO9T0vGH3oqc54u6HI/QFXomXw4MwIwHiDBzsYmDuxL4AeguXaXNCuY\n" .
                "cp5/j/fxQTxmw63Dn1o3It5WS5txE4tf8LX5nME3\n" .
                "-----END RSA PRIVATE KEY-----";

  // sign the data
  openssl_sign($data, $signature, $privatekey, OPENSSL_ALGO_SHA256);

  // add node with the signature
  $signaturetag = $doc->createElement('Signature', bin2hex($signature));
  $root->appendChild($signaturetag);

  return $data;
}
?>
