<?php
include_once(__DIR__ . '/vendor/autoload.php');

include_once(__DIR__ . '/environment/current.php');
include_once(__DIR__ . '/actmon.php');

// initialize twig templating engine stuff
$loader = new \Twig\Loader\FilesystemLoader(__DIR__ . '/templates');
$twig = new \Twig\Environment($loader, [
    'cache' => $environment->getPathTwigCache(),
]);

class ScriptOutput
{
  private $httpStatus = 200;
  private $httpHeaders = array();
  private $output = '';
  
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

  protected function appendToOutput($output)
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
    global $environment;
    global $twig;
    global $site;
    global $session;

    $feature['activity'] = $environment->hasActivity();

    $args['STATIC_ROOT'] = 'https://static.activitymon.com/account/v1/';
    $args['feature'] =     $feature;
    $args['site'] =        $site;
    return $twig->render($template, $args);
  }

  protected function renderTemplateToOutput($template, $args=[])
  {
    $output = $this->renderTemplate($template, $args);
    $this->appendToOutput($output);
  }
}
?>
