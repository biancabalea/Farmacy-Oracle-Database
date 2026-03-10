--acordare toate drepturile pentru administrator pe toate tabelele
GRANT SELECT, INSERT, UPDATE, DELETE ON PHARMACY TO administrator_general;
GRANT SELECT, INSERT, UPDATE, DELETE ON EMPLOYEE TO administrator_general;
GRANT SELECT, INSERT, UPDATE, DELETE ON CUSTOMER TO administrator_general;
GRANT SELECT, INSERT, UPDATE, DELETE ON MEDICINE TO administrator_general;
GRANT SELECT, INSERT, UPDATE, DELETE ON PRESCRIPTION TO administrator_general;
GRANT SELECT, INSERT, UPDATE, DELETE ON STOCK TO administrator_general;
GRANT SELECT, INSERT, UPDATE, DELETE ON SALE TO administrator_general;
GRANT SELECT, INSERT, UPDATE, DELETE ON SALELINE TO administrator_general;

--drepturi pentru a folosi secventele (pentru a genera id-uri noi)
GRANT SELECT ON seq_pharmacy_id TO administrator_general;
GRANT SELECT ON seq_customer_id TO administrator_general;
GRANT SELECT ON seq_medicine_id TO administrator_general;
GRANT SELECT ON seq_prescription_id TO administrator_general;
GRANT SELECT ON seq_employee_id TO administrator_general;
GRANT SELECT ON seq_stock_id TO administrator_general;
GRANT SELECT ON seq_sale_id TO administrator_general;
GRANT SELECT ON seq_saleline_id TO administrator_general;