--acordare drepturi pentru manager la vederi
GRANT SELECT ON V_MANAGER_ANGAJATI_F1 TO manager_farmacie_1;
GRANT SELECT ON V_MANAGER_STOC_F1 TO manager_farmacie_1;
GRANT SELECT ON V_MANAGER_VANZARI_F1 TO manager_farmacie_1;
GRANT SELECT ON V_MANAGER_LINII_VANZARI_F1 TO manager_farmacie_1;

--drepturi pt manager sa modifice stocul prin vedere
GRANT UPDATE(QuantityOnHand) ON V_MANAGER_STOC_F1 TO manager_farmacie_1;

--drepturi manager la medicamente, clienti, retete
GRANT SELECT ON MEDICINE TO manager_farmacie_1;
GRANT SELECT ON CUSTOMER TO manager_farmacie_1;
GRANT SELECT ON PRESCRIPTION TO manager_farmacie_1;