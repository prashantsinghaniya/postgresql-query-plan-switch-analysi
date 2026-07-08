# Task 2A: Query Parameter Calculator

## Overview
This Python script connects to a local PostgreSQL database (**`tpch_db`**) and calculates the precise query parameter (`X`) needed to retrieve a specific percentage of rows from the `lineitem` table. 

It answers the question: *"What value of `l_quantity` selects exactly 25% (or any other %) of the table?"*

---

## Detailed Logic Breakdown

### 1. Database Connection
The script uses the **`psycopg2`** library to establish a connection to the PostgreSQL server.
* **Function:** `connect_to_db()`
* **Default Credentials:**
    * Host: `localhost`
    * Database: `tpch_db`
    * User: `postgres`
    * Password: `postgres`
* **Behavior:** It attempts to connect and returns a connection object. If the connection fails (e.g., wrong password or database does not exist), it prints the error and exits gracefully.

### 2. Parameter Calculation (`get_quantity_for_selectivity`)
To find the correct parameter `X` with the minimum number of SQL queries , the script uses a **Hybrid Search Algorithm** rather than a simple linear or binary search.

* **Step A: Initialization**
    It first runs a query to find the physical bounds of the column: `SELECT MIN(col), MAX(col) FROM lineitem`. This defines the initial search space (`low` to `high`).

* **Step B: Defining Targets**
    * **Target Rows:** `Total Rows * Target Selectivity`
    * **Tolerance:** The script allows a margin of error of **±1%** of the total rows. If the number of rows returned falls within this window, the search stops immediately.

* **Step C: The Hybrid Loop**
    The script iterates up to 100 times (though usually finishes in <8) using two strategies:
    1.  **Interpolation Guess (Iteration 1):**
        Instead of guessing the middle number, the script assumes the data is **uniformly distributed** (which is true for TPC-H data). It calculates the first guess using the formula:
        Guess = Low +(High - Low) *Selectivity
        
        *Example:* If the range is 0–100 and we want 10% selectivity, it guesses 10 immediately, rather than 50.
    2.  **Binary Search (Iteration 2+):**
        If the data is *not* uniform and the first guess fails, the script falls back to standard Binary Search (`(Low + High) / 2`) to mathematically guarantee the correct answer is found.
    3.  **Rounding:**
        Every guess is rounded to 2 decimal places (`round(mid, 2)`) to match the data type precision of the TPC-H `l_quantity` column.

### 3. Verification (`verify_selectivity`)
Once the loop finds a parameter `X` that falls within the tolerance window:
1.  The script runs one final query: `SELECT COUNT(*) ... WHERE col <= X`.
2.  It calculates the **Actual Selectivity**: `Count / Total Rows`.
3.  This value is printed to the console to confirm the result is correct.

---

## Prerequisites
* **Python 3.x**
* **PostgreSQL** running locally with the `tpch_db` database loaded.
* The **TPC-H `lineitem` table** must be populated.
* Python library `psycopg2` installed:
    ```bash
    pip3 install psycopg2-binary
    ```

## Usage
Run the script from the terminal inside the `task2/partA` directory. You must provide the **column name** and the **target selectivity** (a decimal between 0.0 and 1.0).

### Syntax
```bash
python3 task2A.py <column_name> <selectivity>