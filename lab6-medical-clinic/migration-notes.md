# Лабораторна робота №6
## Міграції схеми за допомогою Prisma ORM для системи обліку амбулаторних прийомів

**Виконав:** Прибитков Євгеній Максимович  
**Група:** ІМ-52  
**Дисципліна:** Бази даних

## 1. Мета роботи

Мета роботи — навчитися керувати змінами схеми PostgreSQL за допомогою Prisma ORM. Для цього використано схему медичної клініки з лабораторної роботи №5, зафіксовано її початковий стан та створено три послідовні міграції: додано окрему таблицю контактних адрес пацієнтів, поле доступності лікаря і видалено старий стовпець email після перенесення даних.

## 2. Середовище та початкові дані

Для роботи передбачено PostgreSQL 17.5 у Docker, Node.js та Prisma ORM. Схема `medical_clinic` після лабораторної роботи №5 містить сім таблиць: `patients`, `doctors`, `medications`, `appointment_statuses`, `appointments`, `prescriptions` і `prescription_items`.

Файл `lab5-medical-clinic/test_data_3nf.sql` додає тестові записи: 5 пацієнтів, 5 лікарів, 5 медикаментів, 4 статуси, 6 прийомів, 3 рецепти та 6 позицій рецептів — усього 34 записи. Зокрема, у першого пацієнта є email, а у п'ятого пацієнта email відсутній. Це дає змогу перевірити перенесення як заповнених, так і порожніх значень.

`DATABASE_URL` має вказувати на базу з параметром `?schema=medical_clinic`. Приклад шаблону міститься у файлі `.env.example`; локальний файл `.env` з паролем не додається до репозиторію.

## 3. Ініціалізація Prisma та baseline

Початковий варіант Prisma-моделей збережено у `prisma/schema.initial.prisma`. У підключеному середовищі початкову introspection можна виконати командою:

```bash
npx prisma db pull
```

Baseline `prisma/migrations/0_init/migration.sql` описує повний стан схеми після лабораторної роботи №5. Він зберігає також PostgreSQL CHECK, exclusion constraints, функції та тригери. Ці об'єкти не відображаються у Prisma Schema Language, тому їх SQL зафіксовано безпосередньо в baseline.

Оскільки база ЛР5 вже містить таблиці й дані, baseline потрібно позначити застосованим, а не запускати повторно:

```bash
npx prisma migrate resolve --applied 0_init
```

Цей крок задає початкову точку історії міграцій і не видаляє таблиці. У baseline немає команди `DROP SCHEMA`.

## 4. Зміни схеми

Кожна зміна ізольована в окремому каталозі міграції та відображена у фінальному `prisma/schema.prisma`.

### 4.1. Міграція `add_patient_emails`: нова таблиця

Спочатку email зберігався як необов'язкове поле в таблиці пацієнтів:

```prisma
model patients {
  patient_id Int     @id @default(autoincrement())
  email      String? @db.VarChar(254)
}
```

Додано таблицю для контактної адреси з первинним і зовнішнім ключем `patient_id`. Вона підтримує не більше однієї адреси на пацієнта, але дозволяє кільком пацієнтам мати спільну адресу, як і початкова схема.

```prisma
model patient_emails {
  patient_id Int      @id
  email      String   @db.VarChar(254)
  patients   patients @relation(fields: [patient_id], references: [patient_id], onDelete: Cascade)
}
```

Перед видаленням старого стовпця SQL копіює всі наявні ненульові адреси:

```sql
INSERT INTO "patient_emails" ("patient_id", "email")
SELECT "patient_id", "email"
FROM "patients"
WHERE "email" IS NOT NULL;
```

Для нового поля збережено перевірку на непорожній email, а видалення пацієнта каскадно видаляє його контактний запис. Міграція міститься в `prisma/migrations/20261219090000_add_patient_emails/migration.sql`.

### 4.2. Міграція `add_doctor_availability`: поле доступності лікаря

У таблицю `doctors` додано булеве поле `is_accepting_new_patients`. Воно показує, чи приймає лікар нових пацієнтів.

```prisma
is_accepting_new_patients Boolean @default(true)
```

SQL задає `NOT NULL DEFAULT true`, тому наявні записи лікарів одержують значення `true`:

```sql
ALTER TABLE "doctors"
ADD COLUMN "is_accepting_new_patients" BOOLEAN NOT NULL DEFAULT true;
```

Міграція міститься в `prisma/migrations/20261219091000_add_doctor_availability/migration.sql`.

### 4.3. Міграція `drop_patients_email`: видалення старого поля

Після перенесення адрес у першій міграції поле `patients.email` більше не потрібне. Воно видаляється окремим третім кроком:

```sql
ALTER TABLE "patients" DROP COLUMN "email";
```

У фінальній Prisma-моделі `patients` адресу отримують через зв'язок `patient_emails`. Такий порядок дозволяє зберегти email пацієнтів перед видаленням старого стовпця. Міграція міститься в `prisma/migrations/20261219092000_drop_patients_email/migration.sql`.

## 5. Перевірка змін через Prisma Client

Файл `scripts/verify.js` перевіряє нову таблицю та поле лікаря, а також отримує список пацієнтів разом з email і прийомами. Upsert для пацієнта 1 дає змогу повторно запустити перевірку без створення дубльованого контакту. Після перевірки прапорець лікаря 1 повертається до `true`.

Запуск:

```bash
npm install
npx prisma generate
npx prisma migrate deploy
npm run verify
npx prisma migrate status
```

Для наявної бази ЛР5 перед `migrate deploy` спершу виконується команда baseline з розділу 3. Скрипт потребує тестових записів пацієнта й лікаря з ID 1. SQL-варіант тих самих операцій для pgAdmin або psql збережено у `scripts/verify.sql`.

**Очікувана перевірка після запуску:** виводиться контакт пацієнта, прапорець лікаря змінюється на `false`, список показує email і кількість прийомів, а старого поля `patients.email` немає. У цій сесії PostgreSQL не була підключена, тому фактичний запуск і вивід ще не зафіксовані.

## 6. Файли лабораторної роботи

- `prisma/schema.initial.prisma` — початкове представлення схеми після ЛР5.
- `prisma/schema.prisma` — схема після всіх трьох змін.
- `prisma/migrations/0_init/` — baseline початкової схеми.
- `prisma/migrations/20261219090000_add_patient_emails/` — нова таблиця та перенесення email.
- `prisma/migrations/20261219091000_add_doctor_availability/` — поле доступності лікаря.
- `prisma/migrations/20261219092000_drop_patients_email/` — видалення перенесеного стовпця.
- `scripts/verify.js` і `scripts/verify.sql` — перевірка змін.
- `package.json` та `.env.example` — залежності й шаблон підключення.
- `migration-notes.md` — цей звіт.

## 7. Висновок

У роботі підготовлено історію змін схеми клініки за допомогою Prisma Migrate. Дані email переносяться до нової таблиці перед видаленням попереднього поля, а новий атрибут доступності лікаря має значення за замовчуванням для наявних записів. Baseline фіксує схему ЛР5 без повторного створення таблиць. Скрипти перевірки підготовлені для запуску на базі з тестовими даними.
