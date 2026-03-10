--managerul poate sa vada angajatii de la farmacia1
CREATE OR REPLACE VIEW V_MANAGER_ANGAJATI_F1 AS
SELECT EmployeeID, Name, Position, HireDate
FROM EMPLOYEE
WHERE PharmacyID = 1;

--managerul poate sa vada medicamentele de la farmacia1
CREATE OR REPLACE VIEW V_MANAGER_STOC_F1 AS
SELECT M.Name, M.Category, S.QuantityOnHand, S.MinLevel, S.LastRestockDate
FROM STOCK S
JOIN MEDICINE M ON S.MedicineID = M.MedicineID
WHERE S.PharmacyID = 1;

--managerul poate sa vada vanzarile de la farmacia1
CREATE OR REPLACE VIEW V_MANAGER_VANZARI_F1 AS
SELECT SaleID, EmployeeID, CustomerID, SaleDate, TotalAmount, PaymentMethod
FROM SALE
WHERE PharmacyID = 1;

--managerul poate sa vada vanzarile de la farmacia1
CREATE OR REPLACE VIEW V_MANAGER_LINII_VANZARI_F1 AS
SELECT SL.*
FROM SALELINE SL
JOIN SALE S ON SL.SaleID = S.SaleID
WHERE S.PharmacyID = 1;