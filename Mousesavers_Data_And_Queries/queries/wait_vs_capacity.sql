WITH Parks_Rides_Joined AS
(SELECT t.Name,Capacity,Average_Wait,
ROW_NUMBER() OVER (PARTITION BY t.Name ORDER BY w.Average_Wait DESC) AS Park_Rank
FROM Theme_Park_Overview t
JOIN Wait_Times_2023 w
ON t.Name=w.Park)
SELECT Name,
MAX(Capacity) AS Capacity,
ROUND(AVG(Average_Wait),0) AS Average_Wait,
ROUND(MAX(Capacity)/AVG(Average_Wait),0) AS Capacity_vs_Wait
FROM Parks_Rides_Joined p
WHERE Park_Rank<=10
GROUP BY Name
ORDER BY Capacity_vs_Wait;