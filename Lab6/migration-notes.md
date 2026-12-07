Лабораторна робота №6

Тема: Міграції схем за допомогою Prisma ORM.

Мета: отримання навичок роботи з Prisma ORM, створення та застосування міграцій бази даних.

1. Початкова схема

Для виконання роботи використано базу даних ресторану з п'ятої лабораторної роботи.
Встановлено Prisma та Prisma Client версії 6.19.3.
За допомогою команди npx prisma db pull отримано початкову схему бази даних.
Створено початкову міграцію 0_init.
Для збереження початкових даних створено копію бази даних restaurant_migrations.

2. Перша міграція — add-review-table

Додано нову таблицю reviews для зберігання відгуків про страви.
До зміни таблиця reviews була відсутня.

Після зміни:

```prisma
model reviews {
  id           Int        @id @default(autoincrement())
  rating       Int
  comment      String?
  menu_item_id Int
  menu_items   menu_items @relation(fields: [menu_item_id], references: [id])
}
```

У модель menu_items додано зв'язок:

```prisma
reviews reviews[]
```

Команда виконання:

```bash
npx prisma migrate dev --name add-review-table
```

Результат: створено таблицю reviews та зв'язок із таблицею menu_items.

3. Друга міграція — add-menu-item-field

До таблиці menu_items додано поле доступності страви.
До зміни поле is_available було відсутнє.

Після зміни:

```prisma
is_available Boolean @default(true)
```

Команда виконання:

```bash
npx prisma migrate dev --name add-menu-item-field
```

Результат: додано новий стовпець is_available зі значенням true за замовчуванням.

4. Третя міграція — drop-review-comment

Видалено поле comment з таблиці reviews.

До зміни:

```prisma
model reviews {
  id           Int        @id @default(autoincrement())
  rating       Int
  comment      String?
  menu_item_id Int
  menu_items   menu_items @relation(fields: [menu_item_id], references: [id])
}
```

Після зміни:

```prisma
model reviews {
  id           Int        @id @default(autoincrement())
  rating       Int
  menu_item_id Int
  menu_items   menu_items @relation(fields: [menu_item_id], references: [id])
}
```

Команда виконання:

```bash
npx prisma migrate dev --name drop-review-comment
```

Результат: стовпець comment успішно видалено.

5. Перевірка міграцій

За допомогою команди npx prisma migrate status перевірено стан міграцій.
Усі чотири міграції зареєстровано та застосовано, включно з початковою міграцією.
Під час створення початкової міграції виникла проблема з кодуванням UTF-8 with BOM. Кодування виправлено, а історію початкової міграції повторно зареєстровано в копії бази даних.

6. Перевірка через Prisma Studio

Prisma Studio запущено командою:

```bash
npx prisma studio
```

До таблиці reviews додано відгук з оцінкою 5 для страви з ідентифікатором 1.

Перевірено успішне додавання та відображення запису.

![Prisma Studio](studio.png)

7. Порядок запуску

Встановити залежності командою npm ci.
Налаштувати DATABASE_URL у файлі .env відповідно до .env.example.

Для відтворення схеми в порожній базі даних виконати:

```bash
npx prisma migrate deploy
npx prisma generate
```

Для перегляду даних виконати npx prisma studio.

Висновок: отримано навички роботи з Prisma ORM, створено та застосовано міграції, перевірено зміни схеми та роботу з даними через Prisma Studio.