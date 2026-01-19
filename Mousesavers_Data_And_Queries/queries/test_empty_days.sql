SELECT Start_Day, End_Day 
FROM Disney_Hotel_Info 
WHERE TRY_CAST(Start_Day AS DATE) IS NULL 
   OR TRY_CAST(End_Day AS DATE) IS NULL;