<?php
// start script procesing
scriptStart($scriptid);

// handle session related stuff
include_once(__DIR__ . '/session.php');
sessionHandle();

include_once('frontend-page.php');

// finish script processing
scriptStop();
?>
