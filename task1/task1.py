import json

def extract_physical_operator_data(node):
    """
    Extract the physical operator data from a PostgreSQL compile-time query execution plan.
    It recursively filters out cost, cardinality estimates, and parameters, keeping only 
    the structural properties defining the physical operators.

    Args:
        node: A PostgreSQL compile-time query execution plan (list or dict)

    Returns:
        The physical operator data structure as a simplified dictionary/list
    """
    if isinstance(node, list):
        return [extract_physical_operator_data(item) for item in node]
    
    if isinstance(node, dict):
        # The root of the plan is often under the "Plan" key
        if "Plan" in node and "Node Type" not in node:
            return extract_physical_operator_data(node["Plan"])
        
        # Dictionary to store the filtered structural properties of the current node
        data = {}
        
        # Keys that determine the actual physical operator structure and targets
        structural_keys = [
            "Node Type", 
            "Join Type", 
            "Relation Name", 
            "Index Name", 
            "Strategy",
            "Sort Key",
            "Group Key"
        ]
        
        for key in structural_keys:
            if key in node:
                data[key] = node[key]
                
        # Recursively process child plans (sub-datas)
        if "Plans" in node:
            data["Plans"] = [extract_physical_operator_data(child) for child in node["Plans"]]
            
        return data

    return node


def compare_plans(plan1, plan2):
    """
    Compare two PostgreSQL query execution plans for structural equivalence.

    Args:
        plan1: A PostgreSQL compile-time query execution plan
        plan2: A PostgreSQL compile-time query execution plan

    Returns:
        True if plans are structurally identical, False otherwise
    """
    data1 = extract_physical_operator_data(plan1)
    data2 = extract_physical_operator_data(plan2)

    return data1 == data2


if __name__ == "__main__":
    try:
        with open("plan1.json", "r") as f:
            plan1 = json.load(f)
        with open("plan2.json", "r") as f:
            plan2 = json.load(f)

        if compare_plans(plan1, plan2):
            print("YES: Both plans are structurally identical")
        else:
            print("NO: Plans are structurally different")
            
    except FileNotFoundError as e:
        print(f"Error: {e}. Please ensure both plan1.json and plan2.json exist in the same directory.")