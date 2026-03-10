-- utilizatori pentru farmacia2
-- Manager Farmacia 2
CREATE USER manager_farmacie_2 IDENTIFIED BY ParolaManager2;
GRANT CONNECT, RESOURCE TO manager_farmacie_2;
GRANT CREATE SYNONYM TO manager_farmacie_2;

-- Farmacist Farmacia 2
CREATE USER farmacist_vanzator_2 IDENTIFIED BY ParolaFarmacist2;
GRANT CONNECT TO farmacist_vanzator_2;

-- utilizatori pentru farmacia3
-- Manager Farmacia 3
CREATE USER manager_farmacie_3 IDENTIFIED BY ParolaManager3;
GRANT CONNECT, RESOURCE TO manager_farmacie_3;
GRANT CREATE SYNONYM TO manager_farmacie_3;

-- Farmacist Farmacia 3
CREATE USER farmacist_vanzator_3 IDENTIFIED BY ParolaFarmacist3;
GRANT CONNECT TO farmacist_vanzator_3;

-- acordare drepturi manageri 2 si 3
GRANT SELECT ON PHARMACY TO manager_farmacie_2, manager_farmacie_3;
GRANT SELECT ON EMPLOYEE TO manager_farmacie_2, manager_farmacie_3;
GRANT SELECT ON MEDICINE TO manager_farmacie_2, manager_farmacie_3;
GRANT SELECT ON SALE TO manager_farmacie_2, manager_farmacie_3;
GRANT SELECT, UPDATE ON STOCK TO manager_farmacie_2, manager_farmacie_3;

-- acordare drepturi farmacisti 2 si 3
GRANT SELECT ON PHARMACY TO farmacist_vanzator_2, farmacist_vanzator_3;
GRANT SELECT ON MEDICINE TO farmacist_vanzator_2, farmacist_vanzator_3;
GRANT SELECT, UPDATE ON STOCK TO farmacist_vanzator_2, farmacist_vanzator_3;
GRANT SELECT, INSERT ON CUSTOMER TO farmacist_vanzator_2, farmacist_vanzator_3;
GRANT SELECT, INSERT ON PRESCRIPTION TO farmacist_vanzator_2, farmacist_vanzator_3;
GRANT SELECT, INSERT ON SALE TO farmacist_vanzator_2, farmacist_vanzator_3;
GRANT SELECT, INSERT ON SALELINE TO farmacist_vanzator_2, farmacist_vanzator_3;

-- acordare drepturi pe secvente pt id-uri noi
GRANT SELECT ON seq_sale_id TO farmacist_vanzator_2, farmacist_vanzator_3;
GRANT SELECT ON seq_saleline_id TO farmacist_vanzator_2, farmacist_vanzator_3;
GRANT SELECT ON seq_customer_id TO farmacist_vanzator_2, farmacist_vanzator_3;
GRANT SELECT ON seq_prescription_id TO farmacist_vanzator_2, farmacist_vanzator_3;

COMMIT;