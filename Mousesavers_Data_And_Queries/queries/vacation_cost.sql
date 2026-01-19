/*Constants*/
DECLARE @Quick_Service_Plan INT=57;
DECLARE @Disney_Dining_Plan INT=94;

/*User Variables*/
DECLARE @Park_Days INT=5;
DECLARE @Hotel_Nights INT=4;
DECLARE @Party_Size INT=4;
DECLARE @Daily_Other INT=0;
DECLARE @Selected_Plan VARCHAR(50)='Disney';

DECLARE @Max_Price INT=10000;

/*Base the daily additional cost on the Dining plan being used*/
DECLARE @Daily_Additional INT;
IF @Selected_Plan='Quick'
BEGIN
    PRINT 'The string matches the constant.';
    SET @Daily_Additional=(@Party_Size*@Quick_Service_Plan)+@Daily_Other;
END
ELSE
BEGIN
    PRINT 'The string does not match the constant.';
    SET @Daily_Additional=(@Party_Size*@Disney_Dining_Plan)+@Daily_Other;
END;

WITH Disney_Date_Prices_Unpivot AS
(
SELECT ID, Park_Day, Stay_Duration,@Party_Size*Price AS Price 
FROM   
   (SELECT *  
   FROM Disney_Date_Prices) p  
UNPIVOT  
   (Price FOR Stay_Duration IN   
      (Ticket_1_Day, Ticket_2_Day, Ticket_3_Day, Ticket_4_Day, Ticket_5_Day,Ticket_6_Day,Ticket_7_Day)  
)AS unpvt),
Disney_Date_Prices_Prepared AS
(
    SELECT ID,Park_Day,DATEADD(Day,@Park_Days-1,Park_Day) AS End_Day,
    SUBSTRING(Stay_Duration,8,1) AS Stay_Duration,Price
    FROM Disney_Date_Prices_Unpivot
    WHERE Stay_Duration LIKE CONCAT('%',@Park_Days,'%')
),
Disney_Prices_Summed AS
(
SELECT Park_Day AS Start_Day,End_Day,
(SELECT SUM(Price)
FROM Disney_Date_Prices_Prepared d2 
WHERE d2.Park_Day BETWEEN d.Park_Day AND d.End_Day) AS Price_Sum
FROM Disney_Date_Prices_Prepared d
WHERE Stay_Duration=@Park_Days AND d.End_Day<='12-31-25'
),
Disney_Parks_and_Hotels AS
(
SELECT Category_Tier,MIN(Category) AS Category,Season,MIN(h.Start_Day) AS Start_Day,MAX(h.End_Day) AS End_Day,
ROUND(AVG(Price_Sum),0) AS Park_Sum,
ROUND(AVG(Standard_Room),0)*@Hotel_Nights AS Standard_Room,
ROUND(AVG(Preferred_Room),0)*@Hotel_Nights AS Preferred_Room,
@Daily_Additional*@Park_Days AS Additional_Expenses,
ROUND(AVG(Price_Sum),0)+(ROUND(AVG(Standard_Room),0)*@Hotel_Nights)+(@Daily_Additional*@Hotel_Nights) AS Total_Standard,
ROUND(AVG(Price_Sum),0)+(ROUND(AVG(Preferred_Room),0)*@Hotel_Nights)+(@Daily_Additional*@Hotel_Nights) AS Total_Preferred
FROM Disney_Hotel_Info h
JOIN Disney_Prices_Summed p
ON 
(MONTH(p.Start_Day)>MONTH(h.Start_Day) OR (MONTH(p.Start_Day)=MONTH(h.Start_Day) AND DAY(p.Start_Day)>=DAY(h.Start_Day)))
AND
(MONTH(p.Start_Day)<MONTH(h.End_Day) OR (MONTH(p.Start_Day)=MONTH(h.End_Day) AND DAY(p.Start_Day)<=DAY(h.End_Day)))
WHERE Category!='Cabin'
GROUP BY Category_Tier,Season
)
SELECT * FROM Disney_Parks_and_Hotels
WHERE Total_Standard<=@Max_Price
ORDER BY End_Day,Category_Tier;