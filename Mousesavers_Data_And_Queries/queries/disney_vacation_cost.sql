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
)
SELECT * FROM Disney_Prices_Summed