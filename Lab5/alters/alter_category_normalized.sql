CREATE TABLE Unit (
    UnitID SERIAL PRIMARY KEY,
    UnitName VARCHAR(20) NOT NULL UNIQUE
);

INSERT INTO Unit (UnitName)
SELECT DISTINCT Unit FROM Category
WHERE Unit IS NOT NULL;

ALTER TABLE Category ADD COLUMN UnitID INTEGER;
ALTER TABLE Category ADD CONSTRAINT fk_category_unit
      FOREIGN KEY (UnitID) REFERENCES Unit(UnitID);

UPDATE Category c
SET UnitID = u.UnitID
FROM Unit u
WHERE c.Unit = u.UnitName;

ALTER TABLE Category 
ALTER COLUMN UnitID SET NOT NULL,
DROP COLUMN Unit;

## Для тесту 

## SELECT c.Name, u.UnitName
## FROM Category c
## JOIN Unit u ON u.UnitID = c.UnitID;