--creare secvente pt toate cheile primare
CREATE SEQUENCE seq_pharmacy_id START WITH 10;
CREATE SEQUENCE seq_customer_id START WITH 110;
CREATE SEQUENCE seq_medicine_id START WITH 510;
CREATE SEQUENCE seq_prescription_id START WITH 710;
CREATE SEQUENCE seq_employee_id START WITH 210;
CREATE SEQUENCE seq_stock_id START WITH 310;
CREATE SEQUENCE seq_sale_id START WITH 1010;
CREATE SEQUENCE seq_saleline_id START WITH 1110;

--creare vederile de care are nevoie farmacistul
CREATE VIEW V_FARMACIST_CAUTARE_MEDICAMENT AS
SELECT Name, Category, Manufacturer, Price
FROM MEDICINE;

CREATE VIEW V_FARMACIST_VERIFICARE_STOC AS
SELECT M.Name, P.Name AS Farmacie, S.QuantityOnHand
FROM STOCK S
JOIN MEDICINE M ON S.MedicineID = M.MedicineID
JOIN PHARMACY P ON S.PharmacyID = P.PharmacyID;

--drepturi pt farmacist sa citesca medicamentele, stocurile, clientii, retele
GRANT SELECT ON V_FARMACIST_CAUTARE_MEDICAMENT TO farmacist_vanzator;
GRANT SELECT ON V_FARMACIST_VERIFICARE_STOC TO farmacist_vanzator;
GRANT SELECT ON CUSTOMER TO farmacist_vanzator;
GRANT SELECT ON PRESCRIPTION TO farmacist_vanzator;

--drepturi pt farmacist sa adauge
GRANT INSERT ON CUSTOMER TO farmacist_vanzator;
GRANT INSERT ON PRESCRIPTION TO farmacist_vanzator;
GRANT INSERT ON SALE TO farmacist_vanzator;
GRANT INSERT ON SALELINE TO farmacist_vanzator;

--drepturi pt farmacist sa foloseasca secventele pt a genera id-uri noi
GRANT SELECT ON seq_customer_id TO farmacist_vanzator;
GRANT SELECT ON seq_prescription_id TO farmacist_vanzator;
GRANT SELECT ON seq_sale_id TO farmacist_vanzator;
GRANT SELECT ON seq_saleline_id TO farmacist_vanzator;