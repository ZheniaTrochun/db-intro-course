# Примітки до міграцій - Ліза

## 1. Додавання дати народження до таблиці customers

**Назва міграції:** `add-birth-date-to-customers`

### Опис

До таблиці `customers` додано необов'язкову колонку `birth_date` для зберігання дат народження клієнтів.

### Зміни у схемі

До міграції:
```prisma
phone String? @db.VarChar(20)
```

Після міграції:
```prisma
phone      String?   @db.VarChar(20)
birth_date DateTime? @db.Date
```

### Згенерований SQL-код

```sql
-- AlterTable
ALTER TABLE "customers" ADD COLUMN     "birth_date" DATE;
```

## 2. Видалення номера телефону з таблиці customers

**Назва міграції:** `drop-phone-from-customers`

### Опис

З таблиці `customers` видалено колонку `phone`. Усі дані, які зберігалися в цій колонці, були втрачені внаслідок виконання міграції.

### Зміни у схемі

До міграції:
```prisma
phone      String?   @db.VarChar(20)
birth_date DateTime? @db.Date
```

Після міграції:
```prisma
birth_date DateTime? @db.Date
```

### Згенерований SQL-код

```sql
-- AlterTable
ALTER TABLE "customers" DROP COLUMN "phone";
```

## 3. Перевірка результатів

- Обидві міграції були успішно створені та застосовані до бази даних.
- Prisma Client було успішно згенеровано.
- Prisma Studio було запущено для перевірки таблиці `customers`.
- У таблиці відображається колонка `birth_date`.
- Колонка `phone` відсутня у таблиці.

### Скріншот

` screenshots/studio_customers.png `

Скріншот демонструє таблицю `customers` у Prisma Studio з колонкою `birth_date`.