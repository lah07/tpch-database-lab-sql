-- ============================================================
-- TPC-H 综合实验：数据库构建、完整性验证与复杂查询
-- 来源：TPC-H数据库综合实验任务书_最新版.pdf
-- 包含任务 1–7 的全部代码（建库建表、插数、约束验证、级联删除、
--                          聚合查询、子查询、库存预警触发器）
-- 环境：MySQL 8.0.x（CHECK 约束需 8.0.16+），字符集 utf8mb4
-- ============================================================

-- ################ 阶段一：数据库与表创建 ################

-- ========== 任务 1：建库建表（15 分） ==========
-- 全部主键、外键使用 CONSTRAINT 显式命名；含检查约束
DROP DATABASE IF EXISTS TPCH;
CREATE DATABASE IF NOT EXISTS TPCH CHARACTER SET utf8mb4;
USE TPCH;

-- 建表顺序遵循外键依赖：Region → Nation → Supplier/Part → PartSupp/Customer → Orders → Lineitem
CREATE TABLE Region (
    regionkey INT, name CHAR(25), comment VARCHAR(152),
    CONSTRAINT PK_Region PRIMARY KEY (regionkey)
);
CREATE TABLE Nation (
    nationkey INT, name CHAR(25), regionkey INT, comment VARCHAR(152),
    CONSTRAINT PK_Nation PRIMARY KEY (nationkey),
    CONSTRAINT FK_Nation_Region FOREIGN KEY (regionkey) REFERENCES Region(regionkey)
);
CREATE TABLE Supplier (
    suppkey INT, name CHAR(25), address VARCHAR(40), nationkey INT,
    phone CHAR(15), acctbal DECIMAL(10,2), comment VARCHAR(101),
    CONSTRAINT PK_Supplier PRIMARY KEY (suppkey),
    CONSTRAINT FK_Supplier_Nation FOREIGN KEY (nationkey) REFERENCES Nation(nationkey)
);
CREATE TABLE Part (
    partkey INT, name VARCHAR(55), mfgr CHAR(25), brand CHAR(10), type VARCHAR(25),
    size INT, container CHAR(10), retailprice DECIMAL(10,2), comment VARCHAR(23),
    CONSTRAINT PK_Part PRIMARY KEY (partkey),
    CONSTRAINT CK_Part_Price CHECK (retailprice > 0)
);
CREATE TABLE PartSupp (
    partkey INT, suppkey INT, availqty INT, supplycost DECIMAL(10,2), comment VARCHAR(199),
    CONSTRAINT PK_PartSupp PRIMARY KEY (partkey, suppkey),
    CONSTRAINT FK_PartSupp_Part FOREIGN KEY (partkey) REFERENCES Part(partkey),
    CONSTRAINT FK_PartSupp_Supplier FOREIGN KEY (suppkey) REFERENCES Supplier(suppkey),
    CONSTRAINT CK_PartSupp_AvailQty CHECK (availqty >= 0)
);
CREATE TABLE Customer (
    custkey INT, name VARCHAR(25), address VARCHAR(40), nationkey INT,
    phone CHAR(15), acctbal DECIMAL(10,2), mktsegment CHAR(10), comment VARCHAR(117),
    CONSTRAINT PK_Customer PRIMARY KEY (custkey),
    CONSTRAINT FK_Customer_Nation FOREIGN KEY (nationkey) REFERENCES Nation(nationkey)
);
CREATE TABLE Orders (
    orderkey INT, custkey INT, orderstatus CHAR(1), totalprice DECIMAL(10,2),
    orderdate DATE, orderpriority CHAR(15), clerk CHAR(15), shippriority INT, comment VARCHAR(79),
    CONSTRAINT PK_Orders PRIMARY KEY (orderkey),
    CONSTRAINT FK_Orders_Customer FOREIGN KEY (custkey) REFERENCES Customer(custkey)
);
CREATE TABLE Lineitem (
    orderkey INT, partkey INT, suppkey INT, linenumber INT,
    quantity DECIMAL(10,2), extendedprice DECIMAL(10,2), discount DECIMAL(10,2), tax DECIMAL(10,2),
    returnflag CHAR(1), linestatus CHAR(1), shipdate DATE, commitdate DATE, receiptdate DATE,
    shipinstruct CHAR(25), shipmode CHAR(10), comment VARCHAR(44),
    CONSTRAINT PK_Lineitem PRIMARY KEY (orderkey, linenumber),
    CONSTRAINT FK_Lineitem_Orders FOREIGN KEY (orderkey) REFERENCES Orders(orderkey),
    CONSTRAINT FK_Lineitem_PartSupp FOREIGN KEY (partkey, suppkey) REFERENCES PartSupp(partkey, suppkey)
);
SHOW TABLES;

