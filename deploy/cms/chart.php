<?php
/*
 *  Google charts helper
 *
 *  (c) Copyright 2018 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

function chartPie($id, $caption, $result, $width, $height): string
{
  $chart =  "data = new google.visualization.DataTable();\n";
  $chart .= "data.addColumn('string', 'Column');\n";
  $chart .= "data.addColumn('number', 'Count');\n";
  $chart .= "data.addRows([\n";

//  $result = sqlSelect($select);
  $data = NULL;
  $row = sqlFetchRow($result);
  while (!empty($row))
  {
    // obtain operating system statistics
    $os = $row['Label'];
    $count = $row['Count'];

    if (!empty($data))
    {
      $data .= ",\n";
    }
    else
    {
      $data = "";
    }
    $data .= "['" . $os . "', " . $count . "]";

    $row = sqlFetchRow($result);
  }
  sqlFreeResult($result);
  $chart .= $data . "]);\n";

  $chart .= "var options = {'title':'" . $caption . "',\n" .
            "'is3D': true,\n" .
            "'width': " . $width . ",\n" .
            "'height': " . $height . "};\n";

  $chart .= "chart = new google.visualization.PieChart(document.getElementById('" . $id . "'));\n" .
            "google.visualization.events.addListener(chart, 'select', selectHandler);\n" .
            "chart.draw(data, options);\n";

  return $chart;
}

function chartGenerate($drawchart)
{
?>
<script type="text/javascript">
  var data;
  var chart;

  // Load the Visualization API and the piechart package.
  google.charts.load('current', {'packages':['corechart']});

  // Set a callback to run when the Google Visualization API is loaded.
  google.charts.setOnLoadCallback(drawChart);

  // Callback that creates and populates a data table,
  // instantiates the pie chart, passes in the data and
  // draws it.
  function drawChart() {
<?php
    echo($drawchart);
?>
  }

  function selectHandler() {
    var selectedItem = chart.getSelection()[0];
    var value = data.getValue(selectedItem.row, 0);
 //   alert('The user selected ' + value);
  }
</script>
<?php
}

function chartPlace($id, $width, $height): string
{
  return "<div id=\"" . $id . "\" style=\"width:" . $width . "; height:" . $height . "\"></div>\n";
}
?>
