SELECT
    proj_pharmacy.pharmacy.pharmacyid,
    proj_pharmacy.sale.employeeid,
    proj_pharmacy.sale.customerid,
    proj_pharmacy.sale.saledate,
    proj_pharmacy.pharmacy.name,
    proj_pharmacy.pharmacy.address
FROM
         proj_pharmacy.pharmacy
    INNER JOIN proj_pharmacy.sale ON proj_pharmacy.sale.pharmacyid = proj_pharmacy.pharmacy.pharmacyid,
    proj_pharmacy.employee employee1