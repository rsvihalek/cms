<?php
include_once(__DIR__ . '/../sql.php');

class Environment
{
  protected $httpHost      = 'undefined.cz';
  protected $remoteAddr    = '0.0.0.0';
  protected $phpSelf       = '/unknown.php';
  protected $https         = 1;
  protected $requestMethod = '';
  protected $httpUserAgent = 'unknown';
//  protected $allHeaders    = array();

  public function getHttpHost()
  {
    return $this->httpHost;
  }

  public function getRemoteAddr()
  {
    return $this->remoteAddr;
  }

  public function getPhpSelf()
  {
    return $this->phpSelf;
  }

  public function isHttps()
  {
    return $this->https;
  }

  public function getRequestMethod()
  {
    return $this->requestMethod;
  }

  public function getHttpUserAgent()
  {
    return $this->httpUserAgent;
  }

/*  public function getAllHeaders()
  {
    return $this->allHeaders;
  }*/
}
?>
