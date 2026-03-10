-- 1. Treci din container-ul "Root" în cel "Pluggabil" (XEPDB1 este numele standard în XE)
ALTER SESSION SET CONTAINER = XEPDB1;

-- 2. Acum, comanda de creare a utilizatorului va func?iona
CREATE USER farmacie_proiect IDENTIFIED BY Bianca123;

-- 3. Acum, ?i comanda GRANT va func?iona
GRANT CONNECT, RESOURCE, DBA TO farmacie_proiect;