DECLARE @Hotel_Nights INT=1;
DECLARE @Party_Size INT=1;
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
    SELECT ID,Park_Day,DATEADD(Day,@Hotel_Nights-1,Park_Day) AS End_Day,
    SUBSTRING(Stay_Duration,8,1) AS Stay_Duration,Price
    FROM Disney_Date_Prices_Unpivot
    WHERE Stay_Duration LIKE CONCAT('%',@Hotel_Nights,'%')
),
Disney_Prices_Summed AS
(
SELECT Park_Day AS Start_Day,End_Day,
(SELECT SUM(Price)*@Party_Size
FROM Disney_Date_Prices_Prepared d2 
WHERE d2.Park_Day BETWEEN d.Park_Day AND d.End_Day) AS Price_Sum
FROM Disney_Date_Prices_Prepared d
WHERE Stay_Duration=@Hotel_Nights AND d.End_Day<='10-31-25'
)
SELECT Season,MIN(h.Start_Day) AS Start_Day,MAX(h.End_Day) AS End_Day,ROUND(AVG(Price_Sum),0) AS Price_Sum
FROM Disney_Hotel_Info h
JOIN Disney_Prices_Summed p
ON 
(MONTH(p.Start_Day)>MONTH(h.Start_Day) OR (MONTH(p.Start_Day)=MONTH(h.Start_Day) AND DAY(p.Start_Day)>=DAY(h.Start_Day)))
AND
(MONTH(p.End_Day)<MONTH(h.End_Day) OR (MONTH(p.End_Day)=MONTH(h.End_Day) AND DAY(p.End_Day)<=DAY(h.End_Day)))
GROUP BY Season
ORDER BY Price_Sum DESC;