<?php
/*
 *  Redirect content script
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/scriptoutput.php');

class ScriptGo extends ScriptOutput
{
  private $site =       '';
  private $content =    false;
  private $resource =   '';
  private $languageid = 0;

  public function __construct(string $site, bool $content, string $resource, $languageid)
  {
    parent::__construct();

    $this->site =       $site;
    $this->content =    $content;
    $this->resource =   $resource;
    $this->languageid = $languageid;
  }

  public function invoke(): void
  {
    // generate main URL
    if ($this->content)
    {
      $url = url($this->site, $this->resource, $this->languageid);
    }
    else
    {
      $url = sprintf("https://%s/%s",
                      $this->site,
                      $this->resource);
    }

    $args = [
      'url' => $url
    ];
    $this->renderTemplateToOutput('go.html.twig', $args);
  }
}
?>