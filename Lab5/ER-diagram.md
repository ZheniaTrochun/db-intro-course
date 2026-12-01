```mermaid 
erDiagram
    Customer ||--o{ Orders : "places"
    Orders ||--|{ ItemQuantity : "contains"
    Ingredient ||--o{ ItemQuantity : "ordered in"
    Category ||--o{ Ingredient : "classifies"
    Unit ||--o{ Category : "measures"
    Category ||--o{ RecipeItemQuantity : "required in"
    Recipe ||--|{ RecipeItemQuantity : "needs"
    Recipe ||--o{ RecipeTaste : "has"
    Taste ||--o{ RecipeTaste : "describes"

    Customer {
        int CustomerID PK
        varchar UserName
        varchar City
        varchar Street
        varchar Building
        varchar PhoneNumber
    }
    Orders {
        int OrderID PK
        int CustomerID FK
        date OrderDate
    }
    ItemQuantity {
        int ItemQuantityID PK
        int OrderID FK "UNIQUE with IngredientID"
        int IngredientID FK "UNIQUE with OrderID"
        int Quantity
        numeric PriceAtOrder
    }
    Ingredient {
        int IngredientID PK
        int CategoryID FK
        varchar Name
        numeric Price
        numeric PackSize
    }
    Unit {
        int UnitID PK
        varchar UnitName UK
    }
    Category {
        int CategoryID PK
        varchar Name
        int UnitID FK
    }
    Recipe {
        int RecipeID PK
        varchar Name
        varchar EquipmentNote
    }
    Taste {
        int TasteID PK
        varchar Name
    }
    RecipeItemQuantity {
        int RecipeItemQuantityID PK
        int RecipeID FK "UNIQUE with CategoryID"
        int CategoryID FK "UNIQUE with RecipeID"
        numeric RecipeItemAmount
    }
    RecipeTaste {
        int RecipeTasteID PK
        int RecipeID FK "UNIQUE with TasteID"
        int TasteID FK "UNIQUE with RecipeID"
        varchar Intensity
    }
```
