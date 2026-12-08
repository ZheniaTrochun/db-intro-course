# Лабораторна робота 6: Міграції схеми за допомогою Prisma ORM

**Виконали, група ІМ-51**:
- Демент’єв Микита Сергійович;
- Вигівський Артем Дмитрович;
- Євстаф’єв Євген Євгенович.

## 1. Вихідний стан

Для міграцій використано схему системи відстеження медіа-контенту, отриману в лабораторній роботі 5 (3NF, 16 таблиць):
* Довідники (6): `mediatype`, `mediastatus`, `watchstatus`, `staffrole`, `genre`, `studio`.
* Основні сутності (4): `mediaitem`, `person`, `characters`, `userdata`.
* Зв'язуючі таблиці (6): `mediagenre`, `mediastudio`, `mediastaff`, `mediacharacters`, `charactervoicecast`, `usermediastats`.

## 2. Огляд міграцій

Файли міграцій не містять часових міток у назвах, тому порядок застосування визначено за залежностями між ними (`Review` посилається на `userdata` та `mediaitem`, тож не може передувати початковій схемі).

| № | Файл | Тип зміни | Коротко |
|---|------|-----------|---------|
| 1 | `0_init\migration.sql` | Початкова схема | 16 таблиць, унікальні індекси, зовнішні ключі |
| 2 | `20261208115302_add_review_table\migration.sql` | Додавання нової таблиці | `Review` + 2 зовнішні ключі |
| 3 | `20261208120001_add_episodes_to_mediaitem\migration.sql` | Зміна існуючої таблиці | `ALTER TABLE mediaitem ADD COLUMN episodes` |
| 4 | `20261208120158_drop_user_description\migration.sql` | Видалення стовпця | `ALTER TABLE userdata DROP COLUMN user_description` |

---

## 3. Міграція 1: початкова схема (`0_init\migration.sql`)

