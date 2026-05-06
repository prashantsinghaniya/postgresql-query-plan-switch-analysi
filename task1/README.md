# Task 1: PostgreSQL Query Plan Comparator

## Overview
This script provides a robust mechanism to determine if two PostgreSQL query execution plans are structurally identical. It reads raw `EXPLAIN (FORMAT JSON)` outputs from `.json` files and compares the underlying physical operator trees.

## Prerequisites & Project Structure
* **Python 3.x**
* **PostgreSQL** database loaded with the TPC-H schema and dataset.
* **`psycopg2`** adapter installed (`pip install psycopg2-binary`).


## The Problem: Volatile Cost Estimates
When PostgreSQL generates an execution plan, the resulting JSON contains two distinct types of information:
1. **Physical Execution Strategy:** The actual operators used (e.g., `Hash Join`, `Index Scan`).
2. **Optimizer Estimates:** Statistical projections (e.g., `Startup Cost`, `Total Cost`, `Plan Rows`, `Plan Width`).

Because optimizer estimates fluctuate based on table statistics, parameter values, and system state, two query plans that use the exact same physical execution strategy will almost always have different `Total Cost` and `Plan Rows` values. Therefore, performing a direct, recursive comparison of the raw JSON files will result in false negatives.

## The Solution: Extracting the Physical Operator Tree
To solve this, the script uses the `extract_physical_operator_tree` function. This function acts as a strict structural filter with two main responsibilities:

### 1. Navigating the PostgreSQL JSON Wrapper
When PostgreSQL exports a plan to JSON, it encapsulates the actual tree inside a top-level array and a root `"Plan"` dictionary (e.g., `[{"Plan": {...}}]`). The script safely drills down through these wrappers using type-checking (`isinstance(node, list)`) and key-checking (`if "Plan" in node`) to locate the true root of the operator tree.

### 2. Filtering by Structural Keys
As the function recursively traverses the tree, it throws away all volatile mathematical estimates and retains only the keys that define the physical execution strategy. 

The following keys are extracted to guarantee structural equivalence:
* **`Node Type`**: The most critical key. Identifies the primary physical operator (e.g., `Seq Scan`, `Nested Loop`, `Aggregate`).
* **`Join Type`**: Differentiates how logical joins are physically executed (e.g., `Inner`, `Semi`, `Anti`).
* **`Strategy`**: Catches shifts in execution methods, such as switching between `Hashed` and `Sorted` aggregation.
* **`Relation Name`**: Ensures the query is scanning the correct target table or partition.
* **`Index Name`**: Detects when the optimizer switches from a sequential scan to an index scan, or swaps between different indexes.
* **`Sort Key`**: Identifies the exact columns used for sorting operations, catching when explicit sorts are added or removed.
* **`Group Key`**: Ensures that the physical grouping mechanism remains structurally identical.

*(Note: Keys like `CTE Name` or `Subplan Name` can be added to this list if the queries being analyzed utilize Common Table Expressions or complex uncorrelated subqueries).*

## Comparison Logic
Once both raw JSON files have been stripped down to their pure structural dictionaries, the `compare_plans` function utilizes Python's native deep dictionary comparison (`tree1 == tree2`). Because the dictionaries now only contain deterministic structural keys, this natively checks for complete structural and value equivalence across the entire physical operator tree.


## Running the Porgram
make sure to keep the two json files, plan1 and plan2 in the same dir as task1.py
```python
python3 task1.py plan1.json plan2.json

```