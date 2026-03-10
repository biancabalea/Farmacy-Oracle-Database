-- Manager
GRANT SELECT ON proj_pharmacy.Medicine TO role_manager;
GRANT SELECT ON proj_pharmacy.Stock TO role_manager;
GRANT SELECT ON proj_pharmacy.Sale TO role_manager;
GRANT SELECT ON proj_pharmacy.SaleLine TO role_manager;
GRANT SELECT ON proj_pharmacy.Customer TO role_manager;

-- Farmacist
GRANT SELECT, UPDATE ON proj_pharmacy.Medicine TO role_pharmacist;
GRANT SELECT, UPDATE ON proj_pharmacy.Stock TO role_pharmacist;
GRANT INSERT, UPDATE ON proj_pharmacy.Sale TO role_pharmacist;
GRANT INSERT ON proj_pharmacy.SaleLine TO role_pharmacist;

-- Casier
GRANT INSERT ON proj_pharmacy.Sale TO role_cashier;
GRANT INSERT ON proj_pharmacy.SaleLine TO role_cashier;
GRANT SELECT ON proj_pharmacy.Medicine TO role_cashier;

-- Client
GRANT SELECT ON proj_pharmacy.Sale TO role_customer;
GRANT SELECT ON proj_pharmacy.SaleLine TO role_customer;
GRANT SELECT ON proj_pharmacy.Customer TO role_customer;

SELECT grantee, privilege, table_name FROM dba_tab_privs
WHERE owner = 'PROJ_PHARMACY'
ORDER BY grantee;

-- Managerul si farmacistul pot vedea stocurile
GRANT SELECT ON proj_pharmacy.v_stock_overview TO role_manager;
GRANT SELECT ON proj_pharmacy.v_stock_overview TO role_pharmacist;

-- Managerul poate vedea vanzarile
GRANT SELECT ON proj_pharmacy.v_sales_summary TO role_manager;

-- Clientul poate vedea ce a cumparat
GRANT SELECT ON proj_pharmacy.v_customer_sales TO role_customer;

