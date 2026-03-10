SELECT SYS_CONTEXT('USERENV','CON_NAME') AS container FROM DUAL;
SELECT NAME, OPEN_MODE FROM V$PDBS;
ALTER SESSION SET CONTAINER = XEPDB1;
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS container FROM DUAL;
CREATE ROLE role_manager;
CREATE ROLE role_pharmacist;
CREATE ROLE role_cashier;
CREATE ROLE role_customer;
GRANT SELECT ON proj_pharmacy.Pharmacy TO role_manager;
CREATE USER manager_user IDENTIFIED BY manager123;
GRANT CREATE SESSION TO manager_user;
GRANT role_manager TO manager_user;
CREATE USER manager_user IDENTIFIED BY manager1;
CREATE USER pharmacist_user IDENTIFIED BY pharm1;
CREATE USER cashier_user IDENTIFIED BY cashier1;
CREATE USER customer_user IDENTIFIED BY customer1;
GRANT CREATE SESSION TO manager_user;
GRANT CREATE SESSION TO pharmacist_user;
GRANT CREATE SESSION TO cashier_user;
GRANT CREATE SESSION TO customer_user;
GRANT role_manager TO manager_user;
GRANT role_pharmacist TO pharmacist_user;
GRANT role_cashier TO cashier_user;
GRANT role_customer TO customer_user;
SELECT username, account_status FROM dba_users
WHERE username IN ('MANAGER_USER','PHARMACIST_USER','CASHIER_USER','CUSTOMER_USER');
SELECT * FROM dba_role_privs
WHERE grantee IN ('MANAGER_USER','PHARMACIST_USER','CASHIER_USER','CUSTOMER_USER');
SELECT * FROM proj_pharmacy.Medicine;

