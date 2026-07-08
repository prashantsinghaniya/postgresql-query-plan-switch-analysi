import sys
import os
import matplotlib.pyplot as plt
import json

# ------------------------------------------------------------
# 1. for importing task2A from partA
# ------------------------------------------------------------

current_dir = os.path.dirname(os.path.abspath(__file__))
parent_dir = os.path.dirname(current_dir) # The 'task2' folder
partA_path = os.path.join(parent_dir, 'partA')
sys.path.append(partA_path)

try:
    import task2A
except ImportError:
    print("Error: Could not import task2A. Make sure task2A.py exists in ../partA/")
    sys.exit(1)

OUTPUT_DIR = "query_plans"

def save_json_plan(filename, data):
    """Helper to save the list of plans to a specific JSON file."""

    if not os.path.exists(OUTPUT_DIR):
        os.makedirs(OUTPUT_DIR)
    filepath = os.path.join(OUTPUT_DIR, filename)
    with open(filepath, 'w') as f:
        json.dump(data, f, indent=2)
    print(f"Saved plans to: {filepath}")

def run_scenario(cursor, scenario_name, query_type,selectivities, total_rows):
    times = [] # To store execution times for each selectivity
    plans = [] # To store the query plans for each selectivity
    actual_selectivities = [] # To store actual selectivities for each selectivity

    print(f"Running Scenario: {scenario_name}...")
    for sel in selectivities:
        parameter, _ = task2A.get_quantity_for_selectivity(cursor, "l_quantity", sel, total_rows, 0)
        if query_type == "SELECT_STAR":
            sql_query = "SELECT * FROM lineitem WHERE l_quantity <= %s"
        elif query_type == "SELECT_C":
            sql_query = "SELECT l_quantity FROM lineitem WHERE l_quantity <= %s"

        # Wrap in EXPLAIN (ANALYZE, FORMAT JSON)
        explain_sql = f"EXPLAIN (ANALYZE, FORMAT JSON) {sql_query}"
        cursor.execute(explain_sql, (parameter,))
        result = cursor.fetchone()
        plan_root = result[0][0]
        # Extract execution time from the plan
        execution_time = plan_root['Execution Time']
        times.append(execution_time)
        actual_selectivities.append(plan_root["Plan"]["Actual Rows"] / total_rows)
        
        # Store the plan for the report
        
        plans.append(plan_root)
    return times, plans, actual_selectivities

def main():

    conn = task2A.connect_to_db()
    conn.autocommit = True # Ensure that index creation is immediately visible
    cursor = conn.cursor()


    total_rows = task2A.get_total_rows(cursor)
    selectivities = [i*(0.02) for i in range(51)] # 0.0, 0.02, 0.04, ..., 1.0

    all_results = {} # To store results for all scenarios

    try:
        # Scenario A: Without any index
        cursor.execute("DROP INDEX IF EXISTS idx_l_quantity;") # Ensure no index exists

        times, plans, actual_selectivities = run_scenario(cursor, "No index", "SELECT_STAR", selectivities, total_rows)
        save_json_plan("without_index.json", plans)
        all_results["No index"] = {
            "times": times,
            "actual_selectivities": actual_selectivities
        } 


        # Scenario B: UNClustered Index on C with 
        cursor.execute("CREATE INDEX idx_l_quantity ON lineitem (l_quantity);")
        times, plans, actual_selectivities = run_scenario(cursor, "unclustered index", "SELECT_STAR", selectivities, total_rows)
        save_json_plan("with_index.json", plans)
        all_results["Unclustered index"] = {
            "times": times,
            "actual_selectivities": actual_selectivities
        }

        # Scenario C:Index + no seq scan  
        cursor.execute("SET enable_seqscan TO off;")
        times, plans, actual_selectivities = run_scenario(cursor, "index (no seq scan)", "SELECT_STAR", selectivities, total_rows)
        save_json_plan("no_seqscan.json", plans)
        all_results["Index (no seq scan)"] = {
            "times": times,
            "actual_selectivities": actual_selectivities
        }
        cursor.execute("SET enable_seqscan TO on;") # Reset to default

        # Scenario E: Covering Index on C
        cursor.execute("VACUUM ANALYZE lineitem;")
        times, plans, actual_selectivities = run_scenario(cursor, "covering index", "SELECT_C", selectivities, total_rows)
        save_json_plan("select_column.json", plans)
        all_results["Covering index"] = {
            "times": times,
            "actual_selectivities": actual_selectivities
        }

        # Scenario D: Clustered Index on C
        print("Creating clustered index...")
        cursor.execute("CLUSTER lineitem USING idx_l_quantity;")
        cursor.execute("ANALYZE lineitem;") # Update statistics after clustering
        times, plans, actual_selectivities = run_scenario(cursor, "clustered index", "SELECT_STAR", selectivities, total_rows)
        save_json_plan("clustered_index.json", plans)
        all_results["Clustered index"] = {
            "times": times,
            "actual_selectivities": actual_selectivities
        }
    
    finally:
        # Clean up: Drop the index and reset settings
        cursor.execute("DROP INDEX IF EXISTS idx_l_quantity;")
        cursor.close()
        conn.close()

        plt.figure(figsize=(12, 8))
        for scenario, data in all_results.items():
            plt.plot(data["actual_selectivities"], data["times"], label=scenario,  marker='o', markersize=5)
        plt.xlabel("Selectivities (0.0 to 1.0)")
        plt.ylabel("Execution Time (ms)")
        plt.title("PostgreSQL Query Performance: Indexing Scenarios")
        plt.legend()
        plt.grid(True)
        plt.savefig("indexing_scenarios.png")
        print("Saved performance graph as indexing_scenarios.png")
        
if __name__ == "__main__":
    main()