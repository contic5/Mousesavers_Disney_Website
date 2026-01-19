<?php
require("setup.php");

$max_rank=10;
$max_time=180;
$direction="DESC";
// Select Query
$tsql =
<<<THEBIGFINISH

/*Given a certain amount of time, how many of the top 10 rides can you get done?*/

WITH Parks_Ranked AS
(
SELECT c.ID,c.Park,c.Ride,
ROW_NUMBER() OVER (PARTITION BY c.Park ORDER BY c.Average_Wait DESC) AS Park_Rank,
c.Average_Wait,c.Max_Wait
FROM Ride_Wait_Times_2023 c
),
Parks_Filtered AS
(
    SELECT Ride,Park,Park_Rank,
    (SELECT SUM(Average_Wait) FROM Parks_Ranked p2 WHERE p2.Park=p.Park AND p2.Park_Rank<=p.Park_Rank AND p2.Park_Rank<=$max_rank) AS Average_Wait_Sum
    FROM Parks_Ranked p
    WHERE Park_Rank<=$max_rank
),
Parks_Summed AS
(
SELECT Park,
CASE
WHEN MIN(Average_Wait_Sum)>$max_time THEN 0
ELSE (SELECT MAX(Park_Rank) FROM Parks_Filtered f2 WHERE f.Park=f2.Park AND f2.Average_Wait_Sum<=$max_time)
END AS Total,
(SELECT MAX(Average_Wait_Sum) FROM Parks_Filtered f2 WHERE f.Park=f2.Park AND f2.Average_Wait_Sum<=$max_time) AS Time_Required
FROM Parks_Filtered f
GROUP BY Park
)
SELECT Park,Total,Time_Required,
(SELECT STRING_AGG(Ride,' | ') WITHIN GROUP (ORDER BY Park_Rank ASC) FROM Parks_Filtered f WHERE Average_Wait_Sum<=$max_time AND f.Park=s.Park) AS Rideable_Rides,
(SELECT STRING_AGG(Ride,' | ') WITHIN GROUP (ORDER BY Park_Rank ASC) FROM Parks_Filtered f WHERE f.Park=s.Park) AS All_Rides
FROM Parks_Summed s
ORDER BY Total DESC,Time_Required $direction;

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