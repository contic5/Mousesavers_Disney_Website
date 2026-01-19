DECLARE @Restaurants_Per_Park INT=3;
DECLARE @Party_Members INT=4;
DECLARE @Tip_Percent INT=20;
DECLARE @Overall_Percent FLOAT=(100.0+@Tip_Percent)/100;
DECLARE @Order VARCHAR(20)='DESC';

WITH Disney_Restaurant_Data_Ranked AS
(
SELECT *,
CASE
WHEN @Order='DESC' THEN ROW_NUMBER() OVER (PARTITION BY Park ORDER BY Max_Cost DESC, Name)
ELSE ROW_NUMBER() OVER (PARTITION BY Park ORDER BY Min_Cost ASC, Name)
END AS Park_Rank,
CAST((Min_Cost+Max_Cost)/2*@Party_Members AS INT) AS Avg_Cost,
CAST(@Overall_Percent*(Min_Cost+Max_Cost)/2*@Party_Members AS INT) AS Avg_Cost_Tip,
CAST(@Overall_Percent*(Min_Cost)*@Party_Members AS INT) AS Min_Cost_Tip,
CAST(@Overall_Percent*(Max_Cost)*@Party_Members AS INT) AS Max_Cost_Tip
FROM Disney_Restaurant_Data
)
SELECT Name,Park,Avg_Cost,Avg_Cost_Tip
FROM Disney_Restaurant_Data_Ranked
WHERE Park_Rank<=@Restaurants_Per_Park
ORDER BY Park,Avg_Cost