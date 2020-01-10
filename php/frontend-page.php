<?php
include_once 'constants.php';
include_once 'frontend.php';
include_once 'session.php';

define('STATIC_ROOT', 'https://static.activitymon.com/account/v1/');

$page->initialize();

// load localized page texts
frontendLoadTexts($sessionlangid);

// obtain action and let the page to handle it
$action = $environment->getParam('action');
if (!empty($action))
{
  $page->handleAction($action);
}

?>
<!doctype html>
<html>
<head>
<?php
$page->generateHead();
?>
</head>

<body class="html front not-logged-in one-sidebar sidebar-first page-node">

<div id="header_wrapper">
  <div id="inner_header_wrapper">

    <header id="header" role="banner">
      <table class="invisible"><tr class="invisible"><td class="invisible">
      <div id="logo"><a href="/" title="Home"><img src="https://static.activitymon.com/account/v1/logo.png" width="48" height="48" /></a></div>
      <h1 id="site-title">
        <a href="/" title="Home"><?php echo $site['label']; ?></a>
        <div id="site-description">Komplexní monitorovací řešení</div>
      </h1>
      </td><td class="headeraccount">
<?php
// for anonymous session generate login link
if (sessionIsAnonymous())
{
?>
        <a href="/user.php" title=""><?php frontendEchoText('Login'); ?></a>
        <a href="/registration.php" title=""><?php frontendEchoText('Registration'); ?></a>
<?php
}
else
{
?>
        <a href="/settings.php" title=""><?php echo($sessionuser); ?></a>
        <a href="/user.php?action=logout" title=""><?php frontendEchoText('Logout'); ?></a>
<?php
}
?>    <br /><br />
      <a href='/shop.php?show=cart'><img src='https://static.activitymon.com/img/cart/48.png' align='right' width='40' />
      <?php echo(frontendMoney($session['carttotal'] * (1 + VAT)) . " " . frontendText('WithVat') . "<br />" . frontendMoney($session['carttotal']) . " " . frontendText('WithoutVat')); ?>
      </a>
      </td></tr></table>
<!--      <div class="clear"></div> -->
    </header>

    <div class="menu_wrapper">
      <nav id="main-menu"  role="navigation">
        <a class="nav-toggle" href="#">Menu</a>
        <div class="menu-navigation-container">
          <ul class="menu">
            <li class="first leaf"><a href="/summary.php" title="<?php frontendEchoText('SummaryDesc'); ?>"><?php frontendEchoText('Summary'); ?></a></li>
<?php
if ($environment->hasActivity())
{
?>            <li class="leaf"><a href="/page.php?path=aktivity" title="<?php frontendEchoText('ActivitiesDesc'); ?>"><?php frontendEchoText('Activities'); ?></a></li>
<?php
}
?>            <li class="leaf"><a href="/shop.php" title="<?php frontendEchoText('ShopDesc'); ?>"><?php frontendEchoText('Shop'); ?></a></li>
            <li class="leaf"><a href="/download.php" title="<?php frontendEchoText('DownloadDesc'); ?>"><?php frontendEchoText('Download'); ?></a></li>
            <li class="leaf"><a href="/support.php" title="<?php frontendEchoText('SupportDesc'); ?>"><?php frontendEchoText('Support'); ?></a></li>
<?php

// generate administrator links
if (sessionIsAdministrator())
{
?>
            <li class="leaf"><a href="/page.php?path=administrace" title=""><?php frontendEchoText('Administration'); ?></a></li>
<!--            <li class="leaf"><a href="/invoices.php" title=""><?php frontendEchoText('Invoices'); ?></a></li>
            <li class="leaf"><a href="/logs.php" title=""><?php frontendEchoText('Logs'); ?></a></li> -->
<?php
}
$leftpane = $page->generateLeftPane();
?>
          </ul>
        <div class="clear"></div>
      </nav>
    </div>
  </div>
</div>

<div id="container">
  <div class="content-sidebar-wrap">
    <div id="content">
      <section id="post-content" role="main">
        <div class="region region-content">
          <div id="block-system-main" class="block block-system">
            <div class="content">

              <article class="node node-page node-promoted node-teaser contextual-links-region clearfix" typeof="foaf:Document">

                <!-- page content -->
                <div class="content node-page">
                  <div class="field field-name-body field-type-text-with-summary field-label-hidden">
                    <div class="field-items">
                      <div class="field-item even" property="content:encoded">
                        <?php $page->generateBody(); ?>
                      </div>
                    </div>
                  </div>
                </div>

              </article>
            </div>
          </div>
        </div>
      </section>
    </div>

    <!-- ActivityMon announcements -->
    <aside id="sidebar-first" role="complementary">
      <div class="region region-sidebar-first">
        <div id="block-block-9" class="block block-block contextual-links-region">
          <?php echo($leftpane); ?>
        </div>
      </div>
    </aside>

  </div>
</div>
<?php
// generate page footer
$page->generateFooter();
?>