### Що змінилося
Створено всю базову структуру, яка відповідає 3NF з лабораторної роботи 5:
* 16 таблиць із первинними ключами (`SERIAL` для простих, складені PK для зв'язуючих таблиць).
* 7 унікальних індексів на назвах довідників та імені користувача (`genre_name`, `status_name`, `type_name`, `role_name`, `studio_name`, `user_name`, `watchstatus.status_name`).
* Зовнішні ключі з двома стратегіями видалення:
  * `ON DELETE RESTRICT` для довідників (`type_id`, `status_id`, `role_id`) - не можна видалити тип чи статус, поки на нього посилаються тайтли;
  * `ON DELETE CASCADE` для зв'язуючих таблиць - при видаленні тайтла, людини чи користувача зникають пов'язані записи.
* Складений зовнішній ключ `fk_media_characters` з `charactervoicecast` на `mediacharacters(title_id, character_id)`: озвучити можна лише персонажа, який справді є в тайтлі.

### До / Після

* До: база даних порожня (таблиць немає).
* Після (SQL, фрагмент):

```sql
CREATE TABLE "mediaitem" (
    "title_id" SERIAL NOT NULL,
    "title_name" VARCHAR(200) NOT NULL,
    "type_id" INTEGER NOT NULL,
    "release_date" DATE,
    "status_id" INTEGER NOT NULL,
    "score" DECIMAL(4,2),
    "synopsis" TEXT,

    CONSTRAINT "mediaitem_pkey" PRIMARY KEY ("title_id")
);

ALTER TABLE "mediaitem" ADD CONSTRAINT "mediaitem_type_id_fkey"
    FOREIGN KEY ("type_id") REFERENCES "mediatype"("type_id")
    ON DELETE RESTRICT ON UPDATE NO ACTION;
```

* Після (`schema.prisma`, фрагмент):

```prisma
model mediaitem {
  title_id        Int               @id @default(autoincrement())
  title_name      String            @db.VarChar(200)
  type_id         Int
  release_date    DateTime?         @db.Date
  status_id       Int
  score           Decimal?          @db.Decimal(4, 2)
  synopsis        String?
  mediacharacters mediacharacters[]
  mediagenre      mediagenre[]
  mediastatus     mediastatus       @relation(fields: [status_id], references: [status_id], onUpdate: NoAction)
  mediatype       mediatype         @relation(fields: [type_id], references: [type_id], onUpdate: NoAction)
  mediastaff      mediastaff[]
  mediastudio     mediastudio[]
  usermediastats  usermediastats[]
}
```

## 4. Міграція 2: додавання таблиці `Review` (`20261208115302_add_review_table\migration.sql`)

### Що змінилося
Додано нову сутність - відгуки користувачів на тайтли. Зв'язки:
* `userdata` 1 -> N `Review` (один користувач залишає багато відгуків);
* `mediaitem` 1 -> N `Review` (один тайтл має багато відгуків).

Особливості:
* `created_at` типу `TIMESTAMP(3)` заповнюється автоматично (`DEFAULT CURRENT_TIMESTAMP`).
* Обидва зовнішні ключі мають `ON DELETE CASCADE`: при видаленні користувача чи тайтла його відгуки видаляються разом із ним.
* На відміну від міграції 1, тут `ON UPDATE CASCADE`, бо таблицю створено засобами Prisma.

Яку потребу закриває: дає змогу зберігати текстові відгуки окремо від числової оцінки в `usermediastats`, не змінюючи наявні таблиці.

### До / Після

* До (`schema.prisma`): моделі `Review` немає.
* Після (`schema.prisma`):

```prisma
model Review {
  review_id  Int       @id @default(autoincrement())
  title      String    @db.VarChar(150)
  body       String
  created_at DateTime  @default(now())
  user_id    Int
  title_id   Int
  user       userdata  @relation(fields: [user_id], references: [user_id], onDelete: Cascade)
  media      mediaitem @relation(fields: [title_id], references: [title_id], onDelete: Cascade)
}
```

* Після (SQL):

```sql
CREATE TABLE "Review" (
    "review_id" SERIAL NOT NULL,
    "title" VARCHAR(150) NOT NULL,
    "body" TEXT NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "user_id" INTEGER NOT NULL,
    "title_id" INTEGER NOT NULL,

    CONSTRAINT "Review_pkey" PRIMARY KEY ("review_id")
);

ALTER TABLE "Review" ADD CONSTRAINT "Review_user_id_fkey"
    FOREIGN KEY ("user_id") REFERENCES "userdata"("user_id")
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Review" ADD CONSTRAINT "Review_title_id_fkey"
    FOREIGN KEY ("title_id") REFERENCES "mediaitem"("title_id")
    ON DELETE CASCADE ON UPDATE CASCADE;
```

## 5. Міграція 3: додавання стовпця `episodes` (`20261208120001_add_episodes_to_mediaitem\migration.sql`)

### Що змінилося
У таблицю `mediaitem` додано необов'язковий стовпець `episodes INTEGER` - кількість серій (для TV, OVA, ONA). Стовпець допускає `NULL` і не має значення за замовчуванням, тому:
* міграція безпечна: наявні рядки отримують `NULL`;
* втрати даних немає, перезапису таблиці не відбувається;
* для фільмів (`Movie`) та друкованих видань значення може залишатися порожнім.

### До / Після

* До (`schema.prisma`):

```prisma
model mediaitem {
  ...
  synopsis        String?
  mediacharacters mediacharacters[]
```

* Після (`schema.prisma`):

```prisma
model mediaitem {
  ...
  synopsis        String?
  episodes        Int?
  mediacharacters mediacharacters[]
```

* SQL:

```sql
ALTER TABLE "mediaitem" ADD COLUMN     "episodes" INTEGER;
```

## 6. Міграція 4: видалення стовпця `user_description` (`20261208120158_drop_user_description\migration.sql`)

### Що змінилося
Зі таблиці `userdata` видалено стовпець `user_description` (у міграції 1 він мав `DEFAULT 'No bio provided'`). Після міграції `userdata` містить лише `user_id` та `user_name`.

Prisma сама додала попередження в SQL-файл:

```sql
/*
  Warnings:

  - You are about to drop the column `user_description` on the `userdata` table. All the data in the column will be lost.
*/
```

Наслідки:
* Дані стовпця втрачаються безповоротно. Якщо описи користувачів потрібні, перед застосуванням міграції їх слід зберегти (наприклад, вивантажити `SELECT user_id, user_description FROM userdata`).
* Код, що звертається до `user_description`, перестає компілюватися після `prisma generate` - це допомагає знайти всі місця, які треба виправити.
* Міграція ізольована: інші таблиці та зв'язки (`usermediastats`, `Review`) не змінюються.

### До / Після

* До (`schema.prisma`):

```prisma
model userdata {
  user_id          Int              @id @default(autoincrement())
  user_name        String           @unique @db.VarChar(50)
  user_description String?          @default("No bio provided")
  usermediastats   usermediastats[]
  reviews          Review[]
}
```

* Після (`schema.prisma`):

```prisma
model userdata {
  user_id        Int              @id @default(autoincrement())
  user_name      String           @unique @db.VarChar(50)
  usermediastats usermediastats[]
  reviews        Review[]
}
```

* SQL:

```sql
ALTER TABLE "userdata" DROP COLUMN "user_description";
```

## 7. Підсумкова структура бази даних

Після застосування всіх міграцій схема містить 17 таблиць:
* Довідники (6): `mediatype`, `mediastatus`, `watchstatus`, `staffrole`, `genre`, `studio`.
* Основні сутності (4): `mediaitem`, `person`, `characters`, `userdata`.
* Зв'язуючі таблиці (6): `mediagenre`, `mediastudio`, `mediastaff`, `mediacharacters`, `charactervoicecast`, `usermediastats`.
* Нова сутність (1): `Review`.

Зміни відносно лабораторної роботи 5: додано таблицю `Review`, стовпець `mediaitem.episodes` та видалено `userdata.user_description`.


Команди для відтворення та перевірки:

```bash
npx prisma migrate deploy    # застосувати всі міграції
npx prisma migrate status    # переконатися, що застосовано 4 міграції
npx prisma generate          # перегенерувати клієнт (../generated/prisma)
npx prisma db pull           # (опціонально) повторний аналіз: схема має збігатися з БД
npx prisma studio            # перегляд даних у веб-інтерфейсі
```

---

## 8. Скріншоти

Скріншоти запиту в prisma studio знаходяться в папці Lab6 під назвою `image1.png` and ` image2.png`