--Managerul poate vedea tabelul Angajati
GRANT SELECT ON EMPLOYEE TO manager_farmacie_1;

--Poate vedea tabelul Farmacii
GRANT SELECT ON PHARMACY TO manager_farmacie_1;

--Poate vedea vanzarile
GRANT SELECT ON SALE TO manager_farmacie_1;

COMMIT;