import psycopg2
from psycopg2.extras import RealDictCursor

def get_db_connection():
    class DummyCursor:
        def execute(self, query, params):
            self.data = [
                {"username": "Ben"},
                {"username": "Minh"},
                {"username": "Thomas"},
            ]
        def fetchall(self):
            return self.data
        def close(self): pass

    class DummyConnection:
        def cursor(self):
            return DummyCursor()
        def close(self): pass

    return DummyConnection()
