DECLARE @Stay_Duration INT= 7;
SELECT
MIN(Category) AS Category,MIN(Season) AS Season,MIN(Start_Day) AS Start_Day,MAX(End_Day) AS End_Day,
ROUND(AVG(Standard_Room)*@Stay_Duration,0) AS Avg_Standard_Room,
ROUND(AVG(Preferred_Room)*@Stay_Duration,0) AS Avg_Preferred_Room
FROM Disney_Hotel_Info d
WHERE Category!='Cabin'
GROUP BY Category_Tier,End_Day
ORDER BY Start_Day,Category_Tier;