-- ========== 任务 2：插入测试数据（10 分） ==========
-- 构造场景：同一顾客多笔订单；同一零件多供应商；availqty<10 记录；不同国家地区
INSERT INTO Region (regionkey, name, comment) VALUES
 (0,'AFRICA','Africa region'), (1,'AMERICA','America region'), (2,'ASIA','Asia region'),
 (3,'EUROPE','Europe region'), (4,'MIDDLE EAST','Middle East region');
INSERT INTO Nation (nationkey, name, regionkey, comment) VALUES
 (1,'ALGERIA',0,'Located in Africa'), (2,'BRAZIL',1,'Located in America'),
 (3,'CHINA',2,'Located in Asia'), (4,'JAPAN',2,'Located in Asia'),
 (5,'GERMANY',3,'Located in Europe'), (6,'INDIA',2,'Located in Asia'), (7,'USA',1,'Located in America');
INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment) VALUES
 (101,'金仓集团','北京市海淀区',3,'138-0011-0011',50000.00,'国产数据库厂商'),
 (102,'华为','深圳市龙岗区',3,'139-0012-0012',80000.00,'通信与IT设备供应商'),
 (103,'SONY','东京都港区',4,'135-0013-0013',65000.00,'电子产品制造商'),
 (105,'大疆创新','深圳市南山区',3,'136-9999-8888',98000.00,'无人机制造商'),
 (106,'Embraer','Sao Paulo',2,'55-11-2222-3333',45000.00,'Brazil aircraft');
INSERT INTO Part (partkey, name, mfgr, brand, type, size, container, retailprice, comment) VALUES
 (1,'螺丝钉A','MFGR#1','BRAND#11','SMALL',1,'SM BOX',0.50,'Standard screw'),
 (2,'芯片B','MFGR#2','BRAND#22','MEDIUM',5,'MD PKG',150.00,'High performance chip'),
 (3,'外壳C','MFGR#1','BRAND#11','LARGE',50,'LG CASE',80.00,'Plastic case'),
 (4,'船舶模拟驾驶舱','海大','BRAND#33','LARGE',200,'LG CRATE',50000.00,'High-end simulator');
-- 零件1由 101、103 共同供应；(2,101).availqty=8 满足 <10 的触发器测试条件
INSERT INTO PartSupp (partkey, suppkey, availqty, supplycost, comment) VALUES
 (1,101,10000,0.20,'金仓供应螺丝钉A'),
 (2,101,8,180.50,'金仓供应芯片B(低库存)'),
 (3,102,2000,60.00,'华为供应外壳C'),
 (1,103,5000,0.25,'SONY供应螺丝钉A'),
 (3,105,600,55.00,'大疆供应外壳C'),
 (4,103,15,42000.00,'SONY供应驾驶舱'),
 (2,105,120,140.00,'大疆供应芯片B');
INSERT INTO Customer (custkey, name, address, nationkey, phone, acctbal, mktsegment, comment) VALUES
 (201,'苏举库','上海市浦东新区',3,'186-1111-2222',12000.00,'BUILDING','重要客户'),
 (202,'张三','广州市天河区',3,'186-3333-4444',8500.00,'AUTOMOBILE','普通客户'),
 (203,'John Smith','New York',7,'188-5555-6666',25000.00,'HOUSEHOLD','Overseas customer'),
 (204,'李四','北京市朝阳区',3,'138-5555-6666',20000.00,'FURNITURE','新客户'),
 (205,'Bob Lee','Los Angeles',7,'188-7777-8888',5000.00,'HOUSEHOLD','低余额客户');
