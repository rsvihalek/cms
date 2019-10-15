<?php
include_once(__DIR__ . '/page.php');

function newsBlock($visibility, $langid)
{
  return '<textarea cols="60" rows="20">' . htmlentities(frontendNews($visibility, $langid)) . '</textarea>';
}

class frontendNews extends frontendAdminPage
{
  function title()
  {
    return frontendText('News');
  }

  function generateAdminBody()
  {
    // call parent implementation
    parent::generateAdminBody();
    
?>
<table>
<tr><th></th><th></th></tr>
<tr><td><?php echo(newsBlock(1, 0)); ?></td>
<td><?php echo(newsBlock(1, 1)); ?></td></tr>
<tr><td><?php echo(newsBlock(2, 0)); ?></td>
<td><?php echo(newsBlock(2, 1)); ?></td></tr>
</table>
<?php
  }
  
}
$page = new frontendNews();
?>
