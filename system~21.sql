ALTER SESSION SET CONTAINER = XEPDB1;

--stergem daca exista deja utilizatorul
BEGIN
   EXECUTE IMMEDIATE 'DROP USER administrator_general CASCADE';
EXCEPTION
   WHEN OTHERS THEN
      NULL; 
END;
/

--creare utilizator 
CREATE USER administrator_general IDENTIFIED BY ParolaAdmin123;

--acordare drepturi
GRANT CONNECT, RESOURCE TO administrator_general;
GRANT UNLIMITED TABLESPACE TO administrator_general;