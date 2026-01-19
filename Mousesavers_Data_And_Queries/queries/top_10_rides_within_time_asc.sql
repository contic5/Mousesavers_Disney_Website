DECLARE @Max_Rank INT=10;
DECLARE @Max_Time INT=180;

/*Given a certain amount of time, how many of the top 10 rides can you get done?*/

WITH Parks_Ranked AS
(
SELECT c.ID,c.Park,c.Ride,
ROW_NUMBER() OVER (PARTITION BY c.Park ORDER BY c.Average_Wait DESC) AS Park_Rank,
c.Average_Wait,c.Max_Wait
FROM Wait_Times_2023 c
),
Parks_Filtered AS
(
    SELECT Ride,Park,Park_Rank,
    (SELECT SUM(Average_Wait) FROM Parks_Ranked p2 WHERE p2.Park=p.Park AND p2.Park_Rank>=p.Park_Rank AND p2.Park_Rank<=@Max_Rank) AS Average_Wait_Sum
    FROM Parks_Ranked p
    WHERE Park_Rank<=@Max_Rank
),
Parks_Summed AS
(
SELECT Park,
CASE
WHEN MIN(Average_Wait_Sum)>@Max_Time THEN 0
ELSE @Max_Rank+1-(SELECT MIN(Park_Rank) FROM Parks_Filtered f2 WHERE f.Park=f2.Park AND f2.Average_Wait_Sum<=@Max_Time)
END AS Total,
(SELECT MAX(Average_Wait_Sum) FROM Parks_Filtered f2 WHERE f.Park=f2.Park AND f2.Average_Wait_Sum<=@Max_Time) AS Time_Required
FROM Parks_Filtered f
GROUP BY Park
)
SELECT Park,Total,Time_Required,
(SELECT STRING_AGG(Ride,' | ') WITHIN GROUP (ORDER BY Park_Rank ASC) FROM Parks_Filtered f WHERE Average_Wait_Sum<=@Max_Time AND f.Park=s.Park) AS Rideable_Rides,
(SELECT STRING_AGG(Ride,' | ') WITHIN GROUP (ORDER BY Park_Rank ASC) FROM Parks_Filtered f WHERE f.Park=s.Park) AS All_Rides
FROM Parks_Summed s
ORDER BY Total DESC,Time_Required ASC;