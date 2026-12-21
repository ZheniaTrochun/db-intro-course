DROP TABLE IF EXISTS RecipeItemQuantity;
DROP TABLE IF EXISTS RecipeTaste;
DROP TABLE IF EXISTS Category;
DROP TABLE IF EXISTS Recipe;
DROP TABLE IF EXISTS Taste;
DROP TABLE IF EXISTS Unit;

CREATE TABLE Unit (
	UnitID SERIAL PRIMARY KEY,
	UnitName VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE Category (
	CategoryID SERIAL PRIMARY KEY,
	Name VARCHAR(100) NOT NULL,
	UnitID INTEGER NOT NULL,
	FOREIGN KEY (UnitID) REFERENCES Unit(UnitID)
);

CREATE TABLE Recipe (
	RecipeID SERIAL PRIMARY KEY,
	Name VARCHAR(100) NOT NULL,
	EQUIPMENTNOTE VARCHAR(100)
);

CREATE TABLE Taste (
	TasteID SERIAL PRIMARY KEY,
	Name VARCHAR(100) NOT NULL
);

CREATE TABLE RecipeItemQuantity (
	RecipeItemQuantityID SERIAL PRIMARY KEY,
	RecipeID INTEGER NOT NULL,
	CategoryID INTEGER NOT NULL,
	FOREIGN KEY (RecipeID) REFERENCES Recipe(RecipeID),
	FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID),
	RecipeItemAmount NUMERIC(8,3) NOT NULL CHECK (RecipeItemAmount > 0),
	UNIQUE (RecipeID, CategoryID)
);

CREATE TABLE RecipeTaste (
	RecipeTasteID SERIAL PRIMARY KEY,
	RecipeID INTEGER NOT NULL,
	TasteID INTEGER NOT NULL,
	FOREIGN KEY (RecipeID) REFERENCES Recipe(RecipeID),
	FOREIGN KEY (TasteID) REFERENCES Taste(TasteID),
	Intensity VARCHAR(10) NOT NULL CHECK (Intensity IN ('слабо', 'помірно', 'сильно')),
	UNIQUE (RecipeID, TasteID)
);

INSERT INTO Unit (UnitName)
VALUES
	('кг'),
	('г'),
	('мл'),
	('шт');

INSERT INTO Category (Name, UnitID)
VALUES
	('Борошно', 1),
	('Цукор', 1),
	('Масло', 2),
	('Яйця', 4),
	('Молоко', 3);

INSERT INTO Recipe (Name, EQUIPMENTNOTE)
VALUES
	('Пиріг з яблуками', 'Використовувати духовку'),
	('Торт "Наполеон"', 'Використовувати міксер'),
	('Печиво "Орео"', 'Використовувати духовку'),
	('Млинці', 'Використовувати сковорідку'),
	('Бісквітний рулет', 'Використовувати духовку'),
	('Заварний крем', NULL);

INSERT INTO Taste (Name)
VALUES
	('Солодкий'),
	('Гіркий'),
	('Солоний'),
	('Кислий'),
	('Пряний');

INSERT INTO RecipeItemQuantity (RecipeID, CategoryID, RecipeItemAmount)
VALUES
	(1, 1, 0.50),
	(2, 2, 0.30),
	(3, 3, 20.00),
	(1, 2, 0.15),
	(1, 4, 3),
	(2, 1, 0.40),
	(2, 3, 250.00),
	(2, 4, 4),
	(3, 1, 0.30),
	(3, 2, 0.10),
	(4, 1, 0.25),
	(4, 4, 2),
	(4, 5, 500.00),
	(5, 1, 0.20),
	(5, 2, 0.15),
	(5, 4, 5),
	(6, 2, 0.10),
	(6, 4, 3),
	(6, 5, 400.00);

INSERT INTO RecipeTaste (RecipeID, TasteID, Intensity)
VALUES
	(1, 1, 'слабо'),
	(2, 2, 'сильно'),
	(3, 3, 'помірно'),
	(1, 4, 'помірно'),
	(2, 1, 'сильно'),
	(3, 1, 'помірно'),
	(3, 2, 'слабо'),
	(4, 1, 'слабо'),
	(5, 1, 'сильно'),
	(6, 1, 'сильно'),
	(6, 3, 'слабо');

SELECT * FROM Category;
SELECT * FROM Recipe;
SELECT * FROM Taste;
SELECT * FROM RecipeItemQuantity;
SELECT * FROM RecipeTaste;
SELECT * FROM Unit;