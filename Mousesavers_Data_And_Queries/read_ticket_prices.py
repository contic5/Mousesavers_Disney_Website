import requests
from bs4 import BeautifulSoup
import pandas as pd
import time
from collections import defaultdict
import os

def blank():
    return [-1 for _ in range(8)]

def main():
    date_dictionary=defaultdict(blank)
    for file_number in range(1,8):
        file_path=f"ticket_prices_html_2025/day_prices_{file_number}.html"
        if os.path.exists(file_path): 
            with open(file_path) as ticket_file:
                soup=BeautifulSoup(ticket_file.read())
                month_divs=soup.find_all("wdat-calendar",id="calendar")
                print(len(month_divs))
                print(f"ticket_prices_html_2025/day_prices_{file_number}.html")
                for month_div in month_divs:
                    date_items=month_div.find_all("wdat-date")
                    price_items=month_div.find_all("dprd-price")
                    for date_item,price_item in zip(date_items,price_items):
                        day=date_item["slot"]
                        price=price_item["aria-label"]
                        price=int(price.split(" ")[0])
                        date_dictionary[day][file_number]=price
                print()
            
    print(date_dictionary)
    date_df=pd.DataFrame.from_dict(date_dictionary,orient='index')
    print(date_df.head())
    date_df.to_excel("Date Prices.xlsx")

if __name__=="__main__":
    main()