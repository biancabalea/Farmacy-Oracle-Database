--tabelul PHARMACY
CREATE TABLE PHARMACY (
    PharmacyID NUMBER(10) PRIMARY KEY,
    Name VARCHAR2(100),
    Address VARCHAR2(255),
    Phone VARCHAR2(20)
);

--tabelul CUSTOMER
CREATE TABLE CUSTOMER (
    CustomerID NUMBER(10) PRIMARY KEY,
    Name VARCHAR2(100),
    DOB DATE,
    Phone VARCHAR2(20),
    Identifier VARCHAR2(50)
);

--tabelul MEDICINE
CREATE TABLE MEDICINE (
    MedicineID NUMBER(10) PRIMARY KEY,
    Name VARCHAR2(100),
    Category VARCHAR2(100),
    Manufacturer VARCHAR2(100),
    Price NUMBER(10, 2) 
);

--tabelul PRESCRIPTION
CREATE TABLE PRESCRIPTION (
    PrescriptionID NUMBER(10) PRIMARY KEY,
    DoctorName VARCHAR2(100),
    IssueDate DATE,
    ExpirationDate DATE,
    PatientName VARCHAR2(100),
    PrescriptionNumber VARCHAR2(50)
);
--tabelul EMPLOYEE (depinde de PHARMACY)
CREATE TABLE EMPLOYEE (
    EmployeeID NUMBER(10) PRIMARY KEY,
    PharmacyID NUMBER(10) REFERENCES PHARMACY(PharmacyID), 
    Name VARCHAR2(100),
    Position VARCHAR2(100),
    HireDate DATE
);

--tabelul STOCK (depinde de PHARMACY si MEDICINE)
CREATE TABLE STOCK (
    StockID NUMBER(10) PRIMARY KEY,
    PharmacyID NUMBER(10) REFERENCES PHARMACY(PharmacyID),
    MedicineID NUMBER(10) REFERENCES MEDICINE(MedicineID), 
    QuantityOnHand NUMBER(10),
    MinLevel NUMBER(10),
    LastRestockDate DATE
);

--tabelul SALE (depinde de PHARMACY, EMPLOYEE, CUSTOMER)
CREATE TABLE SALE (
    SaleID NUMBER(10) PRIMARY KEY,
    PharmacyID NUMBER(10) REFERENCES PHARMACY(PharmacyID),       
    EmployeeID NUMBER(10) REFERENCES EMPLOYEE(EmployeeID),    
    CustomerID NUMBER(10) REFERENCES CUSTOMER(CustomerID),     
    SaleDate TIMESTAMP, 
    TotalAmount NUMBER(10, 2),
    PaymentMethod VARCHAR2(50)
);

--tabelul SALELINE (depinde de SALE, MEDICINE, PRESCRIPTION)
CREATE TABLE SALELINE (
    SaleLineID NUMBER(10) PRIMARY KEY,
    SaleID NUMBER(10) REFERENCES SALE(SaleID),                   
    MedicineID NUMBER(10) REFERENCES MEDICINE(MedicineID),        
    Quantity NUMBER(10),
    UnitPrice NUMBER(10, 2),
    LineTotal NUMBER(10, 2),
    PrescriptionID NUMBER(10) REFERENCES PRESCRIPTION(PrescriptionID) 
);
--adaugare in tabelele parinte
INSERT INTO PHARMACY (PharmacyID, Name, Address, Phone) 
VALUES (1, 'Farmacia Tei', 'Bd. Unirii Nr. 10', '021-123456');

INSERT INTO PHARMACY (PharmacyID, Name, Address, Phone) 
VALUES (2, 'Catena Drumul Taberei', 'Str. Principala Nr. 5', '021-987654');

INSERT INTO CUSTOMER (CustomerID, Name, DOB, Phone, Identifier) 
VALUES (101, 'Ion Popescu', TO_DATE('1980-05-15', 'YYYY-MM-DD'), '0722-111222', '1800515123456');

INSERT INTO MEDICINE (MedicineID, Name, Category, Manufacturer, Price) 
VALUES (501, 'Nurofen', 'Anti-inflamator', 'Reckitt', 25.50);

INSERT INTO MEDICINE (MedicineID, Name, Category, Manufacturer, Price) 
VALUES (502, 'Paracetamol', 'Analgezic', 'Zentiva', 5.00);

INSERT INTO PRESCRIPTION (PrescriptionID, DoctorName, IssueDate, ExpirationDate, PatientName, PrescriptionNumber)
VALUES (701, 'Dr. Vasile', SYSDATE - 2, SYSDATE + 30, 'Ion Popescu', 'RX12345');

--adaugare in tabelele copil
INSERT INTO EMPLOYEE (EmployeeID, PharmacyID, Name, Position, HireDate) 
VALUES (201, 1, 'Ana Ionescu', 'Farmacist', TO_DATE('2020-01-10', 'YYYY-MM-DD'));

INSERT INTO STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel) 
VALUES (301, 1, 501, 100, 20); -- Nurofen la Farmacia Tei

INSERT INTO STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel) 
VALUES (302, 1, 502, 200, 50); -- Paracetamol la Farmacia Tei

INSERT INTO STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel) 
VALUES (303, 2, 501, 50, 10); -- Nurofen la Catena

--simulare vanzare
INSERT INTO SALE (SaleID, PharmacyID, EmployeeID, CustomerID, SaleDate, TotalAmount, PaymentMethod) 
VALUES (1001, 1, 201, 101, SYSTIMESTAMP, 30.50, 'Card');

