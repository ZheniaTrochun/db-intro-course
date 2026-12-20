<div align="center">

Міністерство освіти і науки України  
Національний технічний університет України  
«Київський політехнічний інститут імені Ігоря Сікорського»  
Факультет інформатики та обчислювальної техніки  
Кафедра обчислювальної техніки

<br>

# Лабораторна робота №6  
## з дисципліни «Бази даних»  
### на тему: «Міграції схем за допомогою Prisma ORM»

</div>

| | |
| :--- | :--- |
| **Виконав:** | студент групи ІМ-55, Зазуля В.І. |
| **Перевірив:** | Хмельницький А.А. |
| **Рік:** | Київ 2026 |

---

## 1. Ініціалізація Prisma та інтроспекція вихідної схеми (ЛР №5)

Робота виконувалась поверх нормалізованої 3NF-схеми кіноплатформи у PostgreSQL (10 таблиць із ЛР №5: `"user"`, `movie`, `genre`, `person`, `credit_role`, `watch_status`, `rating`, `user_movie_status`, `movie_genre`, `movie_person`).

### Виконані кроки налаштування:
1. Ініціалізовано Node.js-проєкт та встановлено Prisma CLI і клієнт:
   ```bash
   npm init -y
   npm install prisma@6 --save-dev
   npm install @prisma/client@6
   npx prisma init --datasource-provider postgresql
   ```
2. У файлі `.env` налаштовано підключення до локального контейнера PostgreSQL:
   ```env
   DATABASE_URL="postgresql://postgres:password123@localhost:5432/postgres?schema=public"
   ```
3. Виконано інтроспекцію існуючої бази даних:
   ```bash
   npx prisma db pull
   ```
   У результаті у файлі `prisma/schema.prisma` автоматично згенеровано всі 10 моделей, первинні/зовнішні ключі, унікальні обмеження та зв'язки `@relation`.
4. Створено базову (baseline) міграцію `0_init`, щоб синхронізувати історію міграцій `_prisma_migrations` з уже існуючими таблицями та зберегти тестові дані з ЛР №5:
   ```bash
   npx prisma migrate diff --from-empty --to-schema-datamodel prisma/schema.prisma --script --output prisma/migrations/0_init/migration.sql
   npx prisma migrate resolve --applied 0_init
   ```

---

## 2. Документація виконаних міграцій схеми

Усі зміни схеми виконано ізольовано — по одній логічній зміні на міграцію. Файли міграцій збережено у директорії `prisma/migrations/`.

---

### Міграція 1: `add-review-table` (Додавання нової таблиці `review`)

- **Мета:** додати можливість для користувачів залишати розгорнуті текстові рецензії на фільми (окремо від числової оцінки в `rating`), із каскадним видаленням при видаленні користувача або фільму.
- **Команда:**
  ```bash
  npx prisma migrate dev --name add-review-table
  ```

#### Зміни у `prisma/schema.prisma`

**До:** окремої моделі рецензій не існувало; моделі `user` та `movie` не мали зв'язку `review`.

**Після:** додано модель `review` та зворотні зв'язки `review review[]` у `user` і `movie`:
```prisma
model review {
  review_id  BigInt   @id @default(autoincrement())
  user_id    String   @db.Uuid
  movie_id   String   @db.Uuid
  title      String   @db.VarChar(200)
  body       String
  created_at DateTime @default(now()) @db.Timestamp(6)
  user       user     @relation(fields: [user_id], references: [user_id], onDelete: Cascade, onUpdate: NoAction)
  movie      movie    @relation(fields: [movie_id], references: [movie_id], onDelete: Cascade, onUpdate: NoAction)
}
```

#### Згенерований SQL міграції (основний фрагмент)
```sql
CREATE TABLE "review" (
    "review_id" BIGSERIAL NOT NULL,
    "user_id" UUID NOT NULL,
    "movie_id" UUID NOT NULL,
    "title" VARCHAR(200) NOT NULL,
    "body" TEXT NOT NULL,
    "created_at" TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "review_pkey" PRIMARY KEY ("review_id")
);

ALTER TABLE "review"
    ADD CONSTRAINT "review_user_id_fkey"
    FOREIGN KEY ("user_id") REFERENCES "user"("user_id") ON DELETE CASCADE ON UPDATE NO ACTION;

ALTER TABLE "review"
    ADD CONSTRAINT "review_movie_id_fkey"
    FOREIGN KEY ("movie_id") REFERENCES "movie"("movie_id") ON DELETE CASCADE ON UPDATE NO ACTION;
```

---

### Міграція 2: `add-movie-is-featured` (Зміна існуючої таблиці `movie`)

- **Мета:** додати логічний прапорець `is_featured` до таблиці `movie` для позначення рекомендованих фільмів на головній сторінці платформи (зі значенням за замовчуванням `false`, щоб існуючі рядки мігрували безпечно без `NULL`).
- **Команда:**
  ```bash
  npx prisma migrate dev --name add-movie-is-featured
  ```

