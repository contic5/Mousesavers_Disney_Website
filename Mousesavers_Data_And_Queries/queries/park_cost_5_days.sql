/*What is the overall cost for staying a specific number of days with a specific party size. Window sum is used to calculate the running price sum across multiple days*/
DECLARE @Park_Days INT=5;
DECLARE @Party_Size INT=4;
WITH Disney_Date_Prices_Unpivot AS
(
SELECT ID, Park_Day, Stay_Duration,Price  
FROM   
   (SELECT *  
   FROM Disney_Date_Prices) p  
UNPIVOT  
   (Price FOR Stay_Duration IN   
      (Ticket_1_Day, Ticket_2_Day, Ticket_3_Day, Ticket_4_Day, Ticket_5_Day,Ticket_6_Day,Ticket_7_Day)  
)AS unpvt),
Disney_Date_Prices_Prepared AS
(
    SELECT ID,Park_Day AS Start_Day,DATEADD(Day,@Park_Days-1,Park_Day) AS End_Day,
    SUBSTRING(Stay_Duration,8,1) AS Stay_Duration,Price
    FROM Disney_Date_Prices_Unpivot
    WHERE Stay_Duration LIKE CONCAT('%',@Park_Days,'%')
)
SELECT Start_Day,End_Day,
(SELECT SUM(Price)*@Party_Size
FROM Disney_Date_Prices_Prepared d2 
WHERE d2.Start_Day BETWEEN d.Start_Day AND d.End_Day) AS Price_Sum
FROM Disney_Date_Prices_Prepared d
WHERE Stay_Duration=@Park_Days AND d.End_Day<='10-31-25'
ORDER BY Price_Sum ASC;