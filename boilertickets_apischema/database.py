import psycopg2
from psycopg2.extras import RealDictCursor

def get_db_connection():
    """
    Creates and returns a PostgreSQL database connection.
    """
    conn = psycopg2.connect(
        host="localhost",
        database="boilertickets_db",
        user="chriskim", # replace with your PostgreSQL username (currently just testing for now)
        password="",  # leave empty if you don’t use a password
        cursor_factory=RealDictCursor
    )

    return conn
