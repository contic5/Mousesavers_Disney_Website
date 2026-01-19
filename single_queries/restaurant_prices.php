<?php
require("setup.php");

$Tip_Percent=20;
$Overall_Percent=(100.0+$Tip_Percent)/100;
// Select Query
$tsql =
<<<THEBIGFINISH


SELECT Cuisine,ROUND(AVG($Overall_Percent*Min_Cost),2) AS Average_Cost
FROM Restaurant_Data
GROUP BY Cuisine
ORDER BY Average_Cost DESC
THEBIGFINISH;

// Executes the query
$stmt = sqlsrv_query($conn, $tsql);

// Error handling
if ($stmt === false) {
    die(formatErrors(sqlsrv_errors()));
}

require("process_single_query.php");
sqlsrv_close($conn);
?>