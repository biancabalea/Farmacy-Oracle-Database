CREATE OR REPLACE VIEW v_stock_overview AS
SELECT p.Name       AS Pharmacy,
       m.Name       AS Medicine,
       s.QuantityOnHand,
       s.MinLevel,
       s.LastRestockDate
FROM Stock s
JOIN Pharmacy p ON p.PharmacyID = s.PharmacyID
JOIN Medicine m ON m.MedicineID = s.MedicineID;

CREATE OR REPLACE VIEW v_sales_summary AS
SELECT s.SaleID,
       p.Name       AS Pharmacy,
       e.Name       AS Employee,
       s.SaleDate,
       s.TotalAmount,
       s.PaymentMethod
FROM Sale s
JOIN Pharmacy p ON p.PharmacyID = s.PharmacyID
JOIN Employee e ON e.EmployeeID = s.EmployeeID;

CREATE OR REPLACE VIEW v_customer_sales AS
SELECT c.CustomerID,
       c.Name        AS CustomerName,
       s.SaleID,
       s.SaleDate,
       s.TotalAmount,
       s.PaymentMethod
FROM Customer c
JOIN Sale s ON s.CustomerID = c.CustomerID;