-- 顾客 201 有多笔订单：1001、1003、1004
INSERT INTO Orders (orderkey, custkey, orderstatus, totalprice, orderdate, orderpriority, clerk, shippriority, comment) VALUES
 (1001,201,'F',1680.50,'2026-11-27','1-URGENT','Clerk#01',0,'苏举库的订单1'),
 (1002,202,'O',800.00,'2026-11-20','3-MEDIUM','Clerk#02',1,'张三的订单'),
 (1003,201,'F',500.00,'2026-11-10','5-LOW','Clerk#01',1,'苏举库的订单2'),
 (1004,201,'F',51000.00,'2026-11-29','1-URGENT','Clerk#03',0,'苏举库的大额订单'),
 (1005,204,'O',350.00,'2026-11-28','2-HIGH','Clerk#03',0,'李四的订单');
INSERT INTO Lineitem (orderkey, partkey, suppkey, linenumber, quantity, extendedprice,
                      discount, tax, returnflag, linestatus, shipdate, commitdate,
                      receiptdate, shipinstruct, shipmode, comment) VALUES
 (1001,2,101,1,10,1500.00,0.05,0.08,'N','F','2026-11-28','2026-11-28','2026-11-29','TAKE BACK RETURN','AIR','明细1'),
 (1001,1,101,2,500,250.00,0.05,0.08,'N','F','2026-11-28','2026-11-28','2026-11-29','TAKE BACK RETURN','AIR','明细2'),
 (1002,3,102,1,10,800.00,0.0,0.08,'A','F','2026-11-21','2026-11-21','2026-11-22','DELIVER IN PERSON','TRUCK','明细3'),
 (1003,1,103,1,1000,250.00,0.0,0.0,'R','F','2026-11-11','2026-11-11','2026-11-12','NONE','MAIL','明细4'),
 (1004,4,103,1,1,50000.00,0,0.08,'N','F','2026-11-30','2026-11-30','2026-11-30','FRAGILE','TRUCK','驾驶舱明细'),
 (1005,1,101,1,100,50.00,0,0,'N','O','2026-11-29','2026-11-29','2026-11-29','NONE','AIR','李四明细');
SELECT 'Region' AS tbl, COUNT(*) AS rows_cnt FROM Region
UNION ALL SELECT 'Nation', COUNT(*) FROM Nation
UNION ALL SELECT 'Supplier', COUNT(*) FROM Supplier
UNION ALL SELECT 'Part', COUNT(*) FROM Part
UNION ALL SELECT 'PartSupp', COUNT(*) FROM PartSupp
UNION ALL SELECT 'Customer', COUNT(*) FROM Customer
UNION ALL SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL SELECT 'Lineitem', COUNT(*) FROM Lineitem;

-- ################ 阶段二：完整性约束验证 ################

-- ========== 任务 3：故意触发约束冲突（16 分）==========
-- 以下每条单独执行会报错，用于截图 MySQL 错误信息（整段执行请用 --force）

-- 情况1：主键冲突 → ERROR 1062
INSERT INTO Region (regionkey, name, comment) VALUES (0, 'DUPLICATE', 'PK conflict test');
-- 情况2：外键冲突（插入）→ ERROR 1452
INSERT INTO Nation (nationkey, name, regionkey, comment) VALUES (99, 'NOWHERE', 99, 'FK insert conflict test');
-- 情况3：外键冲突（删除）→ ERROR 1451
DELETE FROM Region WHERE regionkey = 2;
-- 情况4a：检查约束（价格）→ ERROR 3819 CK_Part_Price
INSERT INTO Part (partkey, name, mfgr, brand, type, size, container, retailprice, comment)
VALUES (99, 'BADPART', 'MFGR#9', 'BRAND#99', 'SMALL', 1, 'SM BOX', -1.00, 'CHECK conflict test');
-- 情况4b：检查约束（库存）→ ERROR 3819 CK_PartSupp_AvailQty
INSERT INTO PartSupp (partkey, suppkey, availqty, supplycost, comment)
VALUES (1, 101, -5, 1.00, 'CHECK availqty conflict test');

