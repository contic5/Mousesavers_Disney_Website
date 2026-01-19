import os
from bs4 import BeautifulSoup
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.wait import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.chrome.service import Service
from webdriver_manager.chrome import ChromeDriverManager
import time
import pickle
import pandas as pd
import sys
from collections import defaultdict

dirname, scriptname = os.path.split(os.path.abspath(__file__))
THIS_DIRECTORY = f'{dirname}{os.sep}'
HEADLESS = False
DRIVER = None

cookies_loaded=False

def blank():
    return []

def load_page(url):
    '''Load the specified page with an automated browser'''
    global cookies_loaded
    global DRIVER
    if DRIVER is None:
        options = webdriver.ChromeOptions()
        options.add_experimental_option('excludeSwitches', ['enable-automation'])
        options.add_experimental_option('excludeSwitches', ['enable-logging'])
        options.add_experimental_option('useAutomationExtension', False)
        options.add_argument("--disable-search-engine-choice-screen")

        print("Installing")

        #service=Service(ChromeDriverManager().install())
        print("Installed")

        DRIVER = webdriver.Chrome(options=options)
        print("Done")

    DRIVER.get(url)

    if not cookies_loaded:
        cookies_loaded=True
        #Load login cookies
        #load_cookies()

def get_page_content(url):
    print("Getting page information")

    load_page(url)
    soup = BeautifulSoup(DRIVER.page_source, 'html.parser')

    login_element=DRIVER.find_element(By.CLASS_NAME,"button focus")
    login_element.click()

    date_dictionary=defaultdict(blank)
    month_divs=soup.find_all("div",class_="weekdaysAndMonth")
    for month_div in month_divs:
        date_items=month_div.find_all("wdat-date")
        for date_item in date_items:
            print(date_item["date"])
    print(date_dictionary)

def login():
    username=input("Enter Username: ")
    password=input("Enter Password: ")
    go_to_page('https://www.sageweb.com/')
    username_element=DRIVER.find_element(By.ID,"LoginID")
    password_element=DRIVER.find_element(By.NAME,"Password")
    username_element.send_keys(username)
    time.sleep(0.5)
    password_element.send_keys(password)
    time.sleep(0.5)
    login_element=DRIVER.find_element(By.CLASS_NAME,"submit")
    login_element.click()
    is_item_page=True
    time.sleep(1)
    save_cookies()
    
def save_cookies():
    pickle.dump(DRIVER.get_cookies(), open("cookies.pkl", "wb"))
    print("Cookies saved")

def load_cookies():
    #Load login cookies
    if os.path.isfile("cookies.pkl"):
        cookies = pickle.load(open("cookies.pkl", "rb"))
        for cookie in cookies:
            DRIVER.add_cookie(cookie)

def main():
    #login()
    get_page_content('https://disneyworld.disney.go.com/admission/tickets/theme-parks/')
    print("Information Gathering Completed")

if __name__ == '__main__':
    main()