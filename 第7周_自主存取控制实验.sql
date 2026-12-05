-- ============================================================
-- 第 7 周  实验 6：实验4.1 自主存取控制实验
-- 来源：第七周.pdf
-- 第一部分：PDF 所给完整代码（用户/角色/权限的完整流程）
-- 第二部分：自由探索任务（3 题）解题代码
-- 注意：本实验须用 root 或具有同等高权限的用户登录 MySQL
-- 场景：企业含采购、销售、客户管理三个部门
-- ============================================================

-- ################ 第一部分：PDF 所给完整代码 ################

-- ---------- (1) 创建用户 ----------
-- 创建经理用户
CREATE USER 'david'@'localhost' IDENTIFIED BY '123456';
CREATE USER 'tom'@'localhost' IDENTIFIED BY '123456';
CREATE USER 'kathy'@'localhost' IDENTIFIED BY '123456';
-- 授予经理创建用户和角色的权限（WITH GRANT OPTION 允许转授）
GRANT CREATE USER, ROLE_ADMIN ON *.* TO 'david'@'localhost' WITH GRANT OPTION;
GRANT CREATE USER, ROLE_ADMIN ON *.* TO 'tom'@'localhost' WITH GRANT OPTION;
GRANT CREATE USER, ROLE_ADMIN ON *.* TO 'kathy'@'localhost' WITH GRANT OPTION;

-- 创建职员用户
CREATE USER 'jeffery'@'localhost' IDENTIFIED BY '123456';
CREATE USER 'jane'@'localhost' IDENTIFIED BY '123456';
CREATE USER 'mike'@'localhost' IDENTIFIED BY '123456';

-- 授予所有新用户登录和使用 TPCH 数据库的基本权限
GRANT USAGE ON *.* TO 'david'@'localhost', 'tom'@'localhost', 'kathy'@'localhost',
    'jeffery'@'localhost', 'jane'@'localhost', 'mike'@'localhost';
GRANT ALL PRIVILEGES ON `tpch`.* TO 'david'@'localhost', 'tom'@'localhost', 'kathy'@'localhost';
FLUSH PRIVILEGES;

-- ---------- (2) 创建角色并分配权限 ----------
CREATE ROLE 'purchase_employee', 'purchase_manager', 'sale_employee',
            'sale_manager', 'customer_employee', 'customer_manager';

-- ① 采购部
-- 职员：对采购相关表有查询和插入权限
GRANT SELECT, INSERT ON tpch.Part TO 'purchase_employee';
GRANT SELECT, INSERT ON tpch.Supplier TO 'purchase_employee';
GRANT SELECT, INSERT ON tpch.PartSupp TO 'purchase_employee';
-- 经理：本部门所有权限 + 可查询其他部门信息
GRANT ALL ON tpch.Part TO 'purchase_manager';
GRANT ALL ON tpch.Supplier TO 'purchase_manager';
GRANT ALL ON tpch.PartSupp TO 'purchase_manager';
GRANT SELECT ON tpch.Orders TO 'purchase_manager';
GRANT SELECT ON tpch.Lineitem TO 'purchase_manager';
GRANT SELECT ON tpch.Customer TO 'purchase_manager';

-- ② 销售部
GRANT SELECT, INSERT ON tpch.Orders TO 'sale_employee';
GRANT SELECT, INSERT ON tpch.Lineitem TO 'sale_employee';
GRANT ALL ON tpch.Orders TO 'sale_manager';
GRANT ALL ON tpch.Lineitem TO 'sale_manager';
GRANT SELECT ON tpch.Part TO 'sale_manager';
GRANT SELECT ON tpch.Customer TO 'sale_manager';

-- ③ 客户管理部
GRANT SELECT, INSERT ON tpch.Customer TO 'customer_employee';
GRANT SELECT, INSERT ON tpch.Nation TO 'customer_employee';
GRANT SELECT, INSERT ON tpch.Region TO 'customer_employee';
GRANT ALL ON tpch.Customer TO 'customer_manager';
GRANT ALL ON tpch.Nation TO 'customer_manager';
GRANT ALL ON tpch.Region TO 'customer_manager';
GRANT SELECT ON tpch.Orders TO 'customer_manager';

-- ---------- (3) 给用户分配角色 ----------
-- 经理分配角色，WITH ADMIN OPTION 允许转授给本部门其他人
GRANT 'purchase_manager' TO 'david'@'localhost' WITH ADMIN OPTION;
GRANT 'sale_manager' TO 'tom'@'localhost' WITH ADMIN OPTION;
GRANT 'customer_manager' TO 'kathy'@'localhost' WITH ADMIN OPTION;
-- 职员分配角色
GRANT 'purchase_employee' TO 'jeffery'@'localhost';
GRANT 'sale_employee' TO 'jane'@'localhost';
GRANT 'customer_employee' TO 'mike'@'localhost';
-- 激活默认角色（登录后立即生效）
SET DEFAULT ROLE ALL TO 'david'@'localhost', 'tom'@'localhost', 'kathy'@'localhost',
    'jeffery'@'localhost', 'jane'@'localhost', 'mike'@'localhost';
FLUSH PRIVILEGES;

-- ---------- (4) 回收权限 ----------
REVOKE 'customer_employee' FROM 'mike'@'localhost';
FLUSH PRIVILEGES;

-- ---------- (5) 验证权限分配（以相应用户身份登录后执行） ----------
-- 以采购经理 david 登录：
--   SELECT * FROM Part LIMIT 10;      -- 应该成功
--   DELETE FROM Orders WHERE orderkey = 1001;  -- 应该失败（只有查询权限）
-- 以客户部职员 mike 登录（角色被回收后）：
--   SELECT * FROM Customer LIMIT 10;  -- 应该失败（角色已回收）


-- ################ 第二部分：自由探索任务解题代码（3 题） ################

-- 1. 重新以 root 用户登录，将 customer_employee 角色重新授予 mike
--    以 root 执行：
GRANT 'customer_employee' TO 'mike'@'localhost';
SET DEFAULT ROLE ALL TO 'mike'@'localhost';
FLUSH PRIVILEGES;
-- 验证：以 mike 登录执行 SELECT * FROM Customer LIMIT 10; 应成功

-- 2. 以采购经理 david 登录，尝试将 purchase_manager 角色授予采购员 jeffery
--    （david 被授予角色时带 WITH ADMIN OPTION，因此可以转授）
--    以 david 执行：
GRANT 'purchase_manager' TO 'jeffery'@'localhost';
FLUSH PRIVILEGES;
-- WITH ADMIN OPTION 的作用：被授权者可以把该角色再授予其他用户，
-- 便于部门经理自行管理下属权限，而无需 root 介入。
-- 验证：以 jeffery 登录查询 Part/Supplier/PartSupp 应成功。

-- 3. 设计并创建新角色 auditor（审计员），对所有表只有 SELECT 权限；
--    创建新用户 audit_user 并授予该角色（以 root 执行）
CREATE ROLE IF NOT EXISTS 'auditor';
GRANT SELECT ON tpch.* TO 'auditor';
CREATE USER IF NOT EXISTS 'audit_user'@'localhost' IDENTIFIED BY '123456';
GRANT 'auditor' TO 'audit_user'@'localhost';
SET DEFAULT ROLE 'auditor' TO 'audit_user'@'localhost';
FLUSH PRIVILEGES;
-- 验证：
SHOW GRANTS FOR 'auditor';
SHOW GRANTS FOR 'audit_user'@'localhost';
-- 以 audit_user 登录：SELECT * FROM Part LIMIT 5; 应成功；INSERT/UPDATE/DELETE 应失败
