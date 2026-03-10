ALTER SESSION SET CONTAINER = XEPDB1;

--creare utilizator
CREATE USER farmacist_vanzator IDENTIFIED BY ParolaFarmacist123;

--acordare drept de conectare
GRANT CONNECT TO farmacist_vanzator;

--drept pentru utilizarea bazei de date
GRANT UNLIMITED TABLESPACE TO farmacist_vanzator;