ALTER TABLE Customer ADD COLUMN city VARCHAR(50);
ALTER TABLE Customer ADD COLUMN street VARCHAR(100);
ALTER TABLE Customer ADD COLUMN building VARCHAR(10);

UPDATE Customer SET city = split_part(Address,',', 1);
UPDATE Customer SET street = split_part((split_part(address, ', ', 2)),' ', 1);
UPDATE Customer SET building = split_part((split_part(address, ', ', 2)),' ', 2);

ALTER TABLE Customer ALTER COLUMN city SET NOT NULL;
ALTER TABLE Customer ALTER COLUMN street SET NOT NULL;
ALTER TABLE Customer ALTER COLUMN building SET NOT NULL;

ALTER TABLE Customer DROP COLUMN address;
ALTER TABLE Orders DROP COLUMN totalamount;

CREATE VIEW OrderTotals AS
SELECT o.OrderID, o.CustomerID, o.OrderDate, SUM(PriceAtOrder * Quantity) AS totalamount
FROM Orders o
JOIN itemquantity iq ON iq.orderid = o.orderid
GROUP BY o.OrderID;