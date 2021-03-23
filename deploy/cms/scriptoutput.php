<?php
/*
 *  TWIG based script base class
 *
 *  (c) Copyright 2020 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/vendor/autoload.php');

include_once(__DIR__ . '/environment/current.php');
include_once(__DIR__ . '/actmon.php');
include_once(__DIR__ . '/SiteMap.php');

// initialize twig templating engine stuff
$loader = new \Twig\Loader\FilesystemLoader(__DIR__ . '/templates');
$twig = new \Twig\Environment($loader, [
    'cache' => $environment->getPathCacheTwig(),
]);

$function = new \Twig\TwigFunction('path', function ($content, $langid=null) {
  return path($content, $langid);
});
$twig->addFunction($function);
function path($content, $langid=null): string
{
  global $site;
  return SiteMap::instance()->getSiteContentPath($site['dns'], $content, $langid);
}

$function = new \Twig\TwigFunction('url', function ($site, $content, $langid=null) {
  return url($site, $content, $langid);
});
$twig->addFunction($function);
function url(string $site, $content, $langid=null): string
{
  return SiteMap::instance()->getUrl($site, $content, $langid);
}

class ScriptOutput
{
  private $httpStatus = 200;
  private $httpHeaders = array();
  private $output = '';

  public function __construct()
  {
  }
  
  public function handleAction($action)
  {
    logWarning("Unhandled action: " . $action);
  }

  public function invoke()
  {
  }

  public function getOutput()
  {
    return $this->output;
  }

  public function appendToOutput($output)
  {
    $this->output .= $output;
  }

  public function getHttpStatus()
  {
    return $this->httpStatus;
  }

  public function setHttpStatus($status)
  {
    $this->httpStatus = $status;
  }

  public function setHttpHeader($header, $replace=null, $status=null)
  {
    // TODO: handle $replace variable
    $index = count($this->httpHeaders);
    $this->httpHeaders[$index] = $header;

    if (isset($status))
    {
      $this->httpStatus = $status;
    }
    //header($header, $replace, $status);
  }

  public function getHttpHeaders()
  {
    return $this->httpHeaders;
  }

  protected function renderTemplate($template, $args=[])
  {
    global $twig;
    global $site;

    $args['STATIC_ROOT'] = 'https://static.activitymon.com/account/v1/';
    $args['site'] =        $site;
    return $twig->render($template, $args);
  }

  protected function renderTemplateToOutput($template, $args=[])
  {
    $output = $this->renderTemplate($template, $args);
    $this->appendToOutput($output);
  }

  // TODO: remove this method when
  public function loadLocalizedTexts(): void
  {
  }
}
?>
