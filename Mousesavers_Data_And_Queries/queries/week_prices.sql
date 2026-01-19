DECLARE @Start_Week INT = 1;
DECLARE @End_Week INT = 52;
DECLARE @Hotel_Nights INT=4;

WITH Numbers AS (
    SELECT @Start_Week AS Number
    UNION ALL
    SELECT Number + 1
    FROM Numbers
    WHERE Number < @End_Week
),
Week_Numbers AS
(
    SELECT Number AS Week_Number
    FROM Numbers
),
Hotel_Info_Ungrouped AS
(
SELECT Week_Number,Name,Start_Day,End_Day,@Hotel_Nights*Standard_Room AS Standard_Room,Category,
CAST(DATEADD(WEEK, Week_Number-1, '2025/01/01') AS DATE) AS Week_Start_Day
FROM Week_Numbers w
JOIN Disney_Hotel_Info h
ON Week_Number>=DATEPART(ww,Start_Day) AND Week_Number<=DATEPART(ww,End_Day)
),
Hotel_Info_Grouped AS
(
SELECT Week_Number,MIN(Week_Start_Day) AS Week_Start_Day,Category,
AVG(Standard_Room) AS Standard_Room
FROM Hotel_Info_Ungrouped
WHERE Category!='Cabin'
GROUP BY Week_Number,Category
)
SELECT * FROM
(
    SELECT Category,Week_Number,Week_Start_Day,Standard_Room
    FROM
    Hotel_Info_Grouped
) p
PIVOT
(
    AVG(Standard_Room)
    FOR Category IN ([Value],[Moderate],[Deluxe])
) AS pvt;