-- ========== 任务 4：级联删除设计（4 分，必做）==========
SHOW CREATE TABLE Nation;
ALTER TABLE Nation DROP FOREIGN KEY FK_Nation_Region;
ALTER TABLE Nation
    ADD CONSTRAINT FK_Nation_Region
    FOREIGN KEY (regionkey) REFERENCES Region(regionkey)
    ON DELETE CASCADE;
SHOW CREATE TABLE Nation;
-- 测试级联效果
INSERT INTO Nation (nationkey, name, regionkey, comment) VALUES (88, 'TESTCOUNTRY', 4, 'cascade test');
DELETE FROM Region WHERE regionkey = 4;
SELECT * FROM Nation WHERE nationkey = 88;  -- 应返回空集（自动级联删除）

-- ################ 阶段三：复杂查询 ################

-- ========== 任务 5：聚合统计与分组查询（15 分）==========
SELECT
    N.name                       AS 国家名称,
    COUNT(DISTINCT S.suppkey)    AS 供应商数量,
    COUNT(DISTINCT PS.partkey)   AS 零件种类数,
    SUM(PS.availqty)             AS 总可用库存量,
    ROUND(AVG(PS.supplycost), 2) AS 平均供应价格
FROM Nation N
JOIN Supplier S  ON S.nationkey = N.nationkey
JOIN PartSupp PS ON PS.suppkey  = S.suppkey
GROUP BY N.nationkey, N.name
HAVING SUM(PS.availqty) > 500
ORDER BY 总可用库存量 DESC;

-- ========== 任务 6：嵌套/相关子查询（15 分）==========
-- 主查询：账户余额高于本国平均余额的顾客
SELECT C.name AS 顾客姓名, N.name AS 国家名称, C.acctbal AS 顾客账户余额
FROM Customer C
JOIN Nation N ON C.nationkey = N.nationkey
WHERE C.acctbal > (
    SELECT AVG(C2.acctbal) FROM Customer C2 WHERE C2.nationkey = C.nationkey
)
ORDER BY C.acctbal DESC;
-- 加分题：从未下过任何订单的顾客（NOT EXISTS）
SELECT C.name AS 顾客姓名, N.name AS 国家名称, C.acctbal AS 账户余额
FROM Customer C
JOIN Nation N ON C.nationkey = N.nationkey
WHERE NOT EXISTS (SELECT 1 FROM Orders O WHERE O.custkey = C.custkey)
ORDER BY C.acctbal DESC;

-- ################ 阶段四：库存预警触发器 ################

-- ========== 任务 7：库存预警触发器设计（25 分）==========
-- 7.1 预警日志表
DROP TABLE IF EXISTS StockAlert_Log;
CREATE TABLE StockAlert_Log (
    alert_id   INT AUTO_INCREMENT PRIMARY KEY,
    partkey    INT,
    suppkey    INT,
    alert_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- 7.2 AFTER UPDATE 行级触发器
DELIMITER //
DROP TRIGGER IF EXISTS trg_partsupp_lowstock//
CREATE TRIGGER trg_partsupp_lowstock
AFTER UPDATE ON PartSupp
FOR EACH ROW
BEGIN
    IF NEW.availqty < 10 AND OLD.availqty >= 10 THEN
        INSERT INTO StockAlert_Log (partkey, suppkey)
        VALUES (NEW.partkey, NEW.suppkey);
    END IF;
END//
DELIMITER ;
-- 7.3 测试
UPDATE PartSupp SET availqty = 50 WHERE partkey = 3 AND suppkey = 105;
UPDATE PartSupp SET availqty = 5  WHERE partkey = 3 AND suppkey = 105;  -- 50→5，触发预警
UPDATE PartSupp SET availqty = 15 WHERE partkey = 4 AND suppkey = 103;
UPDATE PartSupp SET availqty = 12 WHERE partkey = 4 AND suppkey = 103;  -- 15→12，不触发
SELECT * FROM StockAlert_Log;  -- 应只有一条记录 (3,105)
