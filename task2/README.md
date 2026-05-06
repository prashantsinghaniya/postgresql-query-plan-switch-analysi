# Task 2: Plan Switch Detection

## Overview
This script efficiently identifies plan switches in parameterized PostgreSQL TPC-H queries. Given a date range, the PostgreSQL query optimizer changes its physical execution strategy (e.g., switching from an Index Scan to a Sequential Scan, or altering join algorithms) as the selectivity of the parameter varies. 

This implementation detects the exact boundary dates where these physical execution shifts occur and extracts the isolated structural differences.

## Prerequisites & Project Structure
* **Python 3.x**
* **PostgreSQL** database loaded with the TPC-H schema and dataset.
* **`psycopg2`** adapter installed (`pip install psycopg2-binary`).

## Methodology: Divide and Conquer (Binary Search)
Running an `EXPLAIN` query on every single date in the dataset results in an inefficient O(N) execution time. To optimize this, the script utilizes a binary search algorithm, dropping the complexity to O(log N).

**The Monotonicity Assumption:**
We assume that plan cost monotonicity holds. If the structural query plan at `Date A` is perfectly identical to the plan at `Date B`, the execution strategy is guaranteed to remain constant for all dates between them. 

**Algorithm Flow:**
1. Dynamically query the database to find the absolute minimum and maximum valid dates for each query.
2. Compare the physical query plans at the start and end of the current range.
3. If `Plan(Start) == Plan(End)`, no plan switches exist in that range.
4. If `Plan(Start) != Plan(End)`, a plan switch exists. The dataset is bisected, and the algorithm recursively searches the left and right halves until it isolates the exact adjacent dates where the physical execution strategy shifts.

## Plan Comparator Filter (via Task 1)
To avoid false positives triggered by volatile optimizer cost math (e.g., expected changes in `Total Cost` or `Plan Rows` due to parameter shifts), the script relies on the Task 1 comparator. 

Raw JSON plans are stripped down to pure physical operator trees based on strict structural keys (e.g., `Node Type`, `Join Type`, `Index Name`, `Sort Key`, `Group Key`). This guarantees that the algorithm only flags true shifts in the physical execution strategy.

## Execution
1. Open the script and ensure the `DB_CONFIG` dictionary matches your local PostgreSQL credentials.
2. Run the script from your terminal:
   ```bash
   python3 task2.py
   ```

## Outputs Generated
The script generates two artifacts upon completion:

1. **`output.txt`**: A clean, high-level list formatted exactly as requested by the assignment parameters. It details the exact boundary dates for every detected plan switch across all three queries.
2. **`changes.txt`**: A detailed diagnostic file. When a switch is detected, the script dumps the beautifully formatted, cost-filtered JSON structures of the two adjacent plans. This allows for immediate, highly readable diffing to see exactly which operators the PostgreSQL optimizer decided to flip (e.g., transitioning from a serial `Nested Loop` to a parallelized `Hash Join` with a `Gather` node).