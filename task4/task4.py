import psycopg2
import time
from datetime import datetime, timedelta

DB_CONFIG = {
    "dbname": "tpch_db",
    "user": "postgres",
    "password": "postgres",
    "host": "localhost",
    "port": "5432",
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
          AND o_orderdate <  DATE '[DATE]'
          AND EXISTS (
              SELECT 1 FROM lineitem
              WHERE l_orderkey = o_orderkey AND l_commitdate < l_receiptdate
          )
        GROUP BY o_orderpriority;
    """,
    "Query 3": """
        SELECT l.l_orderkey, l.l_extendedprice * (1 - l.l_discount) AS revenue,
               o.o_orderdate, o.o_shippriority
        FROM   customer c
        JOIN   orders   o ON c.c_custkey  = o.o_custkey
        JOIN   lineitem l ON l.l_orderkey = o.o_orderkey
        WHERE  c.c_mktsegment  = 'BUILDING'
          AND  o.o_orderdate   < DATE '[DATE]'
          AND  l.l_shipdate    > DATE '[DATE]';
    """,
}

ALL_SWITCHES = {
    "Query 1": {
        "dataset_start": "1992-01-01",
        "dataset_end":   "1998-12-31",
        "switches": [
            {
                "label": "Switch 1",
                "qi": "1992-01-07",
                "qj": "1992-01-08",
                "classification": "CORRECT",
                "plan_A_hint": "/*+ BitmapScan(lineitem idx_lineitem_shipdate) */",
                "plan_B_hint": "/*+ IndexScan(lineitem idx_lineitem_shipdate) */",
            },
            {
                "label": "Switch 2",
                "qi": "1992-01-27",
                "qj": "1992-01-28",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ IndexScan(lineitem idx_lineitem_shipdate) */",
                "plan_B_hint": "/*+ BitmapScan(lineitem idx_lineitem_shipdate) */",
            },
            {
                "label": "Switch 3",
                "qi": "1992-03-30",
                "qj": "1992-03-31",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ BitmapScan(lineitem idx_lineitem_shipdate) */",
                "plan_B_hint": "/*+ SeqScan(lineitem) */",
            },
        ],
    },
    "Query 2": {
        "dataset_start": "1992-01-01",
        "dataset_end":   "1998-08-02",
        "switches": [
            {
                "label": "Switch 1",
                "qi": "1992-01-01",
                "qj": "1992-01-02",
                "classification": "CORRECT",
                "plan_A_hint": "/*+ IndexScan(orders idx_orders_orderdate) */",
                "plan_B_hint": "",
            },
            {
                "label": "Switch 2",
                "qi": "1992-02-19",
                "qj": "1992-02-20",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ BitmapScan(orders idx_orders_orderdate) */",
                "plan_B_hint": "/*+ SeqScan(orders) */",
            },
            {
                "label": "Switch 3",
                "qi": "1992-03-16",
                "qj": "1992-03-17",
                "classification": "EARLY",
                "plan_A_hint": "/*+ SeqScan(orders) */",
                "plan_B_hint": "/*+ BitmapScan(orders idx_orders_orderdate) */",
            },
            {
                "label": "Switch 4",
                "qi": "1992-05-18",
                "qj": "1992-05-19",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ NestLoop(orders lineitem) BitmapScan(orders idx_orders_orderdate) IndexScan(lineitem lineitem_pkey) */",
                "plan_B_hint": "/*+ HashJoin(orders lineitem) SeqScan(orders) SeqScan(lineitem) */",
            },
            {
                "label": "Switch 5",
                "qi": "1998-01-18",
                "qj": "1998-01-19",
                "classification": "CORRECT",
                "plan_A_hint": "/*+ HashJoin(orders lineitem) SeqScan(orders) SeqScan(lineitem) Parallel(orders 2 hard) Parallel(lineitem 2 hard) */ SET enable_hashagg = off;",
                "plan_B_hint": "",
            },
        ],
    },
    "Query 3": {
        "dataset_start": "1992-01-01",
        "dataset_end":   "1998-12-31",
        "switches": [
            {
                "label": "Switch 1",
                "qi": "1992-01-01",
                "qj": "1992-01-02",
                "classification": "CORRECT",
                "plan_A_hint": "",
                "plan_B_hint": "",
            },
            {
                "label": "Switch 2",
                "qi": "1992-01-04",
                "qj": "1992-01-05",
                "classification": "EARLY",
                "plan_A_hint": "/*+ Leading(o c l) NestLoop(o c) NestLoop(o c l) BitmapScan(o idx_orders_orderdate) IndexScan(c customer_pkey) IndexScan(l lineitem_pkey) Parallel(o 2 hard) Parallel(c 2 hard) Parallel(l 2 hard) */",
                "plan_B_hint": "",
            },
            {
                "label": "Switch 3",
                "qi": "1992-01-07",
                "qj": "1992-01-08",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ BitmapScan(lineitem idx_lineitem_shipdate) */",
                "plan_B_hint": "/*+ SeqScan(lineitem) */",
            },
            {
                "label": "Switch 4",
                "qi": "1992-01-18",
                "qj": "1992-01-19",
                "classification": "CORRECT",
                "plan_A_hint": "/*+ Leading((o c) l) NestLoop((o c) l) HashJoin(o c) BitmapScan(o idx_orders_orderdate) SeqScan(c) IndexScan(l lineitem_pkey) Parallel(o 2 hard) Parallel(c 2 hard) Parallel(l 2 hard) */",
                "plan_B_hint": "/*+ Leading((l o) c) HashJoin(l o) HashJoin(l o c) SeqScan(l) BitmapScan(o idx_orders_orderdate) SeqScan(c) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
            },
            {
                "label": "Switch 5",
                "qi": "1992-02-17",
                "qj": "1992-02-18",
                "classification": "CORRECT",
                "plan_A_hint": "",
                "plan_B_hint": "",
            },
            {
                "label": "Switch 6",
                "qi": "1992-03-12",
                "qj": "1992-03-13",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ Leading(((l o) c)) HashJoin(l o) HashJoin(l o c) SeqScan(l) SeqScan(o) SeqScan(c) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
                "plan_B_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) SeqScan(l) SeqScan(o) SeqScan(c) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
            },
            {
                "label": "Switch 7",
                "qi": "1992-03-17",
                "qj": "1992-03-18",
                "classification": "EARLY",
                "plan_A_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) SeqScan(l) SeqScan(o) SeqScan(c) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
                "plan_B_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) SeqScan(l) BitmapScan(o idx_orders_orderdate) SeqScan(c) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
            },
            {
                "label": "Switch 8",
                "qi": "1992-05-20",
                "qj": "1992-05-21",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) SeqScan(l) BitmapScan(o idx_orders_orderdate) SeqScan(c) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
                "plan_B_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) SeqScan(l) SeqScan(o) SeqScan(c) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
            },
            {
                "label": "Switch 9",
                "qi": "1998-08-30",
                "qj": "1998-08-31",
                "classification": "EARLY",
                "plan_A_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) BitmapScan(l idx_lineitem_shipdate) SeqScan(o) SeqScan(c) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
                "plan_B_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) BitmapScan(l idx_lineitem_shipdate) SeqScan(o) SeqScan(c) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
            },
            {
                "label": "Switch 10",
                "qi": "1998-11-02",
                "qj": "1998-11-03",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) IndexScan(l idx_lineitem_shipdate) SeqScan(o) SeqScan(c) Parallel(l 1 hard) Parallel(o 1 hard) Parallel(c 1 hard) */",
                "plan_B_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) IndexScan(l idx_lineitem_shipdate) SeqScan(o) SeqScan(c) Parallel(l 1 hard) Parallel(o 1 hard) Parallel(c 1 hard) */",
            },
            {
                "label": "Switch 11",
                "qi": "1998-11-17",
                "qj": "1998-11-18",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ Leading((l (o c))) HashJoin(l o) HashJoin(o c) IndexScan(l idx_lineitem_shipdate) SeqScan(o) SeqScan(c) Parallel(l 1 hard) Parallel(o 1 hard) Parallel(c 1 hard) */",
                "plan_B_hint": "/*+ Leading((c (l o))) HashJoin(c o) NestLoop(l o) SeqScan(c) IndexScan(l idx_lineitem_shipdate) IndexScan(o orders_pkey) Parallel(c 2 hard) Parallel(l 2 hard) Parallel(o 2 hard) */",
            },
            {
                "label": "Switch 12",
                "qi": "1998-11-21",
                "qj": "1998-11-22",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ Leading((c (l o))) HashJoin(c o) NestLoop(l o) SeqScan(c) IndexScan(l idx_lineitem_shipdate) IndexScan(o orders_pkey) Parallel(c 2 hard) Parallel(l 2 hard) Parallel(o 2 hard) */",
                "plan_B_hint": "/*+ Leading((c (l o))) HashJoin(c o) NestLoop(l o) SeqScan(c) BitmapScan(l idx_lineitem_shipdate) IndexScan(o orders_pkey) Parallel(c 2 hard) Parallel(l 2 hard) Parallel(o 2 hard) */",
            },
            {
                "label": "Switch 13",
                "qi": "1998-11-28",
                "qj": "1998-11-29",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ Leading((c (l o))) HashJoin(c o) NestLoop(l o) SeqScan(c) BitmapScan(l idx_lineitem_shipdate) IndexScan(o orders_pkey) Parallel(c 2 hard) Parallel(l 2 hard) Parallel(o 2 hard) */",
                "plan_B_hint": "/*+ Leading(((l o) c)) NestLoop(l o) NestLoop(l o c) BitmapScan(l idx_lineitem_shipdate) IndexScan(o orders_pkey) IndexScan(c customer_pkey) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
            },
            {
                "label": "Switch 14",
                "qi": "1998-11-30",
                "qj": "1998-12-01",
                "classification": "DELAYED",
                "plan_A_hint": "/*+ Leading(((l o) c)) NestLoop(l o) NestLoop(l o c) BitmapScan(l idx_lineitem_shipdate) IndexScan(o orders_pkey) IndexScan(c customer_pkey) Parallel(l 2 hard) Parallel(o 2 hard) Parallel(c 2 hard) */",
                "plan_B_hint": "/*+ Leading(((l o) c)) NestLoop(l o) NestLoop(l o c) IndexScan(l idx_lineitem_shipdate) IndexScan(o orders_pkey) IndexScan(c customer_pkey) */",
            },
        ],
    },
}

def get_db_connection():
    return psycopg2.connect(**DB_CONFIG)

def measure_rt(cursor, query_name: str, date_val, hint_sql: str) -> float:
    date_str = date_val.strftime("%Y-%m-%d")
    query = QUERIES[query_name].replace("'[DATE]'", f"'{date_str}'").replace("[DATE]", f"'{date_str}'")

    if hint_sql:
        if hint_sql.strip().startswith("/*+"):
            query = f"{hint_sql}\n{query}"
            hint_sql = "" 

    if hint_sql:
        cursor.execute(hint_sql)
    cursor.execute(query)
    cursor.fetchall()
    cursor.execute("RESET ALL;")

    if hint_sql:
        cursor.execute(hint_sql)

    t0 = time.time()
    cursor.execute(query)
    cursor.fetchall()
    t1 = time.time()

    cursor.execute("RESET ALL;")
    return (t1 - t0) * 1000.0

def build_date_list(start_str: str, end_str: str):
    start = datetime.strptime(start_str, "%Y-%m-%d").date()
    end   = datetime.strptime(end_str,   "%Y-%m-%d").date()
    delta = (end - start).days
    return [start + timedelta(days=i) for i in range(delta + 1)]

def compute_search_interval(switch_entry: dict, all_switches: list,
                            switch_index: int,
                            dataset_start: str, dataset_end: str) -> tuple:
    classification = switch_entry["classification"]
    qi = switch_entry["qi"]
    qj = switch_entry["qj"]

    if classification == "DELAYED":
        low_str  = dataset_start
        high_str = qi
    elif classification == "EARLY":
        low_str  = qj
        high_str = dataset_end
    else:
        raise ValueError(f"compute_search_interval called on CORRECT switch: {switch_entry['label']}")

    return low_str, high_str

def binary_search_optimal_switch(cursor, query_name: str, dates: list,
                                 plan_A_hint: str, plan_B_hint: str) -> dict:
    lo = 0
    hi = len(dates) - 1

    while hi - lo > 1:
        mid = (lo + hi) // 2
        rt_A = measure_rt(cursor, query_name, dates[mid], plan_A_hint)
        rt_B = measure_rt(cursor, query_name, dates[mid], plan_B_hint)

        print(f"    [{dates[lo]} … {dates[hi]}] mid={dates[mid]}  "
              f"RT_A={rt_A:.1f}ms  RT_B={rt_B:.1f}ms")

        if rt_A < rt_B:
            lo = mid
        else:
            hi = mid

    return {
        "qi_prime": dates[lo],
        "qj_prime": dates[hi],
    }

def validate_and_measure(cursor, query_name: str, result: dict,
                         plan_A_hint: str, plan_B_hint: str) -> dict:
    qi_p = result["qi_prime"]
    qj_p = result["qj_prime"]

    rt_A_qi = measure_rt(cursor, query_name, qi_p, plan_A_hint)
    rt_B_qi = measure_rt(cursor, query_name, qi_p, plan_B_hint)
    rt_A_qj = measure_rt(cursor, query_name, qj_p, plan_A_hint)
    rt_B_qj = measure_rt(cursor, query_name, qj_p, plan_B_hint)

    valid = (rt_A_qi < rt_B_qi) and (rt_B_qj <= rt_A_qj)

    return {
        "qi_prime_str": qi_p.strftime("%Y-%m-%d"),
        "qj_prime_str": qj_p.strftime("%Y-%m-%d"),
        "RT_A_qi": rt_A_qi,
        "RT_B_qi": rt_B_qi,
        "RT_A_qj": rt_A_qj,
        "RT_B_qj": rt_B_qj,
        "valid": valid,
    }

def main():
    conn = get_db_connection()
    output_lines = []

    try:
        with conn.cursor() as cursor:
            for query_name, config in ALL_SWITCHES.items():
                print(f"\n{'='*60}")
                print(f"  {query_name}")
                print(f"{'='*60}")

                switches        = config["switches"]
                dataset_start   = config["dataset_start"]
                dataset_end     = config["dataset_end"]

                output_lines.append(f"\n{'='*60}")
                output_lines.append(f"  {query_name}")
                output_lines.append(f"{'='*60}")

                for idx, sw in enumerate(switches):
                    if sw["classification"] == "CORRECT":
                        print(f"  {sw['label']} ({sw['qi']} → {sw['qj']}): CORRECT — skipping.")
                        output_lines.append(
                            f"\n  {sw['label']} ({sw['qi']} → {sw['qj']}): "
                            "CORRECT — no correction needed."
                        )
                        continue

                    print(f"\n  {sw['label']} ({sw['qi']} → {sw['qj']}): "
                          f"{sw['classification']} — finding optimal switch …")

                    low_str, high_str = compute_search_interval(
                        sw, switches, idx, dataset_start, dataset_end
                    )
                    print(f"    Search interval: [{low_str}  …  {high_str}]")

                    search_dates = build_date_list(low_str, high_str)
                    if len(search_dates) < 2:
                        print("    Interval too narrow — skipping.")
                        continue

                    result = binary_search_optimal_switch(
                        cursor, query_name, search_dates,
                        sw["plan_A_hint"], sw["plan_B_hint"]
                    )

                    v = validate_and_measure(
                        cursor, query_name, result,
                        sw["plan_A_hint"], sw["plan_B_hint"]
                    )

                    status_str = "✓ VALID" if v["valid"] else "✗ WARNING – crossover not clean"
                    block = [
                        f"\n  {sw['label']} | Original switch: {sw['qi']} → {sw['qj']} "
                        f"| Classification: {sw['classification']}",
                        f"  Optimizer switch:    {sw['qi']} → {sw['qj']}",
                        f"  Optimal   switch:    {v['qi_prime_str']} → {v['qj_prime_str']}",
                        f"  Search interval used: [{low_str} … {high_str}]",
                        f"  Execution times at optimal switch:",
                        f"    RT(Plan_A, qi') = {v['RT_A_qi']:.2f} ms   ← Plan A at {v['qi_prime_str']}",
                        f"    RT(Plan_B, qi') = {v['RT_B_qi']:.2f} ms   ← Plan B at {v['qi_prime_str']}",
                        f"    RT(Plan_A, qj') = {v['RT_A_qj']:.2f} ms   ← Plan A at {v['qj_prime_str']}",
                        f"    RT(Plan_B, qj') = {v['RT_B_qj']:.2f} ms   ← Plan B at {v['qj_prime_str']}",
                        f"  Validation: {status_str}",
                    ]

                    for line in block:
                        print(line)
                    output_lines.extend(block)

        out_path = "task4_analysis.txt"
        with open(out_path, "w") as f:
            f.write("\n".join(output_lines))

        print(f"\nDone! Results written to {out_path}")

    except Exception as e:
        print(f"Error: {e}")
        raise
    finally:
        conn.close()

if __name__ == "__main__":
    main()