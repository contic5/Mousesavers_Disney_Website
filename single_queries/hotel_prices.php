<?php
require("setup.php");
$hotel_nights=4;
$direction="MIN";
// Select Query
$tsql =
<<<THEBIGFINISH

WITH Hotel_Prices AS
(
    SELECT
    Category,
    Season,
    MIN(Start_Day) AS Start_Day,
    MAX(End_Day) AS End_Day,
    $hotel_nights*MIN(Standard_Room) AS Min_Standard,
    $hotel_nights*ROUND(AVG(Standard_room),0) AS Avg_Standard,
    $hotel_nights*MAX(Standard_Room) AS Max_Standard
    FROM Disney_Hotel_Info h2
    WHERE Category!='Cabin'
    GROUP BY Category,Season
),
Hotel_Prices_Pivoted AS
(
SELECT Season,Value_Min,Moderate_Min,Deluxe_Min,Value_Avg,Moderate_Avg,Deluxe_Avg,Value_Max,Moderate_Max,Deluxe_Max
FROM
(
    SELECT Season,
    Category+'_Min' AS Category_Min,
    Category+'_Avg' As Category_Avg,
    Category+'_Max' As Category_Max,
    Min_Standard,Avg_Standard,Max_Standard
    FROM Hotel_Prices
) p
PIVOT
(
    MIN(Min_Standard)
    FOR Category_Min IN ([Value_Min], [Moderate_Min], [Deluxe_Min])
) AS pvt_min
PIVOT
(
    MIN(Avg_Standard)
    FOR Category_Avg IN ([Value_Avg], [Moderate_Avg], [Deluxe_Avg])
) AS pvt_avg
PIVOT
(
    MIN(Max_Standard)
    FOR Category_Max IN ([Value_Max], [Moderate_Max], [Deluxe_Max])
) AS pvt_max
)
SELECT
h.Season,
CAST(MIN(h2.Start_Day) AS VARCHAR(20)) AS Start_Day,
CAST(MAX(h2.End_Day) AS VARCHAR(20)) AS End_Day,
MAX(Value_Min) AS Value_Min,MAX(Value_Avg) AS Value_Avg,MAX(Value_Max) AS Value_Max,
MAX(Moderate_Min) AS Moderate_Min,MAX(Moderate_Avg) AS Moderate_Avg,MAX(Moderate_Max) AS Moderate_Max,
MAX(Deluxe_Min) AS Deluxe_Min,MAX(Deluxe_Avg) AS Deluxe_Avg,MAX(Deluxe_Max) AS Deluxe_Max
FROM Hotel_Prices_Pivoted h
JOIN Disney_Hotel_Info h2
ON h.season=h2.season
GROUP BY h.Season
HAVING MAX(Value_Min) IS NOT NULL AND MAX(Moderate_Min) IS NOT NULL AND MAX(Deluxe_Min) IS NOT NULL
ORDER BY $direction(h2.Start_Day);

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