DECLARE @Hotel_Nights INT= 5;
DECLARE @Party_Members INT= 4;
DECLARE @Tip_Percent INT=20;
DECLARE @Overall_Percent FLOAT=(100.0+@Tip_Percent)/100;

SELECT DISTINCT Cost_Group,
AVG(Min_Cost+Max_Cost)/2*@Hotel_Nights*@Party_Members AS Avg_Cost,
AVG(Min_Cost)*@Hotel_Nights*@Party_Members AS Min_Cost,
AVG(Max_Cost)*@Hotel_Nights*@Party_Members AS Max_Cost,
CAST(@Overall_Percent*AVG(Min_Cost+Max_Cost)/2*@Hotel_Nights*@Party_Members AS INT) AS Avg_Cost_Tip,
CAST(@Overall_Percent*AVG(Min_Cost)*@Hotel_Nights*@Party_Members AS INT) AS Min_Cost_Tip,
CAST(@Overall_Percent*AVG(Max_Cost)*@Hotel_Nights*@Party_Members AS INT) AS Max_Cost_Tip
FROM Disney_Restaurant_Data
GROUP BY Cost_Group
