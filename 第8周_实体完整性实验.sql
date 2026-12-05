-- ============================================================
-- 第 8 周  实验 7：实验5.1 实体完整性实验
-- 来源：第八周.pdf
-- 第一部分：PDF 所给完整代码（7 个任务）
-- 第二部分：自由探索思考题（2 题）解题代码
-- 说明：因 TPCH 主库表已存在且受外键约束，本实验新建 TPCH_Test 数据库
-- ============================================================

-- ################ 第一部分：PDF 所给完整代码 ################

-- 新建实验数据库
CREATE DATABASE TPCH_Test CHARACTER SET utf8mb4;
USE TPCH_Test;

-- (1) 创建表时定义实体完整性（列级）
-- 注意：MySQL 列级 PRIMARY KEY 不能指定约束名；书上带 CONSTRAINT 的列级写法
--      仅被 PostgreSQL/SQL Server 支持，此处修正为 MySQL 可执行形式
CREATE TABLE Supplier(
    suppkey  INTEGER PRIMARY KEY,   -- 列级实体完整性
    name     CHAR(25),
    address  VARCHAR(40),
    nationkey INTEGER,
    phone    CHAR(15),
    acctbal  REAL,
    comment  VARCHAR(101)
);

-- (2) 创建表时定义实体完整性（表级，可显式命名）
CREATE TABLE Supplier_TblLevel (
    suppkey  INTEGER,
    name     CHAR(25),
    address  VARCHAR(40),
    nationkey INTEGER,
    phone    CHAR(15),
    acctbal  REAL,
    comment  VARCHAR(101),
    CONSTRAINT PK_supplier PRIMARY KEY (suppkey)   -- 表级实体完整性，可命名
);

-- (3) 创建表后定义实体完整性（先建表，再 ALTER 添加主键）
CREATE TABLE Supplier_After (
    suppkey  INTEGER,
    name     CHAR(25),
    address  VARCHAR(40),
    nationkey INTEGER,
    phone    CHAR(15),
    acctbal  REAL,
    comment  VARCHAR(101)
);
ALTER TABLE Supplier_After
ADD CONSTRAINT PK_Supplier PRIMARY KEY (suppkey);

-- (4) 主码由多个属性组成（复合主键，必须定义在表级）
CREATE TABLE PartSupp (
    partkey    INTEGER,
    suppkey    INTEGER,
    availqty   INTEGER,
    supplycost REAL,
    comment    VARCHAR(199),
    PRIMARY KEY (partkey, suppkey)   -- 复合主键
);

-- (5) 有多个候选码时定义实体完整性
-- nationkey 与 name 都是候选码，选 nationkey 作主码，name 上加唯一性约束
CREATE TABLE nation (
    nationkey INTEGER PRIMARY KEY,
    name      CHAR(25) UNIQUE,
    regionkey INTEGER,
    comment   VARCHAR(152)
);

-- (6) 删除实体完整性：删除 nation 的主码
ALTER TABLE nation DROP PRIMARY KEY;

-- (7) 增加两条相同记录，验证实体完整性是否起作用
INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment)
VALUES (11, 'test1', 'test1', 101, '12345678', 0.0, 'test1');
-- 第二条记录主键相同 → 违反实体完整性，操作失败（ERROR 1062）
-- INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment)
-- VALUES (11, 'test2', 'test2', 102, '23456789', 0.0, 'test2');
SELECT * FROM Supplier;


-- ################ 第二部分：自由探索思考题解题代码 ################

-- 【思考题 1】所有列级完整性约束都可以改写为表级完整性约束，
--             而表级完整性约束不一定能改写成列级完整性约束。举例说明。
--
-- 答：（a）列级 → 表级（都可以改写）：
--   列级：suppkey INTEGER PRIMARY KEY
--   表级：suppkey INTEGER, CONSTRAINT PK_supplier PRIMARY KEY (suppkey)
--   列级 NOT NULL / UNIQUE / CHECK 也能改写为表级同名约束。
--
-- （b）表级 → 列级（不一定能改写）：
--   ① 复合主键（多属性主码）只能定义在表级，无法写成列级：
--      PRIMARY KEY (partkey, suppkey)   -- 不能写成某个列的列级约束
--   ② 表级命名约束无法直接对应到列级：MySQL 列级 PRIMARY KEY 不允许写
--      CONSTRAINT PK_xxx；而表级可以显式命名。
--   ③ 涉及多列的外键、CHECK（如 CHECK (a > b)）也只能定义在表级。

-- 【思考题 2】什么情况下会违反实体完整性约束，DBMS 将做何种违约处理？用实验验证。
--
-- 答：当插入或修改记录时，主键取值为 NULL 或与已有记录的主键重复时，
--     即违反实体完整性约束。DBMS 的处理是【拒绝执行】该操作并报错。
-- 实验验证如下（以 Supplier 表为例，已存在 suppkey=11 的记录）：

-- 验证①：插入重复主键 → ERROR 1062 Duplicate entry '11' for key 'PRIMARY'
-- INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment)
-- VALUES (11, 'dups', 'dups', 102, '23456789', 0.0, 'dups');

-- 验证②：主键设为 NULL → ERROR 1048 Column 'suppkey' cannot be null
-- INSERT INTO Supplier (suppkey, name, address, nationkey, phone, acctbal, comment)
-- VALUES (NULL, 'nullpk', 'addr', 102, '23456789', 0.0, 'nullpk');

-- 验证③：将已有记录主键改为与其他记录重复 → ERROR 1062
-- UPDATE Supplier SET suppkey = 11 WHERE name = 'test1';  -- 若已有其他 suppkey=11

-- 结果观察：上述操作均被 DBMS 拒绝，表中数据保持不变，从而保证了实体完整性。
SELECT * FROM Supplier;
