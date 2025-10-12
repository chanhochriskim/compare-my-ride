import time
import os
from bs4 import BeautifulSoup
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
#from webdriver_manager.chrome import ChromeDriverManager
#https://googlechromelabs.github.io/chrome-for-testing/#stable
#network proxy blocked webdriver-manager -> need to manually download
script_dir = os.path.dirname(os.path.realpath(__file__))
driver_path = os.path.join(script_dir, 'chromedriver-win64', 'chromedriver.exe')
CHROME_DRIVER_PATH = driver_path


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
    # target_dict = get_target_list()
    # visit each link in the dictionary and scrape data we need
    if not target_dict:
        print("Critical error: No target links received from get_target_list.")
        return
    
    # new browser instance 4 scraping the individual pages
    print("\nSetting up a new browser")

    #service = Service(ChromeDriverManager().install())
    service = Service(executable_path=CHROME_DRIVER_PATH)

    driver = webdriver.Chrome(service=service)
    driver.maximize_window()

    try:
        # wait 4 dynamic content
        wait = WebDriverWait(driver, 15)
        for sport, links in target_dict.items():
            print(f"\n=== Scraping Games for {sport} ===")
            if not links:
                print("No links found for this sport.")
                continue
            
            for link in links:
                print(f"\nNavigating to: {link}")
                driver.get(link)

                # wait 4 page load
                wait.until(EC.presence_of_element_located((By.CLASS_NAME, "game-details")))
                
                page_source = driver.page_source
                soup = BeautifulSoup(page_source, 'html.parser')

                # scrape data here


                # Example: Find the game title
                # title_element = soup.find('h1', class_='game-title') 
                # if title_element:
                #    print(f"Game: {title_element.text.strip()}")
                
                time.sleep(1) # HACK wait little bit to avoid excessive requests

    except Exception as e:
        print(f"An error occurred during game page scraping: {e}")
    finally:
        print("\nClosing browser for game data scraping.")
        driver.quit()
    