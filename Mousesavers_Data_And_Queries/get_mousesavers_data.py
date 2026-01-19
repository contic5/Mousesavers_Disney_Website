import requests
from bs4 import BeautifulSoup
import pandas as pd
import time

def save_data(date_list):
    print("Data Saved",len(date_list))
    date_df=pd.DataFrame.from_dict(date_list)
    date_df.to_excel("Hotel Date Info.xlsx")

def main():
    hotel_df=pd.read_excel("Hotel_Links.xlsx")
    date_list=[]
    for index,row in hotel_df.iterrows():
        response=requests.get(row["Link"])
        print(row["Name"],response.status_code)
        soup=BeautifulSoup(response.text)

        table=soup.find("table")
        trs=table.find_all("tr")
        date_keys=[]
        for td in trs[0]:
            date_keys.append(td.text)

        for tr in trs[1:]:
            date_info={}
            date_info["Name"]=row["Name"]
            date_info["Category"]=row["Category"]
            td_loc=0
            for td in tr:
                if td_loc>1:
                    parts=td.text.split("\xa0· ")
                    average_cost=parts[len(parts)//2]
                    #ValueError: invalid literal for int() with base 10: '133\xa0· 155\xa0· 193'
                    average_cost=average_cost.replace("$","")
                    if average_cost.isnumeric():
                        average_cost=int(average_cost)
                        date_info[date_keys[td_loc]]=average_cost
                    else:
                        date_info[date_keys[td_loc]]="#N/A"
                else:
                    date_info[date_keys[td_loc]]=td.text
                td_loc+=1
            date_list.append(date_info)
        save_data(date_list)
        time.sleep(1)
    
    save_data(date_list)

if __name__=="__main__":
    main()