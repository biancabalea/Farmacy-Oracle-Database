ALTER SESSION SET CONTAINER = XEPDB1;

--stergere daca exista deja
BEGIN
   EXECUTE IMMEDIATE 'DROP USER manager_farmacie_1 CASCADE';
EXCEPTION
   WHEN OTHERS THEN NULL;
END;
/

--creare utilizator
CREATE USER manager_farmacie_1 IDENTIFIED BY ParolaManager1;

--drepturi de conectare
GRANT CONNECT, RESOURCE TO manager_farmacie_1;
GRANT UNLIMITED TABLESPACE TO manager_farmacie_1;