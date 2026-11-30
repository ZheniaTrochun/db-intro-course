SELECT table_name, column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = 'public'
ORDER BY table_name, ordinal_position;


SELECT tc.table_name, tc.constraint_name, tc.constraint_type, kcu.column_name,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name
FROM information_schema.table_constraints tc
LEFT JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.table_schema = kcu.table_schema
LEFT JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_name = ccu.constraint_name
    AND tc.table_schema = ccu.table_schema
WHERE tc.table_schema = 'public'
ORDER BY tc.table_name, tc.constraint_type, tc.constraint_name;


SELECT o.OrderID, o.TotalAmount,
    COALESCE(SUM(oi.Quantity * oi.UnitPrice), 0) AS CalculatedTotal
FROM Orders o
LEFT JOIN OrderItem oi
    ON o.OrderID = oi.OrderID
GROUP BY o.OrderID, o.TotalAmount
ORDER BY o.OrderID;


SELECT o.OrderID, o.TotalAmount, p.Amount, p.PaymentMethod, p.PaymentStatus
FROM Orders o
JOIN Payment p
    ON o.OrderID = p.OrderID
ORDER BY o.OrderID;


SELECT OrderID, DishID,
    COUNT(*) AS RepeatedCount
FROM OrderItem
GROUP BY OrderID, DishID
HAVING COUNT(*) > 1;


SELECT r.Name AS RestaurantName, c.Name AS CategoryName, d.Name AS DishName
FROM Restaurant r
JOIN Category c
    ON r.RestaurantID = c.RestaurantID
JOIN Dish d
    ON c.CategoryID = d.CategoryID
ORDER BY r.Name, c.Name, d.Name;


SELECT c.CustomerID, c.FirstName, c.LastName, a.AddressID, a.AddressDetails
FROM Customer c
JOIN Address a
    ON c.CustomerID = a.CustomerID
ORDER BY c.CustomerID, a.AddressID;


SELECT o.OrderID, p.PaymentID, p.PaymentMethod, p.PaymentStatus
FROM Orders o
FULL OUTER JOIN Payment p
    ON o.OrderID = p.OrderID
ORDER BY o.OrderID;


SELECT o.OrderID, o.CustomerID AS OrderCustomerID, a.CustomerID AS AddressCustomerID, o.AddressID
FROM Orders o
JOIN Address a
    ON o.AddressID = a.AddressID
WHERE o.CustomerID <> a.CustomerID;