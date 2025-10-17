from student_seats_scraper import get_target_list as ss_links
from student_seats_scraper import scrape_game_data as ss_data
from database_connection import connect_to_db as connect_db

def main():
    """
    Entry point for the student seats scraper.
    """
    print("connection testing")
    connect_db()
    print("DB connected")
    
    #a = ss_data(ss_links())
    #a = {'Football': ['https://studentseats.com/Game?forumId=2259', 'https://studentseats.com/Game?forumId=2260', 'https://studentseats.com/Game?forumId=2261'], "Men's Basketball": [], "Women's Basketball": [], 'Volleyball': ['https://studentseats.com/Game?forumId=2479', 'https://studentseats.com/Game?forumId=2480', 'https://studentseats.com/Game?forumId=2481', 'https://studentseats.com/Game?forumId=2482', 'https://studentseats.com/Game?forumId=2483', 'https://studentseats.com/Game?forumId=2484', 'https://studentseats.com/Game?forumId=2485', 'https://studentseats.com/Game?forumId=2486']}
    
    
    
    #a = {'Football': ['https://studentseats.com/Game?forumId=2259']}
    #b = ss_data(a)

    #print(b)
    






if __name__ == "__main__":
    main()