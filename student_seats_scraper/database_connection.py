import psycopg2
import os


def connect_to_db():
    """
    Establishes a connection to the PostgreSQL database.
    Returns the connection object if successful, otherwise exits the program.
    """
    DB_HOST = "localhost"
    DB_NAME = "robert"
    DB_USER = "robert"
    DB_PASS = "default"
    DB_PORT = "5433"

    # connection
    try:
        conn = psycopg2.connect(
            host=DB_HOST,
            database=DB_NAME,
            user=DB_USER,
            password=DB_PASS,
            #port=DB_PORT
        )
        print("Connection to PostgreSQL DB successful")
    except psycopg2.OperationalError as e:
        print(f"Could not connect to the database: {e}")
        exit()

    # Test the connection

    print("PostgreSQL database version:")
    cur = conn.cursor()
    cur.execute("SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';")
    
    records = cur.fetchall()

    print("\nTables found in 'public' schema:")
    for row in records:
        
        print(row[0])

    # close connection
    cur.close()
    conn.close()
    print("\nConnection closed.")
