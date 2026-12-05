-- ============================================================
-- 第 4 周  实验 4：1.3 数据高级查询实验
-- 来源：第四周.pdf
-- 第一部分：PDF 所给完整代码（补充数据 + 7 个示例查询）
-- 第二部分：自由探索任务（5 题）解题代码
-- 前置条件：已执行第 2、3 周代码
-- ============================================================

USE TPCH;

-- ################ 第一部分：PDF 所给完整代码 ################

-- ---------- 实验准备：补充数据 ----------
-- 1. 新增客户“李四”
INSERT INTO Customer (custkey, name, address, nationkey, phone, acctbal, mktsegment, comment)
VALUES (204, '李四', '北京市朝阳区', 3, '138-5555-6666', 20000.00, 'FURNITURE', '新客户');

-- 2. 新增供应商“海大”
INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment)
VALUES (104, '海大', '大连市甘井子区', 3, '133-7777-8888', 95000.00, '船舶设备供应商');

-- 3. 新增零件“船舶模拟驾驶舱”
INSERT INTO Part (partkey, name, mfgr, brand, type, size, container, retailprice, comment)
VALUES (4, '船舶模拟驾驶舱', '海大', 'BRAND#33', 'LARGE', 200, 'LG CRATE', 50000.00, '高端模拟设备');

-- 4. 建立新零件和供应商的联系
INSERT INTO PartSupp (partkey, suppkey, availqty, supplycost, comment)
VALUES (4, 104, 10, 42000.00, '海大供应船舶模拟驾驶舱');

-- 5.1 为“苏举库”增加高额订单（订购船舶模拟驾驶舱）
INSERT INTO Orders (orderkey, custkey, orderstatus, totalprice, orderdate, orderpriority, clerk, shippriority, comment)
VALUES (1004, 201, 'F', 51000.00, CURDATE() - INTERVAL 1 DAY, '1-URGENT', 'Clerk#03', 0, '苏举库的大额订单');
INSERT INTO Lineitem (orderkey, partkey, suppkey, linenumber, quantity, extendedprice,
                      discount, tax, returnflag, linestatus, shipdate, commitdate,
                      receiptdate, shipinstruct, shipmode, comment)
VALUES (1004, 4, 104, 1, 1, 50000.00, 0, 0.08, 'N', 'F', CURDATE(), CURDATE(),
        CURDATE(), 'FRAGILE', 'TRUCK', '驾驶舱明细');

-- 5.2 为“张三”创建订单，订购零件1和零件2
INSERT INTO Orders (orderkey, custkey, orderstatus, totalprice, orderdate, orderpriority, clerk, shippriority, comment)
VALUES (1005, 202, 'O', 200.00, CURDATE() - INTERVAL 5 DAY, '3-MEDIUM', 'Clerk#02', 1, '张三的新订单');
INSERT INTO Lineitem (orderkey, partkey, suppkey, linenumber, quantity, extendedprice,
                      discount, tax, returnflag, linestatus, shipdate, commitdate,
                      receiptdate, shipinstruct, shipmode, comment) VALUES
 (1005, 1, 101, 1, 100, 50.00, 0, 0, 'N', 'O', CURDATE(), CURDATE(), CURDATE(), 'NONE', 'MAIL', '螺丝钉A'),
 (1005, 2, 101, 2, 1, 150.00, 0, 0, 'N', 'O', CURDATE(), CURDATE(), CURDATE(), 'NONE', 'MAIL', '芯片B');

-- 5.3 为“李四”创建订单，订购零件1、2、3（包含张三订购的所有零件）
INSERT INTO Orders (orderkey, custkey, orderstatus, totalprice, orderdate, orderpriority, clerk, shippriority, comment)
VALUES (1006, 204, 'O', 350.00, CURDATE() - INTERVAL 2 DAY, '2-HIGH', 'Clerk#03', 0, '李四的订单');
INSERT INTO Lineitem (orderkey, partkey, suppkey, linenumber, quantity, extendedprice,
                      discount, tax, returnflag, linestatus, shipdate, commitdate,
                      receiptdate, shipinstruct, shipmode, comment) VALUES
 (1006, 1, 101, 1, 100, 50.00, 0, 0, 'N', 'O', CURDATE(), CURDATE(), CURDATE(), 'NONE', 'AIR', '螺丝钉A'),
 (1006, 2, 101, 2, 1, 150.00, 0, 0, 'N', 'O', CURDATE(), CURDATE(), CURDATE(), 'NONE', 'AIR', '芯片B'),
 (1006, 3, 102, 3, 2, 160.00, 0, 0, 'N', 'O', CURDATE(), CURDATE(), CURDATE(), 'NONE', 'AIR', '外壳C');

-- ---------- 实验内容与步骤：7 个示例查询 ----------
-- (1) IN 嵌套查询：订购了“海大”制造的“船舶模拟驾驶舱”的顾客（四表连接）
SELECT custkey, name FROM Customer WHERE custkey IN (
    SELECT O.custkey FROM Orders O, Lineitem L, PartSupp PS, Part P
    WHERE O.orderkey = L.orderkey
      AND L.partkey = PS.partkey AND L.suppkey = PS.suppkey
      AND PS.partkey = P.partkey
      AND P.mfgr = '海大' AND P.name = '船舶模拟驾驶舱');
-- 方式二：三表连接（性能更优）
SELECT custkey, name FROM Customer WHERE custkey IN (
    SELECT O.custkey FROM Orders O, Lineitem L, Part P
    WHERE O.orderkey = L.orderkey AND L.partkey = P.partkey
      AND P.mfgr = '海大' AND P.name = '船舶模拟驾驶舱');

