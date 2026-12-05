-- ============================================================
-- 第 2 周  实验 2：1.1 数据库定义实验
-- 来源：第二周.pdf
-- 说明：第一部分为 PDF 所给完整代码；第二部分为自由探索任务的解题代码
-- 环境：MySQL 8.0.x，客户端 Navicat for MySQL
-- ============================================================

-- ################ 第一部分：PDF 所给完整代码 ################

-- 步骤一：创建数据库 TPCH（utf8mb4 字符集以良好支持中文）
CREATE DATABASE IF NOT EXISTS TPCH CHARACTER SET utf8mb4;

-- 步骤二：切换并使用数据库
USE TPCH;

-- 步骤三：依次定义 8 张基本表（被引用表必须先创建）

-- 1. 地区表 Region
CREATE TABLE Region(
    regionkey INT PRIMARY KEY,   -- 地区编号(主键)
    name      CHAR(25),          -- 地区名称
    comment   VARCHAR(152)       -- 备注
);

-- 2. 国家表 Nation
CREATE TABLE Nation (
    nationkey INT PRIMARY KEY,   -- 国家编号(主键)
    name      CHAR(25),          -- 国家名称
    regionkey INT,               -- 地区编号(外键)
    comment   VARCHAR(152),      -- 备注
    FOREIGN KEY (regionkey) REFERENCES Region(regionkey)
);

-- 3. 供应商表 Supplier
CREATE TABLE Supplier (
    suppkey   INT PRIMARY KEY,   -- 供应商编号(主键)
    name      CHAR(25),          -- 供应商名称
    address   VARCHAR(40),       -- 供应商地址
    nationkey INT,               -- 国家编号(外键)
    phone     CHAR(15),          -- 供应商电话
    acctbal   DECIMAL(10, 2),    -- 账户余额
    comment   VARCHAR(101),      -- 备注
    FOREIGN KEY (nationkey) REFERENCES Nation(nationkey)
);

-- 4. 零件表 Part
CREATE TABLE Part(
    partkey     INT PRIMARY KEY,  -- 零件编号(主键)
    name        VARCHAR(55),      -- 零件名称
    mfgr        CHAR(25),         -- 制造厂
    brand       CHAR(10),         -- 品牌
    type        VARCHAR(25),      -- 零件类型
    size        INT,              -- 尺寸
    container   CHAR(10),         -- 包装
    retailprice DECIMAL(10, 2),   -- 零售价格
    comment     VARCHAR(23)       -- 备注
);

-- 5. 零件供应商联系表 PartSupp
CREATE TABLE PartSupp (
    partkey    INT,               -- 零件编号(外键,复合主键的一部分)
    suppkey    INT,               -- 供应商编号(外键,复合主键的一部分)
    availqty   INT,               -- 可用数量
    supplycost DECIMAL(10, 2),    -- 供应价格
    comment    VARCHAR(199),      -- 备注
    PRIMARY KEY (partkey, suppkey),                    -- 复合主键
    FOREIGN KEY (partkey) REFERENCES Part(partkey),
    FOREIGN KEY (suppkey) REFERENCES Supplier(suppkey)
);

-- 6. 顾客表 Customer
CREATE TABLE Customer (
    custkey    INT PRIMARY KEY,   -- 顾客编号(主键)
    name       VARCHAR(25),       -- 姓名
    address    VARCHAR(40),       -- 地址
    nationkey  INT,               -- 国籍编号(外键)
    phone      CHAR(15),          -- 电话
    acctbal    DECIMAL(10, 2),    -- 账户余额
    mktsegment CHAR(10),          -- 市场分区
    comment    VARCHAR(117),      -- 备注
    FOREIGN KEY (nationkey) REFERENCES Nation(nationkey)
);

-- 7. 订单表 Orders
CREATE TABLE Orders(
    orderkey      INT PRIMARY KEY,  -- 订单编号(主键)
    custkey       INT,              -- 顾客编号(外键)
    orderstatus   CHAR(1),          -- 订单状态
    totalprice    DECIMAL(10, 2),   -- 订单总金额
    orderdate     DATE,             -- 订单日期
    orderpriority CHAR(15),         -- 订单优先级别
    clerk         CHAR(15),         -- 记账员
    shippriority  INT,              -- 运输优先级别
    comment       VARCHAR(79),      -- 备注
    FOREIGN KEY (custkey) REFERENCES Customer(custkey)
);