--adaugare linie vanzare 
INSERT INTO SALELINE (SaleLineID, SaleID, MedicineID, Quantity, UnitPrice, LineTotal, PrescriptionID)
VALUES (1101, 1001, 501, 1, 25.50, 25.50, NULL); 

INSERT INTO SALELINE (SaleLineID, SaleID, MedicineID, Quantity, UnitPrice, LineTotal, PrescriptionID)
VALUES (1102, 1001, 502, 1, 5.00, 5.00, NULL); 

--adaugare inca o farmacie
INSERT INTO PHARMACY (PharmacyID, Name, Address, Phone) 
VALUES (3, 'HelpNet Victoriei', 'Calea Victoriei Nr. 100', '021-555444');

--adaugare mai multi angajati
INSERT INTO EMPLOYEE (EmployeeID, PharmacyID, Name, Position, HireDate) 
VALUES (202, 2, 'Mihai Georgescu', 'Asistent Farmacist', TO_DATE('2021-03-15', 'YYYY-MM-DD'));

INSERT INTO EMPLOYEE (EmployeeID, PharmacyID, Name, Position, HireDate) 
VALUES (203, 3, 'Elena Dinu', 'Farmacist Sef', TO_DATE('2019-06-01', 'YYYY-MM-DD'));

--adaugare mai multi clienti
INSERT INTO CUSTOMER (CustomerID, Name, DOB, Phone, Identifier) 
VALUES (102, 'Maria Vasilescu', TO_DATE('1995-11-20', 'YYYY-MM-DD'), '0744-333444', '2951120123457');

INSERT INTO CUSTOMER (CustomerID, Name, DOB, Phone, Identifier) 
VALUES (103, 'Andrei Stan', TO_DATE('1973-02-05', 'YYYY-MM-DD'), '0766-555666', '1730205123458');

--adaugare mai multe medicamente
INSERT INTO MEDICINE (MedicineID, Name, Category, Manufacturer, Price) 
VALUES (503, 'Vitamina C', 'Suplimente', 'Zentiva', 15.00);

INSERT INTO MEDICINE (MedicineID, Name, Category, Manufacturer, Price) 
VALUES (504, 'Augmentin', 'Antibiotic', 'GSK', 45.00); --necesita reteta

--adaugare stocuri pt noile farmacii
INSERT INTO STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel) 
VALUES (304, 2, 502, 150, 30); -- Paracetamol la Catena

INSERT INTO STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel) 
VALUES (305, 3, 501, 60, 15); -- Nurofen la HelpNet

INSERT INTO STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel) 
VALUES (306, 3, 503, 300, 50); -- Vitamina C la HelpNet

INSERT INTO STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel) 
VALUES (307, 1, 504, 50, 10); -- Augmentin la Farmacia Tei

INSERT INTO STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel) 
VALUES (308, 2, 504, 40, 10); -- Augmentin la Catena

INSERT INTO STOCK (StockID, PharmacyID, MedicineID, QuantityOnHand, MinLevel) 
VALUES (309, 1, 503, 200, 50); -- Vitamina C la Farmacia Tei

--adaugare reteta pt Augumentin
INSERT INTO PRESCRIPTION (PrescriptionID, DoctorName, IssueDate, ExpirationDate, PatientName, PrescriptionNumber)
VALUES (702, 'Dr. Ionescu', SYSDATE - 1, SYSDATE + 10, 'Maria Vasilescu', 'RX98765');

--o vanzare la farmacia2
INSERT INTO SALE (SaleID, PharmacyID, EmployeeID, CustomerID, SaleDate, TotalAmount, PaymentMethod) 
VALUES (1002, 2, 202, 103, SYSTIMESTAMP - 1, 15.00, 'Cash');

--linia pentru vanzarea 1002
INSERT INTO SALELINE (SaleLineID, SaleID, MedicineID, Quantity, UnitPrice, LineTotal, PrescriptionID)
VALUES (1103, 1002, 503, 1, 15.00, 15.00, NULL);

--vanzare la farmacia1 cu reteta
INSERT INTO SALE (SaleID, PharmacyID, EmployeeID, CustomerID, SaleDate, TotalAmount, PaymentMethod) 
VALUES (1003, 1, 201, 102, SYSTIMESTAMP, 45.00, 'Card');

--linia pt vanzarea 1003 cu reteta
INSERT INTO SALELINE (SaleLineID, SaleID, MedicineID, Quantity, UnitPrice, LineTotal, PrescriptionID)
VALUES (1104, 1003, 504, 1, 45.00, 45.00, 702); 

--o vanzare la farmacia3
INSERT INTO SALE (SaleID, PharmacyID, EmployeeID, CustomerID, SaleDate, TotalAmount, PaymentMethod) 
VALUES (1004, 3, 203, 101, SYSTIMESTAMP, 20.00, 'Card');

--linia pentru vanzarea 1004
INSERT INTO SALELINE (SaleLineID, SaleID, MedicineID, Quantity, UnitPrice, LineTotal, PrescriptionID)
VALUES (1105, 1004, 502, 2, 5.00, 10.00, NULL);

--actualizare linia pt vanzarea 1004
INSERT INTO SALELINE (SaleLineID, SaleID, MedicineID, Quantity, UnitPrice, LineTotal, PrescriptionID)
VALUES (1106, 1004, 503, 1, 15.00, 15.00, NULL); 
UPDATE SALE
SET TotalAmount = 25.00
WHERE SaleID = 1004;

COMMIT;