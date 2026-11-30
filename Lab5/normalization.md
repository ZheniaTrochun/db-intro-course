# Лабораторна робота 5. Нормалізація

Схема Lab2 (рецепти та замовлення інгредієнтів). Частини: **category** (Category, Unit, Recipe, Taste, RecipeItemQuantity, RecipeTaste) і **orders** (Customer, Orders, Ingredient, ItemQuantity).

Файли: `Lab5/schema_normilized.sql` (повна схема в 3НФ: `DROP` + `CREATE TABLE`), `Lab5/alters/*.sql` (міграції), `Lab5/ER-diagram.md` (діаграма). Скрипти перевірено в PostgreSQL.

## 1. Частина category

### Початковий дизайн

Початкова форма: плоска «картка рецепта», з якої виводиться схема Lab2.

```
RecipeCard(RecipeID, RecipeName, EquipmentNote, Ingredients, Tastes)
```

| RecipeID | RecipeName | EquipmentNote | Ingredients | Tastes |
|---|---|---|---|---|
| 1 | Пиріг з яблуками | Використовувати духовку | Борошно 0.50 кг; Цукор 0.15 кг | Солодкий (слабо); Кислий (помірно) |

`Ingredients` і `Tastes` містять списки (повторювані групи): **0НФ**.

### 1НФ

Групи розгортаються в рядки, ключ складений:

```
RecipeCard1(RecipeID, RecipeName, EquipmentNote, CategoryID, CategoryName, Unit,
            RecipeItemAmount, TasteID, TasteName, Intensity)
PK (RecipeID, CategoryID, TasteID)
```

ФЗ (мінімальний набір):
- F1: RecipeID → RecipeName, EquipmentNote
- F2: CategoryID → CategoryName, Unit
- F3: TasteID → TasteName
- F4: (RecipeID, CategoryID) → RecipeItemAmount
- F5: (RecipeID, TasteID) → Intensity

**Найвища НФ початкової схеми: 1НФ.** Усі п'ять ФЗ часткові (детермінант лише частина складеного ключа), тому 2НФ порушена. Аномалії: перейменування «Борошно» треба робити в багатьох рядках; не можна додати категорію без рецепта; видалення єдиного смаку рецепта знищує його інгредієнти.

### 2НФ

Кожна часткова залежність виноситься в таблицю:

```
Recipe(RecipeID PK, Name, EquipmentNote)                     -- F1
Category(CategoryID PK, Name, Unit)                          -- F2
Taste(TasteID PK, Name)                                      -- F3
RecipeItemQuantity(RecipeID, CategoryID, RecipeItemAmount)   -- F4, PK (RecipeID, CategoryID)
RecipeTaste(RecipeID, TasteID, Intensity)                    -- F5, PK (RecipeID, TasteID)
```

Часткових залежностей немає. Це схема Lab2 (у реалізації додано сурогатні PK, а пари лишаються `UNIQUE`).

### 3НФ

Транзитивних залежностей немає, схема формально вже в 3НФ. Проєктні рішення щодо повторюваних значень:

- **Довідник `Unit` (впроваджено).** Текстові «кг», «г», «шт» повторюються, набір відкритий, а опечатка («кг.») тихо створює нову одиницю й ламає групування. Рішення: `Unit(UnitID, UnitName UNIQUE)` і `Category.UnitID` (FK).
- **`Intensity` не виносимо:** три фіксовані значення захищає `CHECK`, довідник додав би лише `JOIN`.
- **`EquipmentNote` лишаємо в `Recipe`:** вільна примітка (може бути `NULL`) без власних атрибутів.

### ALTER TABLE

Змінюється `Category` і додається `Unit` (`Lab5/alters/alter_category_normalized.sql`):

```sql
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
```

### Остаточні ФЗ

| Таблиця | ФЗ |
|---|---|
| Unit | UnitID → UnitName |
| Category | CategoryID → Name, UnitID |
| Recipe | RecipeID → Name, EquipmentNote |
| Taste | TasteID → Name |
| RecipeItemQuantity | RecipeItemQuantityID → RecipeID, CategoryID, RecipeItemAmount; (RecipeID, CategoryID) → RecipeItemAmount |
| RecipeTaste | RecipeTasteID → RecipeID, TasteID, Intensity; (RecipeID, TasteID) → Intensity |

Усі детермінанти є ключами: **3НФ**.

## 2. Частина orders

### Початковий дизайн (Lab2)

```
Customer(CustomerID PK, UserName, Address, PhoneNumber)
Orders(OrderID PK, CustomerID FK, OrderDate, TotalAmount)
Ingredient(IngredientID PK, CategoryID FK, Name, Price, PackSize)
ItemQuantity(ItemQuantityID PK, OrderID FK, IngredientID FK, Quantity, PriceAtOrder)
```

ФЗ:
- Customer: CustomerID → UserName, Address, PhoneNumber
- Orders: OrderID → CustomerID, OrderDate, TotalAmount
- Ingredient: IngredientID → CategoryID, Name, Price, PackSize
- ItemQuantity: ItemQuantityID → OrderID, IngredientID, Quantity, PriceAtOrder; (OrderID, IngredientID) → Quantity, PriceAtOrder

`PriceAtOrder` це знімок ціни на момент замовлення, тому `IngredientID → PriceAtOrder` не виконується і транзитивної залежності немає.

**Найвища НФ початкової схеми: 0НФ.** `Customer.Address` містить місто, вулицю й будинок в одному значенні («Kyiv, Khreshchatyk 1»), тобто неатомарне (порушення 1НФ). Окремо `Orders.TotalAmount` похідний від рядків `ItemQuantity`: надлишковість і ризик розходження даних.

### 1НФ

`Customer(CustomerID PK, UserName, City, Street, Building, PhoneNumber)`: адреса розбита на атомарні атрибути.

### 2НФ

Усі таблиці мають одноколонковий сурогатний PK, часткових залежностей немає. Складений потенційний ключ `(OrderID, IngredientID)` у `ItemQuantity` визначає `Quantity` і `PriceAtOrder` повністю. Змін немає.

### 3НФ

Єдине відхилення це похідний `TotalAmount`. Його видаляємо, суму дає view:

```
Orders(OrderID PK, CustomerID FK, OrderDate)
VIEW OrderTotals(OrderID, CustomerID, OrderDate, totalamount)
```

### ALTER TABLE

`Lab5/alters/alter_orders_normalized.sql`:

```sql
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
```

### Остаточні ФЗ

| Таблиця | ФЗ |
|---|---|
| Customer | CustomerID → UserName, City, Street, Building, PhoneNumber |
| Orders | OrderID → CustomerID, OrderDate |
| Ingredient | IngredientID → CategoryID, Name, Price, PackSize |
| ItemQuantity | ItemQuantityID → OrderID, IngredientID, Quantity, PriceAtOrder; (OrderID, IngredientID) → Quantity, PriceAtOrder |

Усі детермінанти є ключами: **3НФ**.

## 3. Схема та діаграма

Можна знайти за шляхом: Схема:`Lab5/schema_normilized.sql`та ER-діаграма: `Lab5/ER-diagram.md`.
