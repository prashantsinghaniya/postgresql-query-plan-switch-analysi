-- executed queries with hints for each plan switch.


-- Query 1:
    -- Plan Switch 1: 1992-01-07 and 1992-01-08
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
        WHERE l_shipdate <= '1992-01-07';


        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-01-08';

        /*+ BitmapScan(lineitem idx_lineitem_shipdate) */ EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-01-08';

        /*+ IndexScan(lineitem idx_lineitem_shipdate) */ EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-01-07';




    -- Plan Switch 2: 1992-01-27 and 1992-01-28

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-01-27';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-01-28';

        /*+ IndexScan(lineitem idx_lineitem_shipdate) */ EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-01-28';

        /*+ BitmapScan(lineitem idx_lineitem_shipdate) */ EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-01-27';



    -- Plan Switch 3: 1992-03-30 and 1992-03-31

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-03-30';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-03-31';

        /*+ BitmapScan(lineitem idx_lineitem_shipdate) */ EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-03-31';

        /*+ SeqScan(lineitem) */ EXPLAIN (ANALYZE, FORMAT JSON) 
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
        WHERE l_shipdate <= '1992-03-30';


-- Query 2:

    -- Plan Switch 1: 1992-01-01 and 1992-01-02

        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-01-01'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-01-02'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        /*+ IndexScan(orders idx_orders_orderdate) */ EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-01-02'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        -- pg_hint_plan is not sufficient

     -- Plan Switch 2: 1992-02-19 and 1992-02-20

        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-02-19'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-02-20'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        /*+ BitmapScan(orders idx_orders_orderdate) */ EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-02-20'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        /*+ SeqScan(orders) */ EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-02-19'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;


        -- Plan Switch 3: 1992-03-16 and 1992-03-17
        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-03-16'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;


        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-03-17'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        /*+ SeqScan(orders) */ EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-03-17'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;


        /*+ BitmapScan(orders idx_orders_orderdate) */ EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-03-16'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;



    -- Plan Switch 4: 1992-05-18 and 1992-05-19
        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-05-18'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-05-19'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        /*+ NestLoop(orders lineitem) BitmapScan(orders idx_orders_orderdate) IndexScan(lineitem lineitem_pkey) */ EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-05-19'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        /*+ HashJoin(orders lineitem) SeqScan(orders) SeqScan(lineitem) */ EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1992-05-18'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

    -- Plan Switch 5: 1998-01-18 and 1998-01-19
        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1998-01-18'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1998-01-19'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        /*+
        HashJoin(orders lineitem)
        SeqScan(orders)
        SeqScan(lineitem)
        Parallel(orders 2 hard)
        Parallel(lineitem 2 hard)
        Set(enable_hashagg off)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
        SELECT
        o_orderpriority,
        count(*) AS order_count
        FROM orders
        WHERE
        o_orderdate >= DATE '1992-01-01'
        AND o_orderdate < DATE '1998-01-19'
        AND EXISTS (
        SELECT 1
        FROM lineitem
        WHERE l_orderkey = o_orderkey
        AND l_commitdate < l_receiptdate
        )
        GROUP BY o_orderpriority;

        -- pg_hint_plan not suuficient

-- Query 3:
        -- Plan Switch 1: 1992-01-01 and 1992-01-02

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-01'
        AND l.l_shipdate > DATE '1992-01-01';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-02'
        AND l.l_shipdate > DATE '1992-01-02';

        -- pg_hint_plan not sufficient

        -- pg_hint_plan not sufficient

    -- Plan Switch 2: 1992-01-04 and 1992-01-05

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-04'
        AND l.l_shipdate > DATE '1992-01-04';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-05'
        AND l.l_shipdate > DATE '1992-01-05';


        /*+ Leading(o c l) NestLoop(o c) NestLoop(o c l) BitmapScan(o idx_orders_orderdate) IndexScan(c customer_pkey) IndexScan(l lineitem_pkey) Parallel(o 2 hard) Parallel(c 2 hard) Parallel(l 2 hard) */ EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-05'
        AND l.l_shipdate > DATE '1992-01-05';

        -- When attempting to force Plan 2 (Pj) on Query 1 (qi, date 1992-01-04), pg_hint_plan repeatedly failed to reproduce the exact plan structure of Pj 
        -- because  Pj was designed by the optimizer for qj's data characteristics, which are very different from qi.


    -- Plan Switch 3: 1992-01-07 and 1992-01-08
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-07'
        AND l.l_shipdate > DATE '1992-01-07';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-08'
        AND l.l_shipdate > DATE '1992-01-08';


        /*+ Leading((o c) l) NestLoop((o c) l) HashJoin(o c) BitmapScan(o idx_orders_orderdate) SeqScan(c) IndexScan(l lineitem_pkey) Parallel(o 2 hard) Parallel(c 2 hard) Parallel(l 2 hard) */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-08'
        AND l.l_shipdate > DATE '1992-01-08';


        /*+ Leading((o c) l) NestLoop((o c) l) HashJoin(o c) BitmapScan(o idx_orders_orderdate) SeqScan(c) IndexScan(l lineitem_pkey) Parallel(o 2 hard) Parallel(c 2 hard) Parallel(l 2 hard) */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-07'
        AND l.l_shipdate > DATE '1992-01-07';


    -- Plan Switch 4: 1992-01-18 and 1992-01-19
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-18'
        AND l.l_shipdate > DATE '1992-01-18';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-19'
        AND l.l_shipdate > DATE '1992-01-19';

        /*+
        Leading((o c) l)
        NestLoop((o c) l)
        HashJoin(o c)
        BitmapScan(o idx_orders_orderdate)
        SeqScan(c)
        IndexScan(l lineitem_pkey)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        Parallel(l 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-19'
        AND l.l_shipdate > DATE '1992-01-19';



        /*+
        Leading((l o) c)
        HashJoin(l o)
        HashJoin(l o c)
        SeqScan(l)
        BitmapScan(o idx_orders_orderdate)
        SeqScan(c)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-01-18'
        AND l.l_shipdate > DATE '1992-01-18';


    -- Plan Switch 5: 1992-02-17 and 1992-02-18


        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-02-17'
        AND l.l_shipdate > DATE '1992-02-17';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-02-18'
        AND l.l_shipdate > DATE '1992-02-18';

        At 1992-02-18: filter too unselective → SeqScan chosen naturally

        At 1992-02-17: filter is selective enough → BitmapScan chosen naturally

    -- Plan Switch 6: 1992-03-12 and 1992-03-13

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-03-12'
        AND l.l_shipdate > DATE '1992-03-12';


        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-03-13'
        AND l.l_shipdate > DATE '1992-03-13';



        /*+
        Leading(((l o) c))
        HashJoin(l o)
        HashJoin(l o c)
        SeqScan(l)
        SeqScan(o)
        SeqScan(c)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */ 
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-03-13'
        AND l.l_shipdate > DATE '1992-03-13';


        /*+
        Leading((l (o c)))
        HashJoin(l o)
        HashJoin(o c)
        SeqScan(l)
        SeqScan(o)
        SeqScan(c)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */ 
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-03-12'
        AND l.l_shipdate > DATE '1992-03-12';


    -- Plan Switch 7: 1992-03-17 and 1992-03-18

            
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-03-17'
        AND l.l_shipdate > DATE '1992-03-17';


        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-03-18'
        AND l.l_shipdate > DATE '1992-03-18';



        /*+
        Leading((l (o c)))
        HashJoin(l o)
        HashJoin(o c)
        SeqScan(l)
        SeqScan(o)
        SeqScan(c)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */ 
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-03-18'
        AND l.l_shipdate > DATE '1992-03-18';



        /*+
        Leading((l (o c)))
        HashJoin(l o)
        HashJoin(o c)
        SeqScan(l)
        BitmapScan(o idx_orders_orderdate)
        SeqScan(c)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */ 
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-03-17'
        AND l.l_shipdate > DATE '1992-03-17';


    -- Plan Switch 8: 1992-05-20 and 1992-05-21

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-05-20'
        AND l.l_shipdate > DATE '1992-05-20';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-05-21'
        AND l.l_shipdate > DATE '1992-05-21';


        /*+
        Leading((l (o c)))
        HashJoin(l o)
        HashJoin(o c)
        SeqScan(l)
        BitmapScan(o idx_orders_orderdate)
        SeqScan(c)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */ 
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-05-21'
        AND l.l_shipdate > DATE '1992-05-21';


        /*+
        Leading((l (o c)))
        HashJoin(l o)
        HashJoin(o c)
        SeqScan(l)
        SeqScan(o)
        SeqScan(c)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */ 
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1992-05-20'
        AND l.l_shipdate > DATE '1992-05-20';


    -- Plan Switch 9: 1998-08-30 and 1998-08-31

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-08-30'
        AND l.l_shipdate > DATE '1998-08-30';

        prashant@Prashants-MacBook-Air-2 task3 % python3 task3.py
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-08-31'
        AND l.l_shipdate > DATE '1998-08-31';



        /*+
        Leading((l (o c)))
        HashJoin(l o)
        HashJoin(o c)
        SeqScan(l)
        SeqScan(o)
        SeqScan(c)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-08-31'
        AND l.l_shipdate > DATE '1998-08-31';



        /*+
        Leading((l (o c)))
        HashJoin(l o)
        HashJoin(o c)
        BitmapScan(l idx_lineitem_shipdate)
        SeqScan(o)
        SeqScan(c)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-08-30'
        AND l.l_shipdate > DATE '1998-08-30';



    -- Plan Switch 10: 1998-11-02 and 1998-11-03
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-02'
        AND l.l_shipdate > DATE '1998-11-02';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-03'
        AND l.l_shipdate > DATE '1998-11-03';

        /*+
        Leading((l (o c)))
        HashJoin(l o)
        HashJoin(o c)
        IndexScan(l idx_lineitem_shipdate)
        SeqScan(o)
        SeqScan(c)
        Parallel(l 1 hard)
        Parallel(o 1 hard)
        Parallel(c 1 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-02'
        AND l.l_shipdate > DATE '1998-11-02';

        /*+
        Leading((l (o c))) HashJoin(l o) HashJoin(o c) IndexScan(l idx_lineitem_shipdate) SeqScan(o) SeqScan(c) Parallel(l 1 hard) Parallel(o 1 hard) Parallel(c 1 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-02'
        AND l.l_shipdate > DATE '1998-11-02';

    -- Plan Switch 11: 1998-11-17 and 1998-11-18

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-17'
        AND l.l_shipdate > DATE '1998-11-17';


        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-18'
        AND l.l_shipdate > DATE '1998-11-18';



        /*+
        Leading((l (o c)))
        HashJoin(l o)
        HashJoin(o c)
        IndexScan(l idx_lineitem_shipdate)
        SeqScan(o)
        SeqScan(c)
        Parallel(l 1 hard)
        Parallel(o 1 hard)
        Parallel(c 1 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-18'
        AND l.l_shipdate > DATE '1998-11-18';



        /*+
        Leading((c (l o)))
        HashJoin(c o)
        NestLoop(l o)
        SeqScan(c)
        IndexScan(l idx_lineitem_shipdate)
        IndexScan(o orders_pkey)
        Parallel(c 2 hard)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-17'
        AND l.l_shipdate > DATE '1998-11-17';


    -- Plan Switch 12: 1998-11-21 and 1998-11-22

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-21'
        AND l.l_shipdate > DATE '1998-11-21';


        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-22'
        AND l.l_shipdate > DATE '1998-11-22';



        /*+
        Leading((c (l o)))
        HashJoin(c o)
        NestLoop(l o)
        SeqScan(c)
        IndexScan(l idx_lineitem_shipdate)
        IndexScan(o orders_pkey)
        Parallel(c 2 hard)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-22'
        AND l.l_shipdate > DATE '1998-11-22';



        /*+
        Leading((c (l o)))
        HashJoin(c o)
        NestLoop(l o)
        SeqScan(c)
        BitmapScan(l idx_lineitem_shipdate)
        IndexScan(o orders_pkey)
        Parallel(c 2 hard)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-21'
        AND l.l_shipdate > DATE '1998-11-21';


    -- Plan Switch 13: 1998-11-28 and 1998-11-29
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-28'
        AND l.l_shipdate > DATE '1998-11-28';

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-29'
        AND l.l_shipdate > DATE '1998-11-29';

        /*+
        Leading((c (l o)))
        HashJoin(c o)
        NestLoop(l o)
        SeqScan(c)
        BitmapScan(l idx_lineitem_shipdate)
        IndexScan(o orders_pkey)
        Parallel(c 2 hard)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-29'
        AND l.l_shipdate > DATE '1998-11-29';


        /*+
        Leading(((l o) c))
        NestLoop(l o)
        NestLoop(l o c)
        BitmapScan(l idx_lineitem_shipdate)
        IndexScan(o orders_pkey)
        IndexScan(c customer_pkey)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-28'
        AND l.l_shipdate > DATE '1998-11-28';


    -- Plan Switch 14: 1998-11-30 and 1998-12-01

        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-30'
        AND l.l_shipdate > DATE '1998-11-30';


        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-12-01'
        AND l.l_shipdate > DATE '1998-12-01';



        /*+
        Leading(((l o) c))
        NestLoop(l o)
        NestLoop(l o c)
        BitmapScan(l idx_lineitem_shipdate)
        IndexScan(o orders_pkey)
        IndexScan(c customer_pkey)
        Parallel(l 2 hard)
        Parallel(o 2 hard)
        Parallel(c 2 hard)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-12-01'
        AND l.l_shipdate > DATE '1998-12-01';



        /*+
        Leading(((l o) c))
        NestLoop(l o)
        NestLoop(l o c)
        IndexScan(l idx_lineitem_shipdate)
        IndexScan(o orders_pkey)
        IndexScan(c customer_pkey)
        */
        EXPLAIN (ANALYZE, FORMAT JSON) 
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
        AND o.o_orderdate < DATE '1998-11-30'
        AND l.l_shipdate > DATE '1998-11-30';

