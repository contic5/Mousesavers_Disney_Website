/*How long would it take to get the top 10 rides done at each park*/
DECLARE @Max_Rank INT=10;

WITH Wait_Times_2023_Ranked AS
(
SELECT w.Park,
w.Average_Wait AS Average_Wait_2023,
w.Max_Wait AS Max_Wait_2023,
o.Average_Wait AS Average_Wait_Overall,
o.Max_Wait AS Max_Wait_Overall,
ROW_NUMBER() OVER(PARTITION BY w.Park ORDER BY w.Average_Wait DESC) AS Park_Rank
FROM Wait_Times_2023 w
JOIN Wait_Times_Overall o
ON w.Ride=o.Ride
)
SELECT Park,
SUM(Average_Wait_2023) AS Average_Wait_Sum_2023,
SUM(Max_Wait_2023) AS Max_Wait_Sum_2023,
SUM(Average_Wait_Overall) AS Average_Wait_Sum_Overall,
SUM(Max_Wait_Overall) AS Max_Wait_Sum_Overall
FROM Wait_Times_2023_Ranked
WHERE Park_Rank<=@Max_Rank
GROUP BY Park
ORDER BY Average_Wait_Sum_2023 DESC;