-- ============================================================
-- 第 3 周  实验 3：1.2 数据基本查询实验
-- 来源：第三周.pdf
-- 第一部分：PDF 所给完整代码（数据导入 + 7 个示例查询）
-- 第二部分：自由探索任务（7 题）解题代码
-- 前置条件：已执行第 2 周建表代码
-- ============================================================

USE TPCH;

-- ################ 第一部分：PDF 所给完整代码 ################

-- ---------- 实验准备：数据导入（8 张表的 INSERT） ----------
-- 1. 地区数据 Region
INSERT INTO Region (regionkey, name, comment) VALUES
 (0,'AFRICA','Africa region'),
 (1,'AMERICA','America region'),
 (2,'ASIA','Asia region'),
 (3,'EUROPE','Europe region'),
 (4,'MIDDLE EAST','Middle East region');

-- 2. 国家数据 Nation
INSERT INTO Nation (nationkey, name, regionkey, comment) VALUES
 (1,'ALGERIA',0,'Located in Africa'),
 (2,'BRAZIL',1,'Located in America'),
 (3,'CHINA',2,'Located in Asia'),
 (4,'JAPAN',2,'Located in Asia'),
 (5,'GERMANY',3,'Located in Europe');

-- 3. 供应商数据 Supplier（特意插入两个中国供应商，为自身连接查询准备）
INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment) VALUES
 (101,'金仓集团','北京市海淀区',3,'138-0011-0011',50000.00,'知名国产数据库厂商'),
 (102,'华为','深圳市龙岗区',3,'139-0012-0012',80000.00,'通信与IT设备供应商'),
 (103,'SONY','东京都港区',4,'135-0013-0013',65000.00,'电子产品制造商');

-- 4. 顾客数据 Customer（“苏举库”为三表连接查询准备）
INSERT INTO Customer (custkey, name, address, nationkey, phone, acctbal, mktsegment, comment) VALUES
 (201,'苏举库','上海市浦东新区',3,'186-1111-2222',12000.00,'BUILDING','重要客户'),
 (202,'张三','广州市天河区',3,'186-3333-4444',8500.00,'AUTOMOBILE','普通客户'),
 (203,'John Smith','New York',2,'188-5555-6666',25000.00,'HOUSEHOLD','Overseas customer');

-- 5. 零件数据 Part
INSERT INTO Part (partkey, name, mfgr, brand, type, size, container, retailprice, comment) VALUES
 (1,'螺丝钉A','MFGR#1','BRAND#11','SMALL',1,'SM BOX',0.50,'Standard screw'),
 (2,'芯片B','MFGR#2','BRAND#22','MEDIUM',5,'MD PKG',150.00,'High performance chip'),
 (3,'外壳C','MFGR#1','BRAND#11','LARGE',50,'LG CASE',80.00,'Plastic case');

-- 6. 零件供应商联系数据 PartSupp（零件2供应价>零售价，为两表连接查询准备）
INSERT INTO PartSupp (partkey, suppkey, availqty, supplycost, comment) VALUES
 (1,101,10000,0.20,'金仓集团供应螺丝钉A'),
 (2,101,500,180.50,'金仓集团供应芯片B'),
 (3,102,2000,60.00,'华为供应外壳C'),
 (1,103,5000,0.25,'SONY供应螺丝钉A');

-- 7. 订单数据 Orders
INSERT INTO Orders (orderkey, custkey, orderstatus, totalprice, orderdate, orderpriority, clerk, shippriority, comment) VALUES
 (1001,201,'F',1680.50,CURDATE() - INTERVAL 3 DAY,'1-URGENT','Clerk#01',0,'苏举库的订单1'),
 (1002,202,'O',800.00,CURDATE() - INTERVAL 10 DAY,'3-MEDIUM','Clerk#02',1,'张三的订单'),
 (1003,201,'F',500.00,CURDATE() - INTERVAL 20 DAY,'5-LOW','Clerk#01',1,'苏举库的订单2');

