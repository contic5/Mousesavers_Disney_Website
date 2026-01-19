WITH Season_Table AS
(
SELECT Season,MIN(Start_Day) AS Start_Day,MAX(End_Day) AS End_Day
FROM Disney_Hotel_Info
GROUP BY Season
)
SELECT MIN(Season) AS Season,MIN(Start_Day) AS Start_Day,MAX(End_Day) AS End_Day,
ROUND(AVG(Crowd_Level),0) AS Crowd_Level
FROM Season_Table s
JOIN Disney_Crowd_Levels d
ON d.Date>=Start_Day AND d.Date<=End_Day
GROUP BY Season
ORDER BY Start_Day