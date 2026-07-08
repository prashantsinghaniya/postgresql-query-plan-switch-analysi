import psycopg2
import sys

# ------------------------------------------------------------
# Database Connection
# ------------------------------------------------------------

def connect_to_db():
    """
    Establish connection to PostgreSQL database.
    """
    try:
        
        conn = psycopg2.connect(
            host="localhost",
            database="tpch_db",
            user="postgres",
            password="postgres" # Update password if needed
        )
        return conn
    except Exception as e:
        print(f"Error connecting to database: {e}")
        sys.exit(1)

# ------------------------------------------------------------
# TASKS 
# ------------------------------------------------------------

def get_total_rows(cursor):
    """
    TODO:
    Write a query to return total number of rows in lineitem table.
    """
    cursor.execute("SELECT COUNT(*) FROM lineitem;")
    return cursor.fetchone()[0]


def get_quantity_for_selectivity(cursor, col_name, selectivity, total_rows, query_count):
    """
    TODO:
    Given a selectivity value (0–1), compute and return an l_quantity
    constant such that l_quantity <= constant achieves that selectivity.
    """
    cursor.execute(f"SELECT min({col_name}), max({col_name}) FROM lineitem;")
    res = cursor.fetchone()
    minimum_value, maximum_value = float(res[0]), float(res[1])
    query_count += 1

    low = minimum_value
    high = maximum_value
    query_parameter= high
    req_row = selectivity * total_rows
    #tolerence of 1% of total rows
    tol_row = 0.01*total_rows

    # binary search to find the quantity parameter
    for i in range(100):

        #if data is uniformly distributed query count can be reduced
        if(i == 0 and high != low):
            mid = low + (high - low) * selectivity 
        else:   
            mid = (low + high) / 2 

        mid = round(float(mid), 2) # round to 2 decimal places

        cursor.execute(f"SELECT count(*) FROM lineitem WHERE {col_name} <= %s;", (mid,))
        query_count += 1
        count = cursor.fetchone()[0]
        if( count >= (req_row - tol_row) and count <= (req_row + tol_row)):
            query_parameter = mid
            break

        if low >= high:
            break
        
        if count < req_row:
            low = mid + 0.01
        else:
            query_parameter = mid
            high = mid - 0.01
        
    return query_parameter, query_count



def verify_selectivity(cursor, col_name, query_parameter, total_rows, query_count):
    """
    TODO:
    Verify the actual selectivity achieved by the computed threshold.
    """
    cursor.execute(f"SELECT COUNT(*) FROM lineitem WHERE {col_name} <= %s;", (query_parameter,))
    actual_selectivity = cursor.fetchone()[0] / total_rows
    query_count += 1
    return actual_selectivity, query_count


def main():
    """
    TODO:
    1. Connect to the database
    2. Read selectivity from user
    3. Call required functions
    4. Display results
    """
    if len(sys.argv) != 3:
        print("Usage: python3 task2A.py <Column name> <Target selectivity>")
        sys.exit(1)
    
    
    col_name = sys.argv[1]
    selectivity = float(sys.argv[2])
    if selectivity < 0.0 or selectivity > 1.0:
        print("selectivity must be between 0 and 1")
        sys.exit(1)


    conn = connect_to_db()
    cursor = conn.cursor()
    total_rows = get_total_rows(cursor)
    query_count = 1 # query count 1 for getting total number of rows
    query_parameter, query_count = get_quantity_for_selectivity(cursor, col_name, selectivity, total_rows, query_count)
    actual_selectivity, query_count = verify_selectivity(cursor, col_name, query_parameter, total_rows, query_count)

    print(f"QUERY_PARAMETER: {query_parameter}")
    print(f"QUERIES_EXECUTED: {query_count}")
    print(f"ACTUAL_SELECTIVITY: {actual_selectivity:.4f}")
    
    cursor.close()
    conn.close()


if __name__ == "__main__":
    main()