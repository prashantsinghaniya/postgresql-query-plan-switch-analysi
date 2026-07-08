DROP TABLE IF EXISTS lineitem_a;
DROP TABLE IF EXISTS lineitem_b; 

CREATE TABLE lineitem_a (LIKE lineitem);
CREATE INDEX i ON lineitem_a (l_quantity);
INSERT INTO lineitem_a SELECT * FROM lineitem;

CREATE TABLE lineitem_b (LIKE lineitem);
INSERT INTO lineitem_b SELECT * FROM lineitem;
CREATE INDEX i ON lineitem_b (l_quantity);