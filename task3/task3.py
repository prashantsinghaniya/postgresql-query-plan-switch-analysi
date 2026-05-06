import psycopg2
import sys
import json

def connect_to_db():
    try:
        conn = psycopg2.connect(
            host="localhost",
            database="tpch_db",
            user="postgres",
            password="postgres"
        )
        return conn
    except Exception as e:
        print(f"Error connecting to database: {e}")
        sys.exit(1)

query1 = """
SELECT
SUM(l_quantity),
SUM(l_extendedprice),
SUM(l_extendedprice * (1 - l_discount)),
SUM(l_extendedprice * (1 - l_discount) * (1 + l_tax)),
AVG(l_quantity),
AVG(l_extendedprice),
AVG(l_discount),
COUNT(*)
FROM lineitem
WHERE l_shipdate <= [DATE];
"""

query2 = """
SELECT
o_orderpriority,
count(*) AS order_count
FROM orders
WHERE
o_orderdate >= DATE '1992-01-01'
AND o_orderdate < DATE [DATE]
AND EXISTS (
SELECT 1
FROM lineitem
WHERE l_orderkey = o_orderkey
AND l_commitdate < l_receiptdate
)
GROUP BY o_orderpriority;
"""

query3 = """
SELECT
l.l_orderkey,
l.l_extendedprice * (1 - l.l_discount) AS revenue,
o.o_orderdate,
o.o_shippriority
FROM
customer c
JOIN orders o ON c.c_custkey = o.o_custkey
JOIN lineitem l ON l.l_orderkey = o.o_orderkey
WHERE
c.c_mktsegment = 'BUILDING'
AND o.o_orderdate < DATE [DATE]
AND l.l_shipdate > DATE [DATE];
"""

def get_runtime(cursor, query, datep, hint=""):
    
    correctquery = query.replace("[DATE]", f"'{datep}'")
    correctquery = f"EXPLAIN (ANALYZE, FORMAT JSON) {correctquery}"
    if hint:
        correctquery = f"{hint} {correctquery}"
    result = cursor.execute(correctquery)
    plan = cursor.fetchone()[0]
    print(f"{correctquery}")
    return plan, plan[0]["Execution Time"]

def main():
    conn = connect_to_db()
    cursor = conn.cursor()

    j1 = "planpiqi.json"
    j2 = "planpjqj.json"
    j3 = "planpiqj.json"
    j4 = "planpjqi.json"

    # need to change the date  hint json file for plan output and execution time and query 
    date="1998-01-18"
    # hint = " /*+ BitmapScan(orders idx orders orderdate) */"
    hint = """
    /*+
    HashJoin(orders lineitem)
    SeqScan(orders)
    SeqScan(lineitem)
    Parallel(orders 2 hard)
    Parallel(lineitem 2 hard)
    Set(enable_sort off)
    */
    """
    currentjsonfile = j4
    currentquery = query2
    cursor.execute("SET enable_sort = off;")
    plan, time = get_runtime(cursor, currentquery, date, hint)
    with open (currentjsonfile, "w") as f:
        json.dump(plan, f, indent = 2)
    # print(f"Query 1 Execution Time: {time} ms")
    cursor.execute("SET enable_sort = on;")
    
    cursor.close()
    conn.close()

if __name__ == "__main__":
    main()