WITH Disney_Restaurant_Cost_Counts AS
(
SELECT Park,[1],[2],[3],[4],([1]+[2]+[3]+[4]) AS Total_Restaurants
FROM  
(
  SELECT Park, Cost_Group
  FROM Disney_Restaurant_Data
) AS SourceTable  
PIVOT  
(  
  COUNT(Cost_Group)
  FOR Cost_Group IN ([1], [2], [3], [4])  
) AS PivotTable
)
SELECT
Park, 
ROUND(100*[1]/[Total_Restaurants],0) AS [0-14.99],
ROUND(100*[2]/[Total_Restaurants],0) AS [15-34.99],
ROUND(100*[3]/[Total_Restaurants],0) AS [35-59.99],
ROUND(100*[4]/[Total_Restaurants],0) AS [60+]
FROM Disney_Restaurant_Cost_Counts;