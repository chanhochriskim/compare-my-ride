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

from pydantic import BaseModel
from datetime import date
from typing import Optional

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

                # --- Scrape the Date ---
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

                time.sleep(1) # HACK wait little bit to avoid excessive requests

    except Exception as e:
        print(f"An error occurred during game page scraping: {e}")
    finally:
        print("\nClosing browser for game data scraping.")
        driver.quit()
