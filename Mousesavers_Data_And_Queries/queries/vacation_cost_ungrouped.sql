/*Constants*/
DECLARE @Quick_Service_Plan INT=57;
DECLARE @Disney_Dining_Plan INT=94;

/*User Variables*/
DECLARE @Park_Days INT=5;
/*Use Ticket_1_Day,Ticket_2_Day,etc to directly find whether the park_days match up*/
DECLARE @Park_Days_Written VARCHAR(50)=CONCAT('Ticket_',@Park_Days,'_Day');

DECLARE @Hotel_Nights INT=4;
DECLARE @Party_Size INT=4;
DECLARE @Daily_Other INT=0;
DECLARE @Selected_Plan VARCHAR(50)='Disney';

DECLARE @Max_Price INT=999999;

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
   FROM Disney_Date_Prices
   ) p  
UNPIVOT  
   (Price FOR Stay_Duration IN   
      (Ticket_1_Day, Ticket_2_Day, Ticket_3_Day, Ticket_4_Day, Ticket_5_Day,Ticket_6_Day,Ticket_7_Day)  
)AS unpvt),
Disney_Prices_Summed AS
(
SELECT d.Park_Day AS Start_Day,DATEADD(Day,@Park_Days-1,d.Park_Day) AS End_Day,
SUM(d.Price) AS Price_Sum,
SUBSTRING(MIN(d.Stay_Duration),8,1) AS Stay_Duration
FROM Disney_Date_Prices_Unpivot d
JOIN Disney_Date_Prices_Unpivot d2
ON d2.Park_Day BETWEEN d.Park_Day AND DATEADD(Day,@Park_Days-1,d.Park_Day)
AND d.Stay_Duration=d2.Stay_Duration
WHERE d.Park_Day<=DATEADD(Day,-@Park_Days+1,'2025-12-31') AND d.Stay_Duration=@Park_Days_Written
GROUP BY d.Park_Day
),
Disney_Parks_and_Hotels AS
(
SELECT h.Name,Category_Tier,Category,Season,p.Start_Day AS Start_Day,p.End_Day AS End_Day,
Price_Sum,
Standard_Room*@Hotel_Nights AS Standard_Room,
Preferred_Room*@Hotel_Nights AS Preferred_Room,
@Daily_Additional*@Park_Days AS Additional_Expenses,
Price_Sum+(Standard_Room*@Hotel_Nights)+(@Daily_Additional*@Hotel_Nights) AS Total_Standard,
Price_Sum+(Preferred_Room*@Hotel_Nights)+(@Daily_Additional*@Hotel_Nights) AS Total_Preferred
FROM Disney_Hotel_Info h
JOIN Disney_Prices_Summed p
ON 
(MONTH(p.Start_Day)>MONTH(h.Start_Day) OR (MONTH(p.Start_Day)=MONTH(h.Start_Day) AND DAY(p.Start_Day)>=DAY(h.Start_Day)))
AND
(MONTH(p.Start_Day)<MONTH(h.End_Day) OR (MONTH(p.Start_Day)=MONTH(h.End_Day) AND DAY(p.Start_Day)<=DAY(h.End_Day)))
WHERE Category!='Cabin'
)
SELECT Category_Tier,
MIN(Category) AS Category,MIN(Start_Day) AS Start_Day,MIN(End_Day) AS End_Day,
MIN(Season) AS Season,
ROUND(AVG(Price_Sum),0) AS Price_Sum,
ROUND(AVG(Standard_Room),0) AS Standard_Room,
ROUND(AVG(Preferred_Room),0) AS Preferred_Room,
ROUND(AVG(Additional_Expenses),0) AS Additional_Expenses,
ROUND(AVG(Total_Standard),0) AS Total_Standard,
ROUND(AVG(Total_Preferred),0) AS Total_Preferred
FROM Disney_Parks_and_Hotels
WHERE Total_Standard<=@Max_Price
GROUP BY Start_Day,Category_Tier
ORDER BY End_Day,Category_Tier;