-- 8. 订单明细数据 Lineitem
INSERT INTO Lineitem (orderkey, partkey, suppkey, linenumber, quantity, extendedprice,
                      discount, tax, returnflag, linestatus, shipdate, commitdate,
                      receiptdate, shipinstruct, shipmode, comment) VALUES
 (1001,2,101,1,10,1500.00,0.05,0.08,'N','F',CURDATE(),CURDATE(),CURDATE(),'TAKE BACK RETURN','AIR','明细1'),
 (1001,1,101,2,500,250.00,0.05,0.08,'N','F',CURDATE(),CURDATE(),CURDATE(),'TAKE BACK RETURN','AIR','明细2'),
 (1002,3,102,1,10,800.00,0.0,0.08,'A','F',CURDATE(),CURDATE(),CURDATE(),'DELIVER IN PERSON','TRUCK','明细3'),
 (1003,1,103,1,1000,250.00,0.0,0.0,'R','F',CURDATE(),CURDATE(),CURDATE(),'NONE','MAIL','明细4');

-- ---------- 实验内容与步骤：7 个示例查询 ----------
-- (1) 单表查询（投影）：查询供应商名称、地址和联系电话
SELECT name, address, phone FROM Supplier;

-- (2) 单表查询（选择）：最近 7 天提交且总价 > 1000 的订单
SELECT * FROM Orders
WHERE orderdate > DATE_SUB(CURDATE(), INTERVAL 7 DAY) AND totalprice > 1000;

-- (3) 分组统计（无 HAVING）：按顾客统计总订购金额
SELECT custkey, SUM(totalprice) FROM Orders GROUP BY custkey;

-- (4) 分组统计（带 HAVING）：平均订单金额 > 1000 的顾客编号及姓名
SELECT C.custkey, C.name FROM Customer C, Orders O
WHERE C.custkey = O.custkey
GROUP BY C.custkey, C.name
HAVING AVG(O.totalprice) > 1000;

-- (5) 单表自身连接：与“金仓集团”同一国家的所有供应商
SELECT F.suppkey, F.name, F.address, F.nationkey
FROM Supplier F, Supplier S
WHERE F.nationkey = S.nationkey AND S.name = '金仓集团';

-- (6) 两表连接：供应价 > 零售价的零件名、制造商、零售价、供应价
SELECT P.name, P.mfgr, P.retailprice, PS.supplycost
FROM Part P, PartSupp PS
WHERE P.partkey = PS.partkey AND PS.supplycost > P.retailprice;

-- (7) 三表连接：顾客“苏举库”的所有订单编号、总价及零件明细
SELECT O.orderkey, O.totalprice, L.partkey, L.quantity, L.extendedprice
FROM Customer C, Orders O, Lineitem L
WHERE C.custkey = O.custkey AND O.orderkey = L.orderkey AND C.name = '苏举库';


-- ################ 第二部分：自由探索任务解题代码（7 题） ################

-- 1. 简单查询：查询所有零件的名称和零售价
SELECT name, retailprice FROM Part;

-- 2. 条件查询：账户余额 < 10000 的顾客姓名和电话
SELECT name, phone FROM Customer WHERE acctbal < 10000;

-- 3. 排序查询：所有订单按订单日期从近到远（降序）排列
SELECT * FROM Orders ORDER BY orderdate DESC;

-- 4. 分组统计：统计每个国家有多少个供应商
SELECT N.name AS 国家, COUNT(S.suppkey) AS 供应商数量
FROM Nation N LEFT JOIN Supplier S ON N.nationkey = S.nationkey
GROUP BY N.nationkey, N.name;

-- 5. 连接查询：查询所有来自“ASIA”地区的国家名称
SELECT N.name AS 国家名称
FROM Nation N, Region R
WHERE N.regionkey = R.regionkey AND R.name = 'ASIA';

-- 6. 综合查询：找出由“华为”供应的所有零件的名称和品牌
SELECT DISTINCT P.name AS 零件名称, P.brand AS 品牌
FROM Part P, PartSupp PS, Supplier S
WHERE P.partkey = PS.partkey AND PS.suppkey = S.suppkey AND S.name = '华为';

-- 7. 挑战任务：查询从未下过任何订单的顾客信息（LEFT JOIN / 子查询）
SELECT C.* FROM Customer C
LEFT JOIN Orders O ON C.custkey = O.custkey
WHERE O.orderkey IS NULL;
-- 等价写法（NOT IN）：
-- SELECT * FROM Customer WHERE custkey NOT IN (SELECT custkey FROM Orders);
