<?php
/*
 *  Older events page
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../page.php');

class PageOlderEvents extends Page
{
  public function __construct ()
  {
    parent::__construct();

    $this->texts['OlderEvents'] = '';
  }

  protected function title(): string
  {
    return $this->texts['OlderEvents'];
  }

  protected function generateBody(): string
  {
    global $session;
    global $twig;

    $news = "<img src='https://static.activitymon.com/img/event.png' width='64' height='64' align='right' />\n";
    $news .= frontendNews(2, $session['langid']);

    $twigTemplate = $twig->createTemplate($news);
    return $twigTemplate->render($this->args);
  }
}
$page = new PageOlderEvents();
?>
