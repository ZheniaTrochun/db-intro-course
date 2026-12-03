SELECT c.inventory_number FROM copy c
WHERE NOT EXISTS(SELECT 1 FROM loan l WHERE l.inventory_number=c.inventory_number)
ORDER BY c.inventory_number;
