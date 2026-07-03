import psycopg2
from psycopg2.extras import RealDictCursor

DB_CONFIG = {
    "dbname": "sia_laundry",
    "user": "postgres",
    "password": "12345",
    "host": "localhost",
    "port": "5432",
}


def get_connection():
    """Membuka koneksi ke PostgreSQL."""
    return psycopg2.connect(**DB_CONFIG)


def fetch_all(query, params=None):
    """Menjalankan SELECT dan mengembalikan list dict."""
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute(query, params or ())
            return cur.fetchall()
    finally:
        conn.close()


def fetch_one(query, params=None):
    """Menjalankan SELECT dan mengembalikan satu baris dict."""
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute(query, params or ())
            return cur.fetchone()
    finally:
        conn.close()


def execute_query(query, params=None):
    """Menjalankan INSERT/UPDATE/DELETE dan commit."""
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute(query, params or ())
            conn.commit()
    finally:
        conn.close()


def execute_returning(query, params=None):
    """Menjalankan query dengan RETURNING dan commit."""
    conn = get_connection()
    try:
        with conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute(query, params or ())
            row = cur.fetchone()
            conn.commit()
            return row
    finally:
        conn.close()
