DECLARE @Max_Rank INT=10;

WITH Parks_Joined AS
(
SELECT c.ID,c.Park,c.Ride,
ROW_NUMBER() OVER (PARTITION BY c.Park ORDER BY c.Average_Wait DESC) AS Park_Rank,
c.Average_Wait AS Average_Wait_2023,c.Max_Wait AS Max_Wait_2023,
o.Average_Wait AS Average_Wait_Overall,o.Max_Wait AS Max_Wait_Overall
FROM Wait_Times_2023 c
JOIN Wait_Times_Overall o
ON c.Ride=o.Ride AND c.Park=o.Park
),
Parks_Ranked AS
(
    SELECT Park,
    ROUND(AVG(Average_Wait_2023),0) AS Average_Wait_2023,
    ROUND(AVG(Max_Wait_Overall),0) AS Max_Wait_2023,
    ROUND(AVG(Average_Wait_Overall),0) AS Average_Wait_Overall,
    ROUND(AVG(Max_Wait_Overall),0) AS Max_Wait_Overall,
    STRING_AGG(Ride,' | ') WITHIN GROUP (ORDER BY Park_Rank ASC) AS Top_Rides
    FROM Parks_Joined
    WHERE Park_Rank<=@Max_Rank
    GROUP BY Park
)
SELECT ROW_NUMBER() OVER(ORDER BY Average_Wait_2023 DESC) AS Rank,
* FROM Parks_Ranked
ORDER BY Average_Wait_Overall DESC;