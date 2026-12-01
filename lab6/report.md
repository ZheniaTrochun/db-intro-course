# Лабораторна робота 6 - міграції Prisma

## Мета

У цій роботі ми використали Prisma для опису структури PostgreSQL-бази та зберегли зміни у вигляді міграцій. Міграція - це SQL-файл, який послідовно змінює структуру бази: наприклад, додає таблицю або поле. Завдяки цьому можна бачити історію змін і застосовувати її до іншої бази.

Початкові таблиці університетської бази були створені SQL-скриптом лабораторної роботи. Далі ми додавали нові можливості: звернення про проблеми в кімнатах, оголошення, облік відвідувачів і ознаку стипендіата.

## Міграції

### 1. `0_init` - початкова схема

Ця початкова міграція описує таблиці, з яких починається наша база: гуртожитки, користувачі, кімнати, студенти, курси, заявки та інші. Вона потрібна Prisma як початкова точка історії.

**До:** база без таблиць цієї лабораторної.

**Після:** створені основні таблиці, типи статусів, первинні й зовнішні ключі.

```sql
CREATE TABLE dorms (...);
CREATE TABLE users (...);
CREATE TABLE students (...);
```

Для вже створеної бази ця міграція була позначена як початкова, а не виконана повторно.

### 2. `20261129140000_add_room_reports` - звернення про проблеми

Додали таблицю `reports`, у якій студент може повідомити про проблему в кімнаті, наприклад про відсутність гарячої води.

**До:** таблиці `reports` не було.

**Після:** звернення має тип проблеми, опис, дату, статус, а також посилання на студента й кімнату.

```sql
CREATE TABLE "reports" (
    "report_id" SERIAL NOT NULL,
    "student_id" INTEGER NOT NULL,
    "room_id" INTEGER NOT NULL,
    "issue_type" VARCHAR(100) NOT NULL,
    "description" TEXT NOT NULL,
    "status" "report_status" NOT NULL DEFAULT 'submitted'
);
```

Зв'язки зі студентом і кімнатою додаються зовнішніми ключами. Це гарантує, що звернення посилається на наявні записи.

**Результат у Prisma Studio:**

![Таблиця reports у Prisma Studio](./prisma/migrations/20261129140000_add_room_reports/image.png)

### 3. `20261130190000_add_announcements` - оголошення

Додали таблицю оголошень гуртожитку з назвою, текстом і датою створення. Кожне оголошення пов'язане з гуртожитком.

**До:** оголошень у базі не було.

**Після:** створена таблиця `announcements`; текст спочатку називався `body`.

```sql
CREATE TABLE "announcements" (
    "announcement_id" SERIAL NOT NULL,
    "dorm_id" INTEGER NOT NULL,
    "title" VARCHAR(150) NOT NULL,
    "body" VARCHAR(10000) NOT NULL
);
```

### 4. `20261130190100_update_announcements` - уточнення оголошень

Після створення таблиці уточнили назву поля з текстом і додали логічний прапорець для закріплених оголошень.

**До:**

```sql
"body" VARCHAR(10000) NOT NULL
```

**Після:**

```sql
ALTER TABLE "announcements" RENAME COLUMN "body" TO "content";
ALTER TABLE "announcements"
    ADD COLUMN "is_pinned" BOOLEAN NOT NULL DEFAULT false;
```

**Результат у Prisma Studio:**

![Таблиця announcements у Prisma Studio](./prisma/migrations/20261130190000_add_announcements/image.png)

### 5. `20261130223500_add_visitors` - відвідувачі

Додали таблицю відвідувачів студентів. Вона зберігає ім'я відвідувача, студента, час входу та, за наявності, час виходу.

**До:** окремого обліку відвідувачів не було.

**Після:** кожний відвідувач пов'язаний зі студентом; час входу встановлюється автоматично.

```sql
CREATE TABLE "visitors" (
    "visitor_id" SERIAL NOT NULL,
    "visitor_name" VARCHAR(100) NOT NULL,
    "student_id" INTEGER NOT NULL,
    "check_in" TIMESTAMPTZ(0) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "check_out" TIMESTAMPTZ(0)
);
```

### 6. `20261130231800_add_student_scholarship_flag` - логічний прапорець що студент отримує стипендію

До таблиці студентів додали логічний прапорець, який показує, чи отримує студент стипендію.

**До:** поля `is_scholarship_holder` не було.

**Після:** поле має тип `BOOLEAN`; для наявних і нових студентів значення за замовчуванням - `false`.

```sql
ALTER TABLE "students"
ADD COLUMN "is_scholarship_holder" BOOLEAN NOT NULL DEFAULT false;
```

### 7. `20261130234000_update_report_description_and_parking_slot_relation` - зміни звернень і паркомісць

У цій міграції дві зміни.

1. Обмежили довжину опису звернення до 10 000 символів.
2. Додали складену унікальність для пари `user_id` і `dorm_id` у `parking_slots`. Вона потрібна Prisma для зв'язку паркомісця з користувачем за цими двома полями.

**До:**

```sql
"description" TEXT NOT NULL
```

У `ParkingSlot` окреме поле `user_id` було унікальним, але складеної унікальності для пари не було.

**Після:**

```sql
ALTER TABLE "reports"
    ALTER COLUMN "description" TYPE VARCHAR(10000);

CREATE UNIQUE INDEX "parking_slots_user_id_dorm_id_key"
    ON "parking_slots"("user_id", "dorm_id");
```

## Перевірка результату

У pgAdmin або Prisma Studio можна показати звернення разом із кімнатою та студентом:

```sql
SELECT r.report_id, r.issue_type, r.description, r.status,
       s.student_id, rm.room_number
FROM reports r
JOIN students s ON s.student_id = r.student_id
JOIN rooms rm ON rm.room_id = r.room_id;
```

Також можна перевірити оголошення й відвідувачів:

```sql
SELECT * FROM announcements;
SELECT * FROM visitors;
```