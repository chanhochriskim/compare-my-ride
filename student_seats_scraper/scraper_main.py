from student_seats_scraper import get_target_list as ss_links
from student_seats_scraper import scrape_game_data as ss_data
from database_connection import insert_event_from_json as insert_event

def main():
    """
    Entry point for the student seats scraper.
    """

    testing = False
    target = "robert" if testing else target = "production"
    #football testing
    #game_data = {'Football': ['https://studentseats.com/Game?forumId=2259', 'https://studentseats.com/Game?forumId=2260', 'https://studentseats.com/Game?forumId=2261'], "Men's Basketball": [], "Women's Basketball": [], 'Volleyball': []}

    #volleyball testing (null cases)
    #game_data = {'Football': ['https://studentseats.com/Game?forumId=2259', 'https://studentseats.com/Game?forumId=2260', 'https://studentseats.com/Game?forumId=2261'], "Men's Basketball": [], "Women's Basketball": [], 'Volleyball': ['https://studentseats.com/Game?forumId=2479', 'https://studentseats.com/Game?forumId=2480', 'https://studentseats.com/Game?forumId=2481', 'https://studentseats.com/Game?forumId=2482', 'https://studentseats.com/Game?forumId=2483', 'https://studentseats.com/Game?forumId=2484', 'https://studentseats.com/Game?forumId=2485', 'https://studentseats.com/Game?forumId=2486']}
    #game_data = ss_data(game_data)

    # this is real one
    # game data scrapped in json format (list of json strings)
    game_data = ss_data(ss_links())

    for game in game_data:
        print("Inserting to DB...")
        if game: # null pointer check
            insert_event(eval(game), target) # HACK convert json string back to dict

    






if __name__ == "__main__":
    main()