-- 8. 订单明细表 Lineitem
CREATE TABLE Lineitem (
    orderkey     INT,              -- 订单编号(外键,复合主键的一部分)
    partkey      INT,              -- 零件编号(外键)
    suppkey      INT,              -- 供应商编号(外键)
    linenumber   INT,              -- 订单明细编号(复合主键的一部分)
    quantity     DECIMAL(10, 2),   -- 数量
    extendedprice DECIMAL(10, 2),  -- 订单明细价格
    discount     DECIMAL(10, 2),   -- 折扣
    tax          DECIMAL(10, 2),   -- 税率
    returnflag   CHAR(1),          -- 退货标记
    linestatus   CHAR(1),          -- 订单明细状态
    shipdate     DATE,             -- 装运日期
    commitdate   DATE,             -- 委托日期
    receiptdate  DATE,             -- 签收日期
    shipinstruct CHAR(25),         -- 装运说明
    shipmode     CHAR(10),         -- 装运方式
    comment      VARCHAR(44),      -- 备注
    PRIMARY KEY (orderkey, linenumber),                          -- 复合主键
    FOREIGN KEY (orderkey) REFERENCES Orders(orderkey),
    FOREIGN KEY (partkey, suppkey) REFERENCES PartSupp(partkey, suppkey)
);

-- 查看建表结果
SHOW TABLES;


-- ################ 第二部分：自由探索任务解题代码 ################
-- 步骤四：自由探索 - 数据操作

-- 【探索 1】数据插入：向 Region 插入新地区，再向 Nation 插入属于该地区的国家
INSERT INTO Region (regionkey, name, comment) VALUES (10, 'OCEANIA', 'Oceania region');
INSERT INTO Nation (nationkey, name, regionkey, comment)
VALUES (10, 'AUSTRALIA', 10, 'Located in Oceania');

-- 思考①：插入一个 regionkey 在 Region 中不存在的 Nation → 外键冲突 ERROR 1452
-- INSERT INTO Nation (nationkey, name, regionkey, comment)
-- VALUES (11, 'NOWHERE', 999, 'regionkey 不存在');

-- 思考②：插入与现有记录相同 regionkey 的 Region → 主键冲突 ERROR 1062
-- INSERT INTO Region (regionkey, name, comment) VALUES (10, 'DUPLICATE', 'PK 冲突');

-- 【探索 2】数据删除：尝试删除被 Nation 引用的 Region 记录
-- 先确认引用关系
SELECT * FROM Nation WHERE regionkey = 10;
-- 直接删除被引用记录 → 失败，外键约束保护（ERROR 1451）
-- DELETE FROM Region WHERE regionkey = 10;
-- 正确做法：先删除子表引用记录，再删除父表记录
DELETE FROM Nation WHERE regionkey = 10;
DELETE FROM Region WHERE regionkey = 10;

-- 【探索 3】综合操作：插入一个完整"购买"流程（Region → Nation → Customer → Orders → Lineitem）
-- 先准备被引用的基础数据（Region、Nation、Part、Supplier、PartSupp）
INSERT INTO Region (regionkey, name, comment) VALUES (99, 'TESTREGION', 'explore');
INSERT INTO Nation (nationkey, name, regionkey, comment) VALUES (99, 'TESTNATION', 99, 'explore');
INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment)
VALUES (9001, '测试供应商', '测试地址', 99, '138-0000-0000', 10000.00, 'explore');
INSERT INTO Part (partkey, name, mfgr, brand, type, size, container, retailprice, comment)
VALUES (9001, '测试零件', 'MFGR#9', 'BRAND#9', 'SMALL', 1, 'SM BOX', 10.00, 'explore');
INSERT INTO PartSupp (partkey, suppkey, availqty, supplycost, comment)
VALUES (9001, 9001, 100, 5.00, 'explore');

-- 步骤1：创建顾客 Customer
INSERT INTO Customer (custkey, name, address, nationkey, phone, acctbal, mktsegment, comment)
VALUES (9001, '测试顾客', '测试地址', 99, '139-0000-0000', 5000.00, 'BUILDING', 'explore');
-- 步骤2：为该顾客创建订单 Orders
INSERT INTO Orders (orderkey, custkey, orderstatus, totalprice, orderdate,
                    orderpriority, clerk, shippriority, comment)
VALUES (9001, 9001, 'O', 100.00, CURDATE(), '1-URGENT', 'Clerk#00', 0, 'explore');
-- 步骤3：为该订单创建订单明细 Lineitem
INSERT INTO Lineitem (orderkey, partkey, suppkey, linenumber, quantity, extendedprice,
                      discount, tax, returnflag, linestatus, shipdate, commitdate,
                      receiptdate, shipinstruct, shipmode, comment)
VALUES (9001, 9001, 9001, 1, 10, 100.00, 0, 0, 'N', 'O', CURDATE(), CURDATE(),
        CURDATE(), 'NONE', 'AIR', 'explore');

-- 验证完整购买链
SELECT C.name AS 顾客, O.orderkey AS 订单号, L.partkey AS 零件号, L.quantity AS 数量
FROM Customer C, Orders O, Lineitem L
WHERE C.custkey = O.custkey AND O.orderkey = L.orderkey AND C.custkey = 9001;

-- 结论：插入顺序必须遵循外键依赖（先父后子），与建表顺序一致；删除顺序相反。
