import mysql.connector

try:
    conn = mysql.connector.connect(
        host="localhost",
        user="root",
        password="Akhil@1805",
        database="payroll_system"
    )
    if conn.is_connected():
        print("✅ Connection successful!")
except mysql.connector.Error as err:
    print("❌ Connection failed:", err)
