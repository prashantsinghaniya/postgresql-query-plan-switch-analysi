import sys
import os 
import psycopg2 #type:ignore
from datetime import timedelta
import json

current_dir = os.path.dirname(os.path.abspath(__file__))
task1_dir = os.path.join(current_dir, '../task1')
sys.path.append(task1_dir)

from task1 import compare_plans, extract_physical_operator_tree

DB_CONFIG = {
    "dbname": "tpch_db",      
    "user": "postgres",    
    "password": "123",
    "host": "localhost",
    "port": "5432"
}

QUERIES = {
    "Query 1": """
        SELECT
        SUM(l_quantity), SUM(l_extendedprice),
        SUM(l_extendedprice * (1 - l_discount)),
        SUM(l_extendedprice * (1 - l_discount) * (1 + l_tax)),
        AVG(l_quantity), AVG(l_extendedprice), AVG(l_discount), COUNT(*)
        FROM lineitem
        WHERE l_shipdate <= '[DATE]';
    """,
    "Query 2": """
        SELECT o_orderpriority, count(*) AS order_count
        FROM orders
        WHERE o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '[DATE]'
        AND EXISTS (
            SELECT 1 FROM lineitem
            WHERE l_orderkey = o_orderkey AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;
    """,
    "Query 3": """
        SELECT l.l_orderkey, l.l_extendedprice * (1 - l.l_discount) AS revenue,
        o.o_orderdate, o.o_shippriority
        FROM customer c
        JOIN orders o ON c.c_custkey = o.o_custkey
        JOIN lineitem l ON l.l_orderkey = o.o_orderkey
        WHERE c.c_mktsegment = 'BUILDING'
        AND o.o_orderdate < DATE '[DATE]'
        AND l.l_shipdate > DATE '[DATE]';
    """
}

def get_date_range(cursor, query_name):
    """Dynamically find the valid date range based on the dataset."""
    if query_name == "Query 1":
        cursor.execute("SELECT MIN(l_shipdate), MAX(l_shipdate) FROM lineitem;")
    elif query_name == "Query 2":
        cursor.execute("SELECT MIN(o_orderdate), MAX(o_orderdate) FROM orders;")
    else:
        cursor.execute("""
            SELECT 
                LEAST((SELECT MIN(o_orderdate) FROM orders), (SELECT MIN(l_shipdate) FROM lineitem)),
                GREATEST((SELECT MAX(o_orderdate) FROM orders), (SELECT MAX(l_shipdate) FROM lineitem))
        """)
    min_date, max_date = cursor.fetchone()
    
    delta = max_date - min_date
    return [min_date + timedelta(days=i) for i in range(delta.days + 1)]

def get_query_plan(cursor, query_template, date_val):
    """Fetches the RAW JSON query plan for a specific date."""
    date_str = date_val.strftime('%Y-%m-%d')
    executable_query = query_template.replace("'[DATE]'", f"'{date_str}'").replace("[DATE]", f"'{date_str}'")
    
    cursor.execute(f"EXPLAIN (FORMAT JSON) {executable_query}")
    raw_plan_json = cursor.fetchone()[0][0]
    return raw_plan_json

def find_plan_switches(cursor, query_template, dates, start_idx, end_idx):
    """
    Divide and Conquer algorithm using the Task 1 Plan Comparator.
    Returns tuples of: (Date1, Date2, Extracted_Tree1, Extracted_Tree2)
    """
    # Base Case: Adjacent dates
    if start_idx + 1 == end_idx:
        plan_start = get_query_plan(cursor, query_template, dates[start_idx])
        plan_end = get_query_plan(cursor, query_template, dates[end_idx])
        
        if not compare_plans(plan_start, plan_end):
            # Extract the clean structures to return them for the changes.txt file
            tree_start = extract_physical_operator_tree(plan_start)
            tree_end = extract_physical_operator_tree(plan_end)
            return [(dates[start_idx].strftime('%Y-%m-%d'), dates[end_idx].strftime('%Y-%m-%d'), tree_start, tree_end)]
        return []

    #Check the boundaries of the current chunk
    plan_start = get_query_plan(cursor, query_template, dates[start_idx])
    plan_end = get_query_plan(cursor, query_template, dates[end_idx])

    if compare_plans(plan_start, plan_end):
        return []

    #If plans differ, split and search both halves
    mid_idx = (start_idx + end_idx) // 2
    left_switches = find_plan_switches(cursor, query_template, dates, start_idx, mid_idx)
    right_switches = find_plan_switches(cursor, query_template, dates, mid_idx, end_idx)
    
    return left_switches + right_switches

def main():
    conn = psycopg2.connect(**DB_CONFIG)
    cursor = conn.cursor()
    
    output_lines = []
    changes_lines = []

    for q_name, q_template in QUERIES.items():
        print(f"Analyzing {q_name}...")
        dates = get_date_range(cursor, q_name)
        switches = find_plan_switches(cursor, q_template, dates, 0, len(dates) - 1)

        output_lines.append(f"{q_name}:")
        changes_lines.append(f"========== {q_name} ==========\n")
        
        if not switches:
            output_lines.append("No Plan Switches detected.")
            changes_lines.append("No Plan Switches detected.\n")
        else:
            for idx, (d1, d2, tree1, tree2) in enumerate(switches, 1):
                output_lines.append(f"Plan Switch {idx}: {d1} and {d2}")
                changes_lines.append(f"--- Plan Switch {idx}: {d1} -> {d2} ---")
                changes_lines.append(f"Plan structure at {d1}:")
                changes_lines.append(json.dumps(tree1, indent=4))
                changes_lines.append(f"\nPlan structure at {d2}:")
                changes_lines.append(json.dumps(tree2, indent=4))
                changes_lines.append("\n" + ("-"*50) + "\n")
                
        output_lines.append("") 

    with open("output.txt", "w") as f:
        f.write("\n".join(output_lines))
        
    with open("changes.txt", "w") as f:
        f.write("\n".join(changes_lines))

    cursor.close()
    conn.close()

if __name__ == "__main__":
    main()