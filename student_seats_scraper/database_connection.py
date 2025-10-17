import psycopg2
import sys
import json
from datetime import datetime

def insert_event_from_json(event_data_json, database_name):
    # DB connection parameters
    DB_HOST = "localhost"
    DB_NAME = database_name
    DB_USER = "robert"
    DB_PASS = "default"
    DB_PORT = "5432"


    conn = None
    cur = None
    # connection
    try:
        conn = psycopg2.connect(
            host=DB_HOST,
            database=DB_NAME,
            user=DB_USER,
            password=DB_PASS,
            port=DB_PORT
        )
        print("Connection to PostgreSQL DB successful")

        # create cursor
        cur = conn.cursor()

        event_name = f"Purdue vs {event_data_json['opponent']}"
        description = f"Purdue {event_data_json['game_type']} game against {event_data_json['opponent']} in {event_data_json['location']}."
        
        event_date = datetime.strptime(event_data_json['event_date'], '%Y-%m-%d').date()
        latitude = 40.43
        longitude = -86.92
        event_urls = [event_data_json['event_url']] # psycopg2 converting list to SQL array
        host_id = "89bc7d55-2654-4bee-907b-e58242ff9429" # The scraper's user_id (fixed)
        organizer_id = "89bc7d55-2654-4bee-907b-e58242ff9429" # 4 official events
        is_private = False
        internal_ticket_count = event_data_json.get('tickets_on_sale')

        internal_offerings = json.dumps(event_data_json)
        minimum_price = event_data_json.get('listed_tickets', {}).get('min_price')

        sql_insert_query = """
        INSERT INTO events (
            event_name, description, event_date, latitude, longitude,
            event_urls, host_id, organizer_id, isPrivate,
            internal_ticket_count, internal_offerings, minimum_price
        )
        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        RETURNING event_id;
        """

        data_to_insert = (
            event_name, description, event_date, latitude, longitude,
            event_urls, host_id, organizer_id, is_private,
            internal_ticket_count, internal_offerings, minimum_price
        )

        print(f"Inserting event: {event_name}...")
        cur.execute(sql_insert_query, data_to_insert)

        event_id = cur.fetchone()[0]
        conn.commit()
        print(f"Event inserted successfully: Event ID = {event_id}")

    except (Exception, psycopg2.Error) as error:
        print(f"Error while connecting to or working with PostgreSQL: {error}")
        if conn:
            conn.rollback()
        sys.exit("Exiting due to error.")

    finally:
        # Close the cursor and connection
        if cur:
            cur.close()
        if conn:
            conn.close()
            print("PostgreSQL connection is closed.")
