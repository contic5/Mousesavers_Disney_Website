DECLARE @Tip_Percent INT=20;
DECLARE @Overall_Percent FLOAT=(100.0+@Tip_Percent)/100;

SELECT Cuisine,ROUND(AVG(@Overall_Percent*Min_Cost),2) AS Average_Cost
FROM Disney_Restaurant_Data
GROUP BY Cuisine
ORDER BY Average_Cost DESC;