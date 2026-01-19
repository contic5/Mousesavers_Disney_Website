import requests
from bs4 import BeautifulSoup
import pandas as pd
import time

def main():
    with open("restaurant_data.html") as restaurant_file:
        soup=BeautifulSoup(restaurant_file.read())
        main_divs=soup.find_all("div",class_="group ng-star-inserted")
        restaurant_list=[]
        park_names=["Animal Kingdom","Disney Hollywood Studios","Epcot","Magic Kingdom"]

        for main_div in main_divs:
            restaurant_cards=main_div.find_all("finder-list-card",class_="ng-star-inserted")
            for restaurant_card in restaurant_cards:
    
                restaurant_dict={}
                restaurant_card_inner=restaurant_card.find("div")
                value_divs=restaurant_card_inner.find_all("div")
                restaurant_dict["Name"]=value_divs[4].text
                restaurant_dict["Cuisine"]=value_divs[3].text
                restaurant_dict["Restaurant Type"]=value_divs[5].text
                restaurant_dict["Park"]=value_divs[6].text

                #Number of dollars indicates cost group
                restaurant_dict["Cost"]=len(value_divs[7].text.split(" ")[0])

                restaurant_list.append(restaurant_dict)
                print(restaurant_dict)

            print(len(restaurant_cards))

        item_df=pd.DataFrame.from_dict(restaurant_list)
        item_df.to_excel("Restaurant Data.xlsx")

if __name__=="__main__":
    main()