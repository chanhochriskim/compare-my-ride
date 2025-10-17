import time
import os
from bs4 import BeautifulSoup
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
#from webdriver_manager.chrome import ChromeDriverManager
#https://googlechromelabs.github.io/chrome-for-testing/#stable
#network proxy blocked webdriver-manager -> need to manually download
#script_dir = os.path.dirname(os.path.realpath(__file__))
#driver_path = os.path.join(script_dir, 'chromedriver-win64', 'chromedriver.exe')
#driver_path = os.path.join(script_dir, 'chromedriver-linux64', 'chromedriver')
CHROME_DRIVER_PATH = "/usr/bin/chromedriver"

#for user data dir (temp profile) -> linux
import tempfile
import shutil

import re
from pydantic import BaseModel
from datetime import date
from typing import Optional
import json
from datetime import datetime

# data model for scraped ticket data
class TicketStats(BaseModel):
    count: int
    min_price: Optional[float] = None
    avg_price: Optional[float] = None

class GameEvent(BaseModel):
    event_url: str
    game_type: str
    opponent: str
    location: str
    event_date: date
    tickets_on_sale: int
    tickets_sold: int
    viewers: int
    listed_tickets: TicketStats
    sold_tickets: TicketStats
    scrape_timestamp: str

# this function scrapes studentseats.com for Purdue sports game links
# output: dictionary {sport: [list of game links]}
def get_target_list():
    """
    web scraping script
    TODO : main function -> move it 2 scraper_main
    TODO : test run on LWSN server
    TODO : log output results
    TODO : format output (json?) -> make separate function 4 db insertion
    """

    target_url = "https://studentseats.com/Purdue"
    base_url = "https://studentseats.com"

    # k : sport tab (interactive)
    # v : div id
    sports_to_scrape = {
        "Football": "tab-Football",
        "Men's Basketball": "tab-Men's Basketball",
        "Women's Basketball": "tab-Women's Basketball",
        "Volleyball": "tab-Volleyball"
    }

    # k 
    scraped_links = {}
    
    # XXX remove print
    print(f"scrape: {target_url}")

    # Setup Selenium WebDriver
    #service = Service(ChromeDriverManager().install())
    service = Service(executable_path=CHROME_DRIVER_PATH)


    options = Options()
    options.add_argument("--headless") 
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--window-size=1920,1080")
    user_data_dir = tempfile.mkdtemp()
    options.add_argument(f"--user-data-dir={user_data_dir}")

    driver = None

    # start scraping
    try:
        # TODO Proxy / cycle
        # HACK Wait for load (dynamic, might need to adjust later)
        driver = webdriver.Chrome(service=service, options=options)
        #driver.maximize_window()

        driver.get(target_url)
        #print("Wait 4 dynamic thingys")
        wait = WebDriverWait(driver, 15)

        # sport tabs loop
        for sport_name, button_id in sports_to_scrape.items():
            print(f"\n=== Scraping {sport_name} ===")
            
            content_id = f"{button_id}-content"

            try:
                print(f"click on tab: {button_id}")
                sport_tab = wait.until(
                    EC.element_to_be_clickable((By.ID, button_id))
                )
                sport_tab.click()

                print(f"wait content to load: {content_id}")
                wait.until(EC.presence_of_element_located((By.ID, content_id)))
                
                # HACK: extra time 4 content 2b loaded
                time.sleep(2)

                # parse
                page_source = driver.page_source
                soup = BeautifulSoup(page_source, 'html.parser')

                content_div = soup.find('div', id=content_id)
                
                if content_div:
                    # find game links (inside div)
                    game_links = content_div.find_all('a', href=lambda href: href and "/Game?forumId=" in href)
                    
                    # hrefs
                    href_list = [base_url + link['href'] for link in game_links]

                    # football
                    if(sport_name == "Football"):
                        href_list = href_list[:-1]  # remove last link (not a game)

                    scraped_links[sport_name] = href_list
                    
                    print(f"{len(href_list)} links for {sport_name}.")
                else:
                    print(f"no div 4 {sport_name}.")
                    scraped_links[sport_name] = []

            except Exception as e:
                print(f"{sport_name}. Critical error: {e}")
                scraped_links[sport_name] = []

    except Exception as e:
        print(f"Unexpected error: {e}")

    finally:
        # cleanup
        print("Closing the browser.")
        driver.quit()
        
        # duplicate, but safer
        if driver:
            print("Closing the browser.")
            driver.quit()
        
        if user_data_dir and os.path.exists(user_data_dir):
            print(f"Removing temporary directory: {user_data_dir}")
            shutil.rmtree(user_data_dir)

    # output results (XXX remove print)
    ''''''
    for sport_name, links in scraped_links.items():
        print(f"\nLinks for {sport_name}:")
        if links:
            for link in links:
                print(link)
        else:
            print("No links found.")

    #print(scraped_links)
    '''
    {'Football': ['https://studentseats.com/Game?forumId=2259', 'https://studentseats.com/Game?forumId=2260', 'https://studentseats.com/Game?forumId=2261', 'https://studentseats.com/Game?forumId=2469'], "Men's Basketball": [], "Women's Basketball": [], 'Volleyball': ['https://studentseats.com/Game?forumId=2479', 'https://studentseats.com/Game?forumId=2480', 'https://studentseats.com/Game?forumId=2481', 'https://studentseats.com/Game?forumId=2482', 'https://studentseats.com/Game?forumId=2483', 'https://studentseats.com/Game?forumId=2484', 'https://studentseats.com/Game?forumId=2485', 'https://studentseats.com/Game?forumId=2486']}
    '''
    return scraped_links
    # return for db insertion

