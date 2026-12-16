# Звіт

## Міграції

1. Початковий стан schema.prisma:
``` prisma
generator client {
  provider = "prisma-client"
  output   = "../generated/prisma"
}

datasource db {
  provider = "postgresql"
}

model article_category {
  article_id Int
  category   Int
  categories categories @relation(fields: [category], references: [id], onDelete: NoAction, onUpdate: NoAction)

  @@id([article_id, category])
}

model article_source {
  article_id Int
  source     Int
  articles   articles @relation(fields: [article_id], references: [id], onDelete: NoAction, onUpdate: NoAction)
  sources    sources  @relation(fields: [source], references: [id], onDelete: NoAction, onUpdate: NoAction)

  @@id([article_id, source])
}

model articles {
  id             Int              @id @default(autoincrement())
  name           String           @db.VarChar(100)
  language       String?          @db.VarChar(100)
  article_source article_source[]
  languages      languages?       @relation(fields: [language], references: [name], onDelete: NoAction, onUpdate: NoAction)
  revisions      revisions[]
}

model categories {
  id               Int                @id @default(autoincrement())
  name             String             @unique @db.VarChar(100)
  article_category article_category[]
}

model languages {
  id       Int        @id @default(autoincrement())
  name     String     @unique @db.VarChar(100)
  articles articles[]
}

/// This table contains check constraints and requires additional setup for migrations. Visit https://pris.ly/d/check-constraints for more info.
model revisions {
  article_id  Int
  relative_id Int
  user        String?   @db.VarChar(100)
  date        DateTime? @db.Date
  content     String?
  articles    articles  @relation(fields: [article_id], references: [id], onDelete: NoAction, onUpdate: NoAction)
  users       users?    @relation(fields: [user], references: [name], onDelete: NoAction, onUpdate: NoAction)

  @@id([article_id, relative_id])
}

model sources {
  id             Int              @id @default(autoincrement())
  name           String           @db.VarChar(100)
  url            String           @unique @db.VarChar(1000)
  article_source article_source[]
}

model users {
  id        Int         @id @default(autoincrement())
  name      String      @unique @db.VarChar(100)
  revisions revisions[]
}

enum category {
  Science
  Politics
  Technology
}

enum categoryenum {
  Science
  Politics
  Technology
}

enum languageenum {
  Ukrainian
  English
  Chinese
}
```

Команда створення цієї міграції:  
``` shell
npx prisma7 migrate dev --name first-migration
```

2. Додавання таблиці(написано у кінці попереднього файлу):

``` prisma
model new_table { 
  id       Int     @id @default(autoincrement()) 
  param1   String
}
```

Команда створення цієї міграції:  
``` shell
npx prisma7 migrate dev --name new-table
```

3. Зміна доданої таблиці(додавання стовпця):

``` prisma
model new_table { 
  id       Int     @id @default(autoincrement()) 
  param1   String
  param2   Int
}
```

Команда створення цієї міграції:  
``` shell
npx prisma7 migrate dev --name changed-new_table
```

4. Зміна доданої таблиці(видалення стовпця):

``` prisma
model new_table { 
  id       Int     @id @default(autoincrement()) 
  param1   String
}
```

Команда створення цієї міграції:  
``` shell
npx prisma7 migrate dev --name removed-field-from-new_table
```

## Скріншоти

Демонстрація додавання рядків до таблиці через інтерфейс прізма:

![alt text](images\image.png)
![alt text](images\image1.png)
