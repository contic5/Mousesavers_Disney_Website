<?php
require("setup.php");

$Quick_Service_Plan=57;
$Disney_Dining_Plan=94;

$Park_Days=4;
$Park_Days_Written="Ticket_".$Park_Days."_Day";
$Hotel_Nights=4;
$Party_Size=4;
$Daily_Other=0;
$Max_Price=999999;
$Selected_Plan='Disney';

$Daily_Additional=0;
if($Selected_Plan=="Quick")
{
    $Daily_Additional=($Party_Size*$Quick_Service_Plan)+$Daily_Other;
}
else
{
    $Daily_Additional=($Party_Size*$Disney_Dining_Plan)+$Daily_Other;
}
// Select Query
$tsql =
<<<THEBIGFINISH

WITH Disney_Date_Prices_Unpivot AS
(
SELECT ID, Park_Day, Stay_Duration,$Party_Size*Price AS Price  
FROM   
   (SELECT *  
   FROM Disney_Date_Prices
   ) p  
UNPIVOT  
   (Price FOR Stay_Duration IN   
      (Ticket_1_Day, Ticket_2_Day, Ticket_3_Day, Ticket_4_Day, Ticket_5_Day,Ticket_6_Day,Ticket_7_Day)  
)AS unpvt),
Disney_Prices_Summed AS
(
SELECT d.Park_Day AS Start_Day,DATEADD(Day,$Park_Days-1,d.Park_Day) AS End_Day,
SUM(d.Price) AS Price_Sum,
SUBSTRING(MIN(d.Stay_Duration),8,1) AS Stay_Duration
FROM Disney_Date_Prices_Unpivot d
JOIN Disney_Date_Prices_Unpivot d2
ON d2.Park_Day BETWEEN d.Park_Day AND DATEADD(Day,$Park_Days-1,d.Park_Day)
AND d.Stay_Duration=d2.Stay_Duration
WHERE d.Park_Day<=DATEADD(Day,-$Park_Days+1,'12-31-25') AND d.Stay_Duration='$Park_Days_Written'
GROUP BY d.Park_Day
),
Disney_Parks_and_Hotels AS
(
SELECT Category_Tier,MIN(Category) AS Category,Season,
CAST(MIN(h.Start_Day) AS VARCHAR(20)) AS Start_Day,CAST(MAX(h.End_Day) AS VARCHAR(20)) AS End_Day,
ROUND(AVG(Price_Sum),0) AS Park_Sum,
ROUND(AVG(Standard_Room),0)*$Hotel_Nights AS Standard_Room,
ROUND(AVG(Preferred_Room),0)*$Hotel_Nights AS Preferred_Room,
$Daily_Additional*$Park_Days AS Additional_Expenses,
ROUND(AVG(Price_Sum),0)+(ROUND(AVG(Standard_Room),0)*$Hotel_Nights)+($Daily_Additional*$Hotel_Nights) AS Total_Standard,
ROUND(AVG(Price_Sum),0)+(ROUND(AVG(Preferred_Room),0)*$Hotel_Nights)+($Daily_Additional*$Hotel_Nights) AS Total_Preferred
FROM Disney_Hotel_Info h
JOIN Disney_Prices_Summed p
ON 
(MONTH(p.Start_Day)>MONTH(h.Start_Day) OR (MONTH(p.Start_Day)=MONTH(h.Start_Day) AND DAY(p.Start_Day)>=DAY(h.Start_Day)))
AND
(MONTH(p.Start_Day)<MONTH(h.End_Day) OR (MONTH(p.Start_Day)=MONTH(h.End_Day) AND DAY(p.Start_Day)<=DAY(h.End_Day)))
WHERE Category!='Cabin'
GROUP BY Category_Tier,Season
)
SELECT *
FROM Disney_Parks_and_Hotels
WHERE Total_Standard<=$Max_Price
ORDER BY End_Day,Category_Tier;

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