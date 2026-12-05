-- ============================================================
-- 第 5 周  实验 5：实验3.4 数据更新 + 实验3.5 视图 + 实验3.6 索引
-- 来源：第五周.pdf
-- 第一部分：PDF 所给完整代码（三个子实验的示例）
-- 第二部分：三个子实验的自由探索题（各 3 题）解题代码
-- 前置条件：已执行第 2、3、4 周代码
-- ============================================================

USE TPCH;

-- ################ 第一部分：PDF 所给完整代码 ################

-- ===================== 实验3.4：数据更新实验 =====================
-- (1) 插入数据：向供应商表插入一条新的供应商记录
INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment)
VALUES (105, '大疆创新', '深圳市南山区', 3, '136-9999-8888', 98000.00, '无人机制造商');

-- (2) 批量插入数据 INSERT ... SELECT：
--     步骤一：创建结构相同的新表
CREATE TABLE ChineseCustomer LIKE Customer;
--     步骤二：将中国顾客批量插入新表
INSERT INTO ChineseCustomer
SELECT C.* FROM Customer C, Nation N
WHERE C.nationkey = N.nationkey AND N.name = 'CHINA';

-- (3) 修改数据 UPDATE：“金仓集团”供应的所有零件的供应成本上涨 10%
UPDATE PartSupp SET supplycost = supplycost * 1.1
WHERE suppkey = (SELECT suppkey FROM Supplier WHERE name = '金仓集团');

-- (4) 删除数据 DELETE：删除顾客“张三”的所有订单信息
--     步骤一：删除子表 Lineitem 中的相关记录
DELETE FROM Lineitem WHERE orderkey IN (SELECT orderkey FROM Orders WHERE custkey = 202);
--     步骤二：删除父表 Orders 中的记录
DELETE FROM Orders WHERE custkey = 202;

-- ===================== 实验3.5：视图实验 =====================
-- (1) 创建简单视图：显示零件名称、零售价、供应商名称和供应价格
CREATE VIEW V_Part_Supplier AS
SELECT P.name AS part_name, P.retailprice, S.name AS supplier_name, PS.supplycost
FROM Part P, Supplier S, PartSupp PS
WHERE P.partkey = PS.partkey AND S.suppkey = PS.suppkey;
SELECT * FROM V_Part_Supplier;

-- (2) 创建不可更新的视图：统计每个顾客的订单总数和平均订单金额
CREATE VIEW V_Customer_Stats (custkey, name, order_count, avg_price) AS
SELECT C.custkey, C.name, COUNT(O.orderkey), AVG(O.totalprice)
FROM Customer C, Orders O
WHERE C.custkey = O.custkey
GROUP BY C.custkey, C.name;
-- 尝试对不可更新视图插入会失败：
-- INSERT INTO V_Customer_Stats VALUES (999, 'test', 1, 100);

-- (3) 创建带 WITH CHECK OPTION 的视图：只显示供应商“华为”的零件供应信息
CREATE VIEW V_Huawei_Supplies AS
SELECT partkey, suppkey, availqty, supplycost FROM PartSupp
WHERE suppkey = (SELECT suppkey FROM Supplier WHERE name = '华为')
WITH CHECK OPTION;
-- 成功插入（华为 suppkey=102）：
-- INSERT INTO V_Huawei_Supplies VALUES (1, 102, 100, 0.2);
-- 失败插入（101 是金仓集团，不满足 WHERE 条件）：
-- INSERT INTO V_Huawei_Supplies VALUES (2, 101, 200, 150);

-- ===================== 实验3.6：索引实验 =====================
-- (1) 验证无索引时的查询计划
EXPLAIN SELECT * FROM Customer WHERE phone = '186-1111-2222';
-- type 列为 ALL，表示全表扫描

-- (2) 在 Customer.phone 列上创建索引并验证效果
CREATE INDEX idx_customer_phone ON Customer(phone);
EXPLAIN SELECT * FROM Customer WHERE phone = '186-1111-2222';
-- type 列变为 ref，表示使用索引

-- (3) 创建复合索引：Part 表的 mfgr 和 brand
CREATE INDEX idx_part_mfgr_brand ON Part(mfgr, brand);
EXPLAIN SELECT * FROM Part WHERE mfgr = 'MFGR#1' AND brand = 'BRAND#11';


-- ################ 第二部分：自由探索任务解题代码 ################

-- ========== 实验3.4 数据更新 自由探索 ==========
-- 1. 向 Nation 插入 regionkey 在 Region 中不存在的记录 → 外键冲突 ERROR 1452
-- INSERT INTO Nation (nationkey, name, regionkey, comment)
-- VALUES (300, 'NOWHERE', 999, 'regionkey 不存在');

-- 2. 将所有“华为”供应的零件的可用数量(availqty)减少 50
UPDATE PartSupp SET availqty = availqty - 50
WHERE suppkey = (SELECT suppkey FROM Supplier WHERE name = '华为');
SELECT partkey, suppkey, availqty FROM PartSupp WHERE suppkey = 102;

-- 3. 直接删除 Region 中被 Nation 引用的地区记录 → 失败，验证外键（参照）约束
-- DELETE FROM Region WHERE regionkey = 2;
-- 正确做法：先删子表 Nation 引用记录，再删 Region 记录（或设置 ON DELETE CASCADE）

-- ========== 实验3.5 视图 自由探索 ==========
-- 1. 创建一个视图，只显示所有“亚洲”(ASIA)地区的顾客信息
CREATE VIEW V_ASIA_Customer AS
SELECT C.custkey, C.name, C.address, C.phone, C.acctbal, N.name AS nation, R.name AS region
FROM Customer C, Nation N, Region R
WHERE C.nationkey = N.nationkey AND N.regionkey = R.regionkey AND R.name = 'ASIA';
SELECT * FROM V_ASIA_Customer;

-- 2. 查询 V_Part_Supplier 视图，找出所有供应价比零售价更高的记录
SELECT * FROM V_Part_Supplier WHERE supplycost > retailprice;

-- 3. 删除本实验中创建的所有视图
-- DROP VIEW V_Part_Supplier;
-- DROP VIEW V_Customer_Stats;
-- DROP VIEW V_Huawei_Supplies;
-- DROP VIEW V_ASIA_Customer;

-- ========== 实验3.6 索引 自由探索 ==========
-- 1. 在 Part.name 上创建唯一索引，尝试插入同名零件 → 主键/唯一性冲突 ERROR 1062
CREATE UNIQUE INDEX uk_part_name ON Part(name);
-- INSERT INTO Part (partkey, name, mfgr, brand, type, size, container, retailprice, comment)
-- VALUES (999, '螺丝钉A', 'MFGR#1', 'BRAND#11', 'SMALL', 1, 'SM BOX', 1.00, '同名测试');

-- 2. 删除本实验中创建的所有索引
-- DROP INDEX idx_customer_phone ON Customer;
-- DROP INDEX idx_part_mfgr_brand ON Part;
-- DROP INDEX uk_part_name ON Part;

-- 3. 思考题（文字作答）：
--    收益最大的列：频繁出现在 WHERE 条件、JOIN 连接条件、ORDER BY / GROUP BY 中的列，
--                  以及区分度高（唯一值多）的列，如主键、外键、电话号码等。
--    不应建索引的情况：数据量大但查询极少使用的列；区分度低的列（如性别、状态标志）；
--                  频繁 INSERT/UPDATE/DELETE 的表（索引会降低写操作性能）；
--                  小表（全表扫描反而更快）；TEXT/BLOB 大字段（应使用前缀索引）。