#### Зміни у `prisma/schema.prisma`

**До:**
```prisma
model movie {
  movie_id         String              @id @db.Uuid
  title            String              @db.VarChar(255)
  release_year     Int                 @db.SmallInt
  duration_minutes Int?                @db.SmallInt
  synopsis         String?
  poster_url       String?             @db.VarChar(512)
  ...
}
```

**Після:**
```prisma
model movie {
  movie_id         String              @id @db.Uuid
  title            String              @db.VarChar(255)
  release_year     Int                 @db.SmallInt
  duration_minutes Int?                @db.SmallInt
  synopsis         String?
  poster_url       String?             @db.VarChar(512)
  is_featured      Boolean             @default(false)
  ...
}
```

#### Згенерований SQL міграції
```sql
ALTER TABLE "movie" ADD COLUMN "is_featured" BOOLEAN NOT NULL DEFAULT false;
```

---

### Міграція 3: `drop-movie-poster-url` (Видалення стовпця `poster_url`)

- **Мета:** видалити застаріле поле `poster_url` із таблиці `movie` (у зв'язку з переходом на зовнішнє сховище медіафайлів за `movie_id` без збереження статичних URL у реляційній таблиці).
- **Команда:**
  ```bash
  npx prisma migrate dev --name drop-movie-poster-url
  ```

#### Зміни у `prisma/schema.prisma`

**До:**
```prisma
model movie {
  movie_id         String              @id @db.Uuid
  title            String              @db.VarChar(255)
  release_year     Int                 @db.SmallInt
  duration_minutes Int?                @db.SmallInt
  synopsis         String?
  poster_url       String?             @db.VarChar(512)
  is_featured      Boolean             @default(false)
  ...
}
```

**Після:**
```prisma
model movie {
  movie_id         String              @id @db.Uuid
  title            String              @db.VarChar(255)
  release_year     Int                 @db.SmallInt
  duration_minutes Int?                @db.SmallInt
  synopsis         String?
  is_featured      Boolean             @default(false)
  ...
}
```

#### Згенерований SQL міграції
```sql
ALTER TABLE "movie" DROP COLUMN "poster_url";
```

---

## 3. Перевірка змін за допомогою Prisma Client та повторний аналіз

### 3.1. Тестовий скрипт [`verify_prisma.js`](./verify_prisma.js)

Для перевірки працездатності оновленої схеми створено та виконано скрипт `node verify_prisma.js`, який:
1. Вставляє нову рецензію у створену таблицю `review` (перевірка Міграції 1 та зв'язків FK із `"user"` і `movie`).
2. Оновлює поле `is_featured = true` для фільму «Inception» (перевірка Міграції 2).
3. Виконує вибірку `prisma.movie.findMany` з фільтром `is_featured: true` та вкладеним `include` для `review` і `user`, підтверджуючи коректність реляційних зв'язків та відсутність видаленого поля `poster_url` (перевірка Міграції 3).

**Приклад виводу терміналу після виконання `node verify_prisma.js`:**
```json
1) Створено відгук у таблиці review:
{
  "review_id": "1",
  "user_id": "a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11",
  "movie_id": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
  "title": "Шедевр наукової фантастики",
  "body": "Захопливий сюжет про багаторівневі сни, чудова операторська робота та саундтрек Ганса Ціммера.",
  "created_at": "..."
}

2) Оновлено поле is_featured для фільму:
{
  "movie_id": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
  "title": "Inception",
  "release_year": 2010,
  "is_featured": true
}
```

Також дані візуально перевірено через веб-інтерфейс **Prisma Studio** (`npx prisma studio`, порт `5555`).

### 3.2. Повторна інтроспекція схеми
На завершення виконано команду:
```bash
npx prisma db pull
```
Повторний аналіз підтвердив повну відповідність файлу `prisma/schema.prisma` фактичному стану таблиць, стовпців і зв'язків у PostgreSQL.

---

## 4. Висновки

У ході лабораторної роботи №6 було практично відпрацьовано цикл еволюції схеми бази даних PostgreSQL за допомогою **Prisma ORM**:
- Виконано інтроспекцію існуючої 3NF-бази з ЛР №5 (`npx prisma db pull`) та налаштовано baseline-міграцію `0_init`.
- Послідовно реалізовано та застосовано 3 ізольовані міграції: створення нової таблиці зі зв'язками (`add-review-table`), додавання стовпця з дефолтним значенням (`add-movie-is-featured`) та видалення застарілого стовпця (`drop-movie-poster-url`).
- Коректність міграцій і цілісність даних підтверджено через Prisma Client (`verify_prisma.js`), Prisma Studio та повторну інтроспекцію.
