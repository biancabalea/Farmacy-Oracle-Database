SELECT SYS_CONTEXT('USERENV','CURRENT_USER') AS current_user FROM DUAL;
SELECT table_name FROM user_tables;
-- Manager
GRANT SELECT ON Medicine TO role_manager;
GRANT SELECT ON Stock TO role_manager;
GRANT SELECT ON Sale TO role_manager;
GRANT SELECT ON SaleLine TO role_manager;
GRANT SELECT ON Customer TO role_manager;

-- Farmacist
GRANT SELECT, UPDATE ON Medicine TO role_pharmacist;
GRANT SELECT, UPDATE ON Stock TO role_pharmacist;
GRANT INSERT, UPDATE ON Sale TO role_pharmacist;
GRANT INSERT ON SaleLine TO role_pharmacist;

-- Casier
GRANT INSERT ON Sale TO role_cashier;
GRANT INSERT ON SaleLine TO role_cashier;
GRANT SELECT ON Medicine TO role_cashier;

-- Client
GRANT SELECT ON Sale TO role_customer;
GRANT SELECT ON SaleLine TO role_customer;
GRANT SELECT ON Customer TO role_customer;

SELECT SYS_CONTEXT('USERENV','CURRENT_USER') AS current_user FROM DUAL;
SELECT table_name FROM user_tables;

