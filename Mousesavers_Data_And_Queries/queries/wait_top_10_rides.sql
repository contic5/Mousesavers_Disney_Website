WITH Parks_Joined AS
(
SELECT c.ID,c.Park,c.Ride,
ROW_NUMBER() OVER (PARTITION BY c.Park ORDER BY o.Max_Wait DESC) AS Park_Rank,
c.Average_Wait AS Average_Wait_2023,c.Max_Wait AS Max_Wait_2023,
o.Average_Wait AS Average_Wait_Overall,o.Max_Wait AS Max_Wait_Overall
FROM Wait_Times_2023 c
JOIN Wait_Times_Overall o
ON c.Ride=o.Ride AND c.Park=o.Park
)
SELECT *
FROM Parks_Joined
WHERE Park_Rank<=10
ORDER BY Max_Wait_Overall DESC;