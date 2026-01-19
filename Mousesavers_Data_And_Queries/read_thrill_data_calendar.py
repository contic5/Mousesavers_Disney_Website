import requests
from bs4 import BeautifulSoup
import datetime
import pandas as pd

file_names=["thrill_data_crowd_calendar_2024.html","thrill_data_crowd_calendar_2025.html"]
crowd_dictionary={"calendar-green3":1,"calendar-green2":2,"calendar-green1":3,"calendar-orange":4,"calendar-red1":5,"calendar-red2":6,"calendar-red3":7}
def main():
    records=[]
    park_date=datetime.date(2024,1,1)

    crowd_classes=[]
    crowd_levels=[]
    for file_name in file_names:
        myfile=open(file_name)
        soup=BeautifulSoup(myfile)

        tbody=soup.find("tbody")
        tds=tbody.find_all("td")

        for td in tds:
            divs=td.find_all("div")
            if len(divs)>1:
                div=divs[1]
                div_2=div.find("div")
                if div_2.has_attr('class'):
                    if div_2['class'][0]:
                        crowd_classes.append(div_2['class'][0])
                        crowd_levels.append(crowd_dictionary[crowd_classes[-1]])

    
    for i in range(len(crowd_classes)):
        records.append([park_date,crowd_levels[i],crowd_classes[i]])
        park_date=park_date+datetime.timedelta(days=1)
    df=pd.DataFrame.from_records(records,columns=["Date","Crowd Level","Crowd Class"])
    print(df["Crowd Class"].unique())
    print(df.head())
    df.to_excel("Disney Crowd Levels.xlsx")

if __name__=="__main__":
    main()