-- (2) 单层 EXISTS（相关子查询）：没有购买过“海大”制造的“船舶模拟驾驶舱”的顾客
SELECT custkey, name FROM Customer C WHERE NOT EXISTS (
    SELECT * FROM Orders O, Lineitem L, Part P
    WHERE C.custkey = O.custkey
      AND O.orderkey = L.orderkey AND L.partkey = P.partkey
      AND P.mfgr = '海大' AND P.name = '船舶模拟驾驶舱');

-- (3) 双层 EXISTS：至少购买过顾客“张三”购买过的全部零件的顾客
SELECT CA.name FROM Customer CA
WHERE CA.name <> '张三' AND NOT EXISTS (
    SELECT * FROM (
        SELECT DISTINCT L.partkey FROM Lineitem L, Orders O, Customer C
        WHERE L.orderkey = O.orderkey AND O.custkey = C.custkey AND C.name = '张三') AS P
    WHERE NOT EXISTS (
        SELECT * FROM Lineitem LA, Orders OA
        WHERE LA.partkey = P.partkey AND LA.orderkey = OA.orderkey AND OA.custkey = CA.custkey));

-- (4) FROM 子句嵌套查询：订单平均金额超过 1 万的顾客中的中国籍顾客
SELECT C.* FROM Customer C,
    (SELECT custkey FROM Orders GROUP BY custkey HAVING AVG(totalprice) > 10000) AS B,
    Nation N
WHERE C.custkey = B.custkey AND C.nationkey = N.nationkey AND N.name = 'CHINA';

-- (5) 集合查询（交集 INTERSECT，用 INNER JOIN）：张三和李四都订购过的零件
SELECT P.* FROM
    (SELECT DISTINCT L.partkey FROM Lineitem L, Orders O, Customer C
     WHERE L.orderkey=O.orderkey AND O.custkey=C.custkey AND C.name='张三') AS Parts_ZS
INNER JOIN
    (SELECT DISTINCT L.partkey FROM Lineitem L, Orders O, Customer C
     WHERE L.orderkey=O.orderkey AND O.custkey=C.custkey AND C.name='李四') AS Parts_LS
ON Parts_ZS.partkey = Parts_LS.partkey
INNER JOIN Part P ON Parts_ZS.partkey = P.partkey;

-- (6) 集合查询（并集 UNION）：张三和李四订购过的所有零件（去重）
SELECT P.* FROM Part P WHERE P.partkey IN (
    SELECT L.partkey FROM Lineitem L, Orders O, Customer C
    WHERE L.orderkey=O.orderkey AND O.custkey=C.custkey AND C.name='张三'
    UNION
    SELECT L.partkey FROM Lineitem L, Orders O, Customer C
    WHERE L.orderkey=O.orderkey AND O.custkey=C.custkey AND C.name='李四');

-- (7) 集合查询（差集 EXCEPT，用 NOT IN）：张三订购过而李四没订购的零件
SELECT * FROM Part WHERE partkey IN (
    SELECT L.partkey FROM Lineitem L, Orders O, Customer C
    WHERE L.orderkey=O.orderkey AND O.custkey=C.custkey AND C.name='张三')
AND partkey NOT IN (
    SELECT L.partkey FROM Lineitem L, Orders O, Customer C
    WHERE L.orderkey=O.orderkey AND O.custkey=C.custkey AND C.name='李四');
-- 注：张三订购{1,2}，李四订购{1,2,3}，差集为空属正常现象。


-- ################ 第二部分：自由探索任务解题代码（5 题） ################

-- 1. IN 查询：所有由“亚洲”(ASIA)国家供应商提供的零件名称
SELECT DISTINCT P.name AS 零件名称
FROM Part P WHERE P.partkey IN (
    SELECT PS.partkey FROM PartSupp PS, Supplier S, Nation N, Region R
    WHERE PS.suppkey = S.suppkey AND S.nationkey = N.nationkey
      AND N.regionkey = R.regionkey AND R.name = 'ASIA');

-- 2. EXISTS 查询：所有下过订单的顾客信息
SELECT C.* FROM Customer C
WHERE EXISTS (SELECT 1 FROM Orders O WHERE O.custkey = C.custkey);

-- 3. FROM 子查询：统计每个顾客的订单数量，只显示超过 1 个订单的顾客姓名及订单数
SELECT C.name, T.order_cnt FROM Customer C,
    (SELECT custkey, COUNT(*) AS order_cnt FROM Orders GROUP BY custkey) AS T
WHERE C.custkey = T.custkey AND T.order_cnt > 1;

-- 4. ANY/ALL 查询：retailprice 大于任何一个由 SONY 供应的零件 supplycost 的零件
SELECT * FROM Part WHERE retailprice > ANY (
    SELECT PS.supplycost FROM PartSupp PS, Supplier S
    WHERE PS.suppkey = S.suppkey AND S.name = 'SONY');
-- 若改为 ALL（大于所有 SONY 供应价）：
-- SELECT * FROM Part WHERE retailprice > ALL (
--     SELECT PS.supplycost FROM PartSupp PS, Supplier S
--     WHERE PS.suppkey = S.suppkey AND S.name = 'SONY');

-- 5. 挑战任务：查询每个地区的顾客数量（Customer → Nation → Region）
SELECT R.name AS 地区, COUNT(C.custkey) AS 顾客数量
FROM Region R
LEFT JOIN Nation N ON R.regionkey = N.regionkey
LEFT JOIN Customer C ON N.nationkey = C.nationkey
GROUP BY R.regionkey, R.name;
