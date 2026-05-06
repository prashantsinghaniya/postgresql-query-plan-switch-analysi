# postgresql-query-plan-switch-analysis

# PostgreSQL Query Plan Switch Analysis (DBMS Assignment 2)

> Analysis of query plan switches in PostgreSQL using the TPC-H benchmark dataset.  
> Covers plan comparison, switch detection (divide & conquer), switch classification (CORRECT / DELAYED / EARLY), and optimal switch correction (binary search).

---

## Table of Contents

- [Overview](#overview)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Database Setup](#database-setup)
- [Tasks](#tasks)
  - [Task 1 – Query Plan Comparison](#task-1--query-plan-comparison)
  - [Task 2 – Plan Switch Detection](#task-2--plan-switch-detection)
  - [Task 3 – Plan Switch Classification & Analysis](#task-3--plan-switch-classification--analysis)
  - [Task 4 – Optimal Plan Switch Correction](#task-4--optimal-plan-switch-correction)
- [Results Summary](#results-summary)
- [Dependencies](#dependencies)

---

## Overview

PostgreSQL's query optimizer chooses different execution plans for the same query as the input parameter (a date) changes. This project:

1. **Compares** two query execution plans for structural equivalence.
2. **Detects** all "plan switch" dates — where the optimizer changes strategy — using a divide-and-conquer search over the TPC-H date range.
3. **Classifies** each switch as `CORRECT`, `DELAYED`, or `EARLY` by measuring actual runtime of both plans at the boundary using `pg_hint_plan`.
4. **Corrects** DELAYED and EARLY switches by binary-searching for the true runtime crossover point.

The three TPC-H queries studied are:
- **Query 1** — Aggregate on `lineitem` filtered by `l_shipdate`
- **Query 2** — Order priority count with correlated subquery on `lineitem`
- **Query 3** — 3-way join of `customer`, `orders`, `lineitem` filtered by date

---

## Project Structure

```
.
├── task1/
│   ├── task1.py          # Plan extraction + structural comparison
│   ├── query1.json       # Sample EXPLAIN JSON plan (plan 1)
│   └── query2.json       # Sample EXPLAIN JSON plan (plan 2)
│
├── task2/
│   ├── task2.py          # Divide-and-conquer plan switch detection
│   └── output.txt        # Detected switch dates for all 3 queries
│
├── task3/
│   ├── task3.py          # Runtime measurement with pg_hint_plan hints
│   ├── queries.sql       # All EXPLAIN ANALYZE queries used for analysis
│   └── task3analysis.pdf # Switch classification analysis report
│
└── task4/
    ├── task4.py          # Binary search for optimal switch correction
    └── task4_analysis.txt # Correction results
```

---

## Prerequisites

- PostgreSQL 14+ with [`pg_hint_plan`](https://github.com/ossc-db/pg_hint_plan) extension installed
- TPC-H dataset loaded into a database named `tpch_db`
- Python 3.9+
- `psycopg2` library

---

## Database Setup

```sql
-- Enable pg_hint_plan (required for Task 3 & 4)
LOAD 'pg_hint_plan';

-- Recommended indexes (used in hints)
CREATE INDEX idx_lineitem_shipdate ON lineitem(l_shipdate);
CREATE INDEX idx_orders_orderdate  ON orders(o_orderdate);
```

Default connection config (edit in each `taskN.py` if needed):

```python
DB_CONFIG = {
    "dbname":   "tpch_db",
    "user":     "postgres",
    "password": "postgres",
    "host":     "localhost",
    "port":     "5432",
}
```

---

## Tasks

### Task 1 – Query Plan Comparison

Parses a PostgreSQL `EXPLAIN (FORMAT JSON)` output and extracts a **structural operator tree** (strips cost/row estimates, retaining only `Node Type`, `Join Type`, `Index Name`, and child `Plans`). Then compares two plans for structural equivalence.

```bash
cd task1
python task1.py
```

**Key functions:**
- `extract_physical_operator_tree(plan)` — recursively strips metadata
- `compare_plans(plan1, plan2)` — returns `True` if plans are structurally identical

---

### Task 2 – Plan Switch Detection

Scans the full TPC-H date range for each query and finds every date pair `(qi, qj)` where the optimizer switches to a different plan. Uses **divide-and-conquer** — if the plan at the start and end of an interval match, no switch exists inside; otherwise, split and recurse.

```bash
cd task2
python task2.py
# Results written to output.txt
```

**Detected switches:**

| Query   | # Switches | Example                      |
|---------|-----------|------------------------------|
| Query 1 | 3         | 1992-01-07 → 1992-01-08      |
| Query 2 | 5         | 1992-01-01 → 1992-01-02      |
| Query 3 | 14        | 1992-01-01 → 1992-01-02      |

---

### Task 3 – Plan Switch Classification & Analysis

For each switch `(qi, qj)` found in Task 2, uses `EXPLAIN ANALYZE` with `pg_hint_plan` hints to **force each plan** and measure actual execution time at the boundary dates. Classifies the switch:

- **CORRECT** — Plan B genuinely becomes faster exactly at `qj`
- **DELAYED** — Plan B was already faster before `qi` (optimizer switched too late)
- **EARLY** — Plan A is still faster past `qj` (optimizer switched too soon)

```bash
cd task3
python task3.py
# Edit date / hint / currentjsonfile / currentquery variables as needed
```

The `queries.sql` file contains all the hint-annotated `EXPLAIN ANALYZE` statements used during the analysis for each switch point.

---

### Task 4 – Optimal Plan Switch Correction

For each DELAYED or EARLY switch, performs a **binary search** over actual execution times to find the optimal switch dates `(qi', qj')` — the adjacent date pair where Plan A last wins and Plan B first wins.

```bash
cd task4
python task4.py
# Results written to task4_analysis.txt
```

**Algorithm:**
1. Determine search interval: `[dataset_start, qi]` for DELAYED; `[qj, dataset_end]` for EARLY
2. At each midpoint, measure `RT(Plan_A, mid)` vs `RT(Plan_B, mid)` with a warmup run
3. Shrink interval until `hi - lo == 1`
4. Validate: `RT(A, qi') < RT(B, qi')` and `RT(B, qj') ≤ RT(A, qj')`

---

## Results Summary

### Task 2 — Detected Plan Switches (`output.txt`)

```
Query 1:  3 switches  (1992-01-07/08,  1992-01-27/28,  1992-03-30/31)
Query 2:  5 switches  (1992-01-01/02,  1992-02-19/20,  ..., 1998-01-18/19)
Query 3: 14 switches  (1992-01-01/02,  ..., 1998-11-30/1998-12-01)
```

### Task 4 — Corrected Switch Points (`task4_analysis.txt`)

Binary search narrows each DELAYED/EARLY switch to its true runtime crossover. CORRECT switches require no correction.

---

## Dependencies

```
psycopg2-binary
```

Install with:

```bash
pip install psycopg2-binary
```
