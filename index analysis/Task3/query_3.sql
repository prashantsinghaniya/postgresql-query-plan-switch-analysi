DROP INDEX IF EXISTS i_shipdate;
DROP INDEX IF EXISTS i_discount;
DROP INDEX IF EXISTS i_quantity;
DROP INDEX IF EXISTS i_comp_sdq;
DROP INDEX IF EXISTS i_comp_dsq;
DROP INDEX IF EXISTS i_comp_qsd;
DROP INDEX IF EXISTS i_q6_covering;

\o query_plans/without_indexes.json
EXPLAIN (ANALYZE, FORMAT JSON)
SELECT SUM(l_extendedprice * l_discount) AS revenue FROM lineitem
WHERE l_shipdate >= '1994-01-01' AND l_shipdate < '1995-01-01'
AND l_discount BETWEEN 0.05 AND 0.07 AND l_quantity < 24;

CREATE INDEX i_shipdate ON lineitem (l_shipdate);
\o query_plans/single_shipdate.json
EXPLAIN (ANALYZE, FORMAT JSON)
SELECT SUM(l_extendedprice * l_discount) AS revenue FROM lineitem
WHERE l_shipdate >= '1994-01-01' AND l_shipdate < '1995-01-01'
AND l_discount BETWEEN 0.05 AND 0.07 AND l_quantity < 24;
DROP INDEX i_shipdate;

CREATE INDEX i_discount ON lineitem (l_discount);
\o query_plans/single_discount.json
EXPLAIN (ANALYZE, FORMAT JSON)
SELECT SUM(l_extendedprice * l_discount) AS revenue FROM lineitem
WHERE l_shipdate >= '1994-01-01' AND l_shipdate < '1995-01-01'
AND l_discount BETWEEN 0.05 AND 0.07 AND l_quantity < 24;
DROP INDEX i_discount;

CREATE INDEX i_quantity ON lineitem (l_quantity);
\o query_plans/single_quantity.json
EXPLAIN (ANALYZE, FORMAT JSON)
SELECT SUM(l_extendedprice * l_discount) AS revenue FROM lineitem
WHERE l_shipdate >= '1994-01-01' AND l_shipdate < '1995-01-01'
AND l_discount BETWEEN 0.05 AND 0.07 AND l_quantity < 24;
DROP INDEX i_quantity;

CREATE INDEX i_comp_sdq ON lineitem (l_shipdate, l_discount, l_quantity);
\o query_plans/composite_sdq.json
EXPLAIN (ANALYZE, FORMAT JSON)
SELECT SUM(l_extendedprice * l_discount) AS revenue FROM lineitem
WHERE l_shipdate >= '1994-01-01' AND l_shipdate < '1995-01-01'
AND l_discount BETWEEN 0.05 AND 0.07 AND l_quantity < 24;
DROP INDEX i_comp_sdq;

CREATE INDEX i_comp_dsq ON lineitem (l_discount, l_shipdate, l_quantity);
\o query_plans/composite_dsq.json
EXPLAIN (ANALYZE, FORMAT JSON)
SELECT SUM(l_extendedprice * l_discount) AS revenue FROM lineitem
WHERE l_shipdate >= '1994-01-01' AND l_shipdate < '1995-01-01'
AND l_discount BETWEEN 0.05 AND 0.07 AND l_quantity < 24;
DROP INDEX i_comp_dsq;

CREATE INDEX i_comp_qsd ON lineitem (l_quantity, l_shipdate, l_discount);
\o query_plans/composite_qsd.json
EXPLAIN (ANALYZE, FORMAT JSON)
SELECT SUM(l_extendedprice * l_discount) AS revenue FROM lineitem
WHERE l_shipdate >= '1994-01-01' AND l_shipdate < '1995-01-01'
AND l_discount BETWEEN 0.05 AND 0.07 AND l_quantity < 24;
DROP INDEX i_comp_qsd;

CREATE INDEX i_q6_covering ON lineitem (l_shipdate, l_discount, l_quantity) INCLUDE (l_extendedprice);
\o query_plans/with_indexes02.json
EXPLAIN (ANALYZE, FORMAT JSON)
SELECT SUM(l_extendedprice * l_discount) AS revenue FROM lineitem
WHERE l_shipdate >= '1994-01-01' AND l_shipdate < '1995-01-01'
AND l_discount BETWEEN 0.05 AND 0.07 AND l_quantity < 24;

\o