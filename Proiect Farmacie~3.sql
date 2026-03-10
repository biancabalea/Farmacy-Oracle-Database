--drepturi de citire pentru farmacist
GRANT SELECT ON MEDICINE TO farmacist_vanzator;
GRANT SELECT ON STOCK TO farmacist_vanzator;
GRANT SELECT ON PHARMACY TO farmacist_vanzator;

--drepturi de scriere pentru farmacist
GRANT INSERT ON SALE TO farmacist_vanzator;
GRANT INSERT ON SALELINE TO farmacist_vanzator;
GRANT UPDATE ON STOCK TO farmacist_vanzator;

--drepturi pe secvente (sa poata genera id-uri noi la vanzare)
GRANT SELECT ON seq_sale_id TO farmacist_vanzator;
GRANT SELECT ON seq_saleline_id TO farmacist_vanzator;

COMMIT;

--drepturi de a crea bonuri pentru farmacist
GRANT INSERT, SELECT ON SALE TO farmacist_vanzator;
GRANT INSERT, SELECT ON SALELINE TO farmacist_vanzator;

--drepturi pentru a modifica stocul pentru farmacist
GRANT SELECT, UPDATE ON STOCK TO farmacist_vanzator;

--drepturi de a utiliza contoarele de id-uri
GRANT SELECT ON seq_sale_id TO farmacist_vanzator;
GRANT SELECT ON seq_saleline_id TO farmacist_vanzator;

COMMIT;

--drepturi pentru manager sa citeasca tabelul de vanzari
GRANT SELECT ON SALE TO manager_farmacie_1;

--drepturi pentru manager la liniile de vanzare
GRANT SELECT ON SALELINE TO manager_farmacie_1;

COMMIT;

--drepturi pentru farmacist sa adauge clienti noi
GRANT INSERT, SELECT ON CUSTOMER TO farmacist_vanzator;
GRANT SELECT ON seq_customer_id TO farmacist_vanzator;

--drepturi pentru manager sa refaca stocurile
GRANT SELECT, UPDATE ON STOCK TO manager_farmacie_1;
--drepturi pentru manager sa vada medicamentele
GRANT SELECT ON MEDICINE TO manager_farmacie_1; 

COMMIT;

--dreptul pentru farmacist de a introduce retetele
GRANT SELECT, INSERT ON PRESCRIPTION TO farmacist_vanzator;
GRANT SELECT ON seq_prescription_id TO farmacist_vanzator;

--drepturi pentru administrator de a adauga angajati si medicamente noi
GRANT INSERT, SELECT, UPDATE ON EMPLOYEE TO administrator_general;
GRANT INSERT, SELECT, UPDATE ON MEDICINE TO administrator_general;

COMMIT;

--drepturi ca farmacistul1 sa vada toate farmaciile
GRANT SELECT ON PHARMACY TO farmacist_vanzator;
--dreptul ca farmacistul1 sa vada stocurile din toate farmaciile
GRANT SELECT ON STOCK TO farmacist_vanzator;

--drepturi pentru administrator sa vada angajatii si farmaciile 
GRANT SELECT ON EMPLOYEE TO administrator_general;
GRANT SELECT ON PHARMACY TO administrator_general;

COMMIT;