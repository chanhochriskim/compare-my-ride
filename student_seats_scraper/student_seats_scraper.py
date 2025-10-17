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
script_dir = os.path.dirname(os.path.realpath(__file__))
driver_path = os.path.join(script_dir, 'chromedriver-win64', 'chromedriver.exe')
CHROME_DRIVER_PATH = driver_path

import re
from pydantic import BaseModel
from datetime import date
from typing import Optional
import json

# data model for scraped ticket data
class TicketStats(BaseModel):
    count: int
    min_price: Optional[float] = None
    avg_price: Optional[float] = None

class GameEvent(BaseModel):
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

    driver = webdriver.Chrome(service=service)
    driver.maximize_window()

    # start scraping
    try:
        # TODO Proxy / cycle
        # HACK Wait for load (dynamic, might need to adjust later)
        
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

    # chrome driver setup (using new selenium function)
    service = Service()

    options = Options()
    options.add_experimental_option("excludeSwitches", ["enable-automation"])
    options.add_experimental_option('useAutomationExtension', False)

    options.add_argument("--no-sandbox") # Bypass OS security model
    options.add_argument("--disable-dev-shm-usage") 
    options.add_argument("--disable-gpu") 
    options.add_argument("--start-maximized") #maximize window
    options.add_argument("--disable-extensions") #ad blocker
    options.add_argument("--remote-debugging-port=9222") 

    driver = webdriver.Chrome(service=service, options=options)

    # script to hide the "webdriver" flag from the browser
    driver.execute_cdp_cmd("Page.addScriptToEvaluateOnNewDocument", {
        "source": "Object.defineProperty(navigator, 'webdriver', {get: () => undefined})"
    })

    driver.maximize_window()


    try:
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
                            print(f"  - Found Date: {game_date}")
                        else:
                            print("  - Date span not found.")
                    else:
                        print("  - Date container not found.")
                else:
                    print("  - Date header not found.")

                # --- Scrape Opponent ---
                event_label_span = soup.find('span', string='Event')
                if event_label_span:
                    event_value_span = event_label_span.find_next_sibling('span')
                    if event_value_span:
                        full_event_text = event_value_span.text.strip()
                        if " vs. " in full_event_text:
                            try:
                                opponent = full_event_text.split(" vs. ")[1]
                                print(f"  - Found Opponent: {opponent}")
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
                            print(f"  - Found Location: {location}")
                        else:
                            print("  - Location span (class='mx-1') not found.")
                    else:
                        print("  - Location container div not found after header.")
                else:
                    print("  - 'Location' header not found.")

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
                        print(f"  - Found Viewers: {viewers}")
                    except (ValueError, IndexError):
                        print(f"  - Found the text, but couldn't parse the number: '{full_text}'")
                else:
                    print("  - Viewer count span not found.")

                # --- Scrape Price Trends ---
                
                # ticker-view helper function
                # converts ticker-view div to float
                def _extract_ticker_value(element):
                    if not element:
                        return None
                        
                    ticker_view = element.find('div', class_='ticker-view')
                    if not ticker_view:
                        return None

                    # find placeholder spans
                    digits = [span.text for span in ticker_view.find_all('span', class_='number-placeholder')]
                    
                    if not digits:
                        return None

                    # joinnumber string and convert to float
                    try:
                        return float("".join(digits))
                    except (ValueError, TypeError):
                        return None

                price_trends_header = soup.find('h3', string='Price trends')
                if price_trends_header:
                    price_trends_container = price_trends_header.find_parent('div', class_='card-element')

                    if price_trends_container:
                        # scrape listed tickets
                        listed_header = price_trends_container.find('h4', string='Tickets listed')
                        if listed_header:
                            # count is in the same container as the header (why they did this)
                            listed_count = _extract_ticker_value(listed_header.parent)
                            print(f"  - Found Listed Tickets Count: {listed_count}")

                            listed_prices_container = listed_header.parent.find_next_sibling('div', class_='price-trends')
                            if listed_prices_container:
                                min_label = listed_prices_container.find('span', string='Minimum')
                                avg_label = listed_prices_container.find('span', string='Average')
                                max_label = listed_prices_container.find('span', string='Maximum')

                                listed_min_price = _extract_ticker_value(min_label.parent) if min_label else None
                                listed_avg_price = _extract_ticker_value(avg_label.parent) if avg_label else None
                                listed_max_price = _extract_ticker_value(max_label.parent) if max_label else None

                                print(f"  - Listed Min Price: ${listed_min_price}")
                                print(f"  - Listed Avg Price: ${listed_avg_price}")
                                print(f"  - Listed Max Price: ${listed_max_price}")
                            else:
                                print("  - Could not find the container for listed ticket prices.")
                        else:
                            print("  - 'Tickets listed' header not found.")


                        # scrape sold tickets
                        sold_header = price_trends_container.find('h4', string='Tickets sold')
                        if sold_header:
                            # count is in the same container as the header (weird)
                            sold_count = _extract_ticker_value(sold_header.parent)
                            print(f"  - Found Sold Tickets Count: {sold_count}")

                            sold_prices_container = sold_header.parent.find_next_sibling('div', class_='price-trends')
                            if sold_prices_container:
                                min_label = sold_prices_container.find('span', string='Minimum')
                                avg_label = sold_prices_container.find('span', string='Average')
                                max_label = sold_prices_container.find('span', string='Maximum')

                                sold_min_price = _extract_ticker_value(min_label.parent) if min_label else None
                                sold_avg_price = _extract_ticker_value(avg_label.parent) if avg_label else None
                                sold_max_price = _extract_ticker_value(max_label.parent) if max_label else None

                                print(f"  - Sold Min Price: ${sold_min_price}")
                                print(f"  - Sold Avg Price: ${sold_avg_price}")
                                print(f"  - Sold Max Price: ${sold_max_price}")
                            else:
                                print("  - Could not find the container for sold ticket prices.")
                        else:
                            print("  - 'Tickets sold' header not found.")
                    else:
                        print("  - Could not find the main price trends container div.")
                else:
                    print("  - 'Price trends' header not found.")


                time.sleep(1) # HACK wait little bit to avoid excessive requests

                # validate & structure data (pydantic) -> json dump -> db insert
                try:
                    event_data = {
                        "game_type": "Football",
                        "opponent": "Notre Dame",
                        "location": "Ross-Ade Stadium",
                        "event_date": "2025-10-25",
                        "tickets_on_sale": 150,
                        "tickets_sold": 45,
                        "viewers": 78,
                        "listed_tickets": {
                            "count": 35,
                            "min_price": 85.50,
                            "avg_price": 112.75
                        },
                        "sold_tickets": {
                            "count": 12,
                            "min_price": 90.00,
                            "avg_price": 105.20
                        },
                        "scrape_timestamp": "2025-10-11T22:08:00Z"
                    }

                    # Pydantic validating
                    game = GameEvent(**event_data)

                    # convert to JSON
                    clean_data = game.model_dump(mode='json')

                    json_string = json.dumps(clean_data, indent=2)

                    return json_string
                    # TODO insert to db
                except Exception as e:
                    print(f"Data validation failed! Error: {e}")

    except Exception as e:
        print(f"An error occurred during game page scraping: {e}")
    finally:
        print("\nClosing browser for game data scraping.")
        driver.quit()