# this function receives the output of get_target_list and scrape individual game links
def scrape_game_data(target_dict):
    """
    Receives a dictionary of game links, visits each one, and scrapes its data.
    """
    if not target_dict:
        print("Critical error: No target links received from get_target_list.")
        return
    
    print("\nSetting up a new browser")

    json_list = []

    # chrome driver setup (using new selenium function)
    service = Service(executable_path=CHROME_DRIVER_PATH)

    options = Options()
    options.add_experimental_option("excludeSwitches", ["enable-automation"])
    options.add_experimental_option('useAutomationExtension', False)

    options.add_argument("--no-sandbox") # Bypass OS security model
    options.add_argument("--disable-dev-shm-usage") 
    options.add_argument("--disable-gpu") 
    options.add_argument("--start-maximized") #maximize window
    options.add_argument("--disable-extensions") #ad blocker
    options.add_argument("--remote-debugging-port=9222") 
    options.add_argument("--headless") 
    options.add_argument("--window-size=1920,1080")
    user_data_dir = tempfile.mkdtemp()
    options.add_argument(f"--user-data-dir={user_data_dir}")


    driver = None

   

    '''
    # script to hide the "webdriver" flag from the browser
    driver.execute_cdp_cmd("Page.addScriptToEvaluateOnNewDocument", {
        "source": "Object.defineProperty(navigator, 'webdriver', {get: () => undefined})"
    })
    '''
    #driver.maximize_window()


    try:
        driver = webdriver.Chrome(service=service, options=options)

        wait = WebDriverWait(driver, 15)
        for sport, links in target_dict.items():
            print(f"\n=== Scraping Games for {sport} ===")
            if not links:
                print("No links found for this sport.")
                continue
            
            for link in links:
                print(f"\nNavigating to: {link}")
                driver.get(link)

                print("Waiting for game details to load...")
                time.sleep(3)
                # Wait for a key element on the game page to load
                #wait.until(EC.presence_of_element_located((By.CLASS_NAME, "game-details")))
                print("did we get here?")

                page_source = driver.page_source
                soup = BeautifulSoup(page_source, 'html.parser')

                # TODO: replace dumb prints with pydantic data model validation & structuring
                
                # --- Scrape Date ---
                date_header = soup.find('h4', string='Date')
                if date_header:
                    date_container = date_header.find_next_sibling('div')
                    if date_container:
                        date_span = date_container.find('span', class_='mx-1')
                        if date_span:
                            game_date = date_span.text.strip()
                            #print(f"  - Found Date: {game_date}")
                        else:
                            print("  - Date span not found.")
                    else:
                        print("  - Date container not found.")
                else:
                    print("  - Date header not found.")
                parsed_datetime_object = datetime.strptime(game_date, '%B %d, %Y')
                final_date_object = parsed_datetime_object.date()

                # --- Scrape Opponent ---
                event_label_span = soup.find('span', string='Event')
                if event_label_span:
                    event_value_span = event_label_span.find_next_sibling('span')
                    if event_value_span:
                        full_event_text = event_value_span.text.strip()
                        if " vs. " in full_event_text:
                            try:
                                opponent = full_event_text.split(" vs. ")[1]
                                #print(f"  - Found Opponent: {opponent}")
                            except IndexError:
                                print("  - Could not split event text to find opponent.")
                        else:
                            print(f"  - Found event text, but not in expected format: {full_event_text}")
                    else:
                        print("  - Found 'Event' label, but couldn't find the value span next to it.")
                else:
                    print("  - 'Event' label span not found.")

                # --- Scrape the Location ---
                location_header = soup.find('h4', string='Location')
                if location_header:
                    location_container = location_header.find_next_sibling('div')
                    if location_container:
                        location_span = location_container.find('span', class_='mx-1')
                        if location_span:
                            location = location_span.text.strip()
                            #print(f"  - Found Location: {location}")
                        else:
                            print("  - Location span (class='mx-1') not found.")
                    else:
                        print("  - Location container div not found after header.")
                else:
                    print("  - 'Location' header not found.")


                # --- Scrape the number of traded tickets ---
                print("Attempting to find traded tickets count...")
                traded_tickets_strong_tag = soup.find('strong', string=re.compile(r' tickets traded for this event!'))

                if traded_tickets_strong_tag:
                    full_text = traded_tickets_strong_tag.text.strip()
                    try:
                        number_str = full_text.split()[0]
                        traded_count = int(number_str)
                        #print(f"  - Found Traded Tickets Count: {traded_count}")
                    except (ValueError, IndexError):
                        print(f"  - Found the text, but couldn't parse the number from: '{full_text}'")
                else:
                    print("  - Traded tickets count element not found.")



                # hate to do this but the site is not consistent
                # use regex to find the span that contains the text pattern i want
                # --- Scrape the number of viewers ---
                viewer_span = soup.find('span', string=re.compile(r' students looking for tickets!'))
                if viewer_span:
                    full_text = viewer_span.text.strip()
                    try:
                        number_str = full_text.split()[0]
                        # string -> integer
                        viewers = int(number_str)
                        #print(f"  - Found Viewers: {viewers}")
                    except (ValueError, IndexError):
                        print(f"  - Found the text, but couldn't parse the number: '{full_text}'")
                else:
                    print("  - Viewer count span not found.")



                # this one will be used later for ML
                '''
                # --- Scrape Individual Ticket Prices ---
                print("Attempting to find the first 'buyTickets' section...")
                first_buy_tickets_div = soup.find('div', id='buyTickets')

                all_prices = []

                if first_buy_tickets_div:
                    print("  - Found 'buyTickets'. Looking for 'ticketsForSale' inside...")
                    first_tickets_for_sale_div = first_buy_tickets_div.find('div', id='ticketsForSale')
                    
                    if first_tickets_for_sale_div:
                        print("  - Found 'ticketsForSale'. Scraping for price strings...")
                        
                        price_strings = first_tickets_for_sale_div.find_all(string=re.compile(r"^\$\d+\.\d{2}$"))

                        if price_strings:
                            print(f"    - Found {len(price_strings)} ticket prices.")
                            for price_text in price_strings:
                                try:
                                    clean_price_text = price_text.strip()
                                    price_value = float(clean_price_text.replace('$', ''))
                                    all_prices.append(price_value)
                                    print(f"    - Scraped price: {price_value}")
                                except ValueError:
                                    print(f"    - Could not convert text '{price_text}' to a price.")
                        else:
                            print("    - No text matching the price pattern was found.")
                    else:
                        print("  - 'ticketsForSale' div not found within 'buyTickets'.")
                else:
                    print("  - The primary 'buyTickets' div was not found.")

                print(f"\nFinal list of scraped prices: {all_prices}")
                '''


                # --- Scrape the first one (lowest) 4 demo ---
                print("Attempting to find the first 'buyTickets' section...")
                first_buy_tickets_div = soup.find('div', id='buyTickets')
                first_price_found = None

                if first_buy_tickets_div:
                    print("  - Found 'buyTickets'. Looking for 'ticketsForSale' inside...")
                    first_tickets_for_sale_div = first_buy_tickets_div.find('div', id='ticketsForSale')
                    
                    if first_tickets_for_sale_div:
                        print("  - Found 'ticketsForSale'. Searching for the very first price...")
                        
                        price_text = first_tickets_for_sale_div.find(string=re.compile(r"^\$\d+\.\d{2}$"))

                        if price_text:
                            print("    - Found a price string.")
                            try:
                                clean_price_text = price_text.strip()
                                price_value = float(clean_price_text.replace('$', ''))
                                first_price_found = price_value # Store single value
                                print(f"    - Scraped first price: {first_price_found}")
                            except ValueError:
                                print(f"    - Could not convert text '{price_text}' to a price.")
                        else:
                            print("    - No text matching the price pattern was found.")
                    else:
                        print("  - 'ticketsForSale' div not found within 'buyTickets'.")
                else:
                    print("  - The primary 'buyTickets' div was not found.")

                print(f"\nFinal result for demo (first price only): {first_price_found}")
                


                
                time.sleep(1) # HACK wait little bit to avoid excessive requests

                # validate & structure data (pydantic) -> json dump -> db insert
                try:
                    event_data = {
                        "event_url": link,
                        "game_type": sport,
                        "opponent": opponent,
                        "location": location, # 40.4344° N, 86.9184° W
                        "event_date": final_date_object,
                        "tickets_on_sale": 50,
                        "tickets_sold": traded_count,
                        "viewers": viewers,
                        "listed_tickets": {
                            "count": 35,
                            "min_price": first_price_found,
                            "avg_price": 112.75
                        },
                        "sold_tickets": {
                            "count": 12,
                            "min_price": 90.00,
                            "avg_price": 105.20
                        },
                        "scrape_timestamp": time.strftime("%Y-%m-%d %H:%M:%S")
                    }

                    # Pydantic validating
                    game = GameEvent(**event_data)

                    # convert to JSON
                    clean_data = game.model_dump(mode='json')

                    json_string = json.dumps(clean_data, indent=2)
                    json_list.append(json_string)
                except Exception as e:
                    print(f"Data validation failed! Error: {e}")

        return json_list
    
    except Exception as e:
        print(f"An error occurred during game page scraping: {e}")
    finally:
        print("\nClosing browser for game data scraping.")
        driver.quit()
        if driver:
            print("Closing the browser.")
            driver.quit()
        
        if user_data_dir and os.path.exists(user_data_dir):
            print(f"Removing temporary directory: {user_data_dir}")
            shutil.rmtree(user_data_dir)
