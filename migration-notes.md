# Лабораторна 6: Міграції схеми через Prisma ORM

## Початкова схема
```
generator client {
  provider = "prisma-client"
  output   = "../generated/prisma"
}

datasource db {
  provider = "postgresql"
}

/// This table contains check constraints and requires additional setup for migrations. Visit https://pris.ly/d/check-constraints for more info.
model appointments {
  appointment_id   Int          @id @default(autoincrement())
  patient_id       Int
  doctor_id        Int
  appointment_date DateTime     @db.Timestamp(6)
  appointment_end  DateTime     @db.Timestamp(6)
  diagnosis        String?
  status           String       @db.VarChar(50)
  doctors          doctors      @relation(fields: [doctor_id], references: [doctor_id], onDelete: NoAction, onUpdate: NoAction)
  patients         patients     @relation(fields: [patient_id], references: [patient_id], onDelete: NoAction, onUpdate: NoAction)
  treatments       treatments[]

  @@unique([doctor_id, appointment_date])
  @@unique([patient_id, appointment_date])
}

model departments {
  department_id      Int                  @id @default(autoincrement())
  name               String               @unique @db.VarChar(100)
  building           String               @db.VarChar(200)
  floor              Int
  doctor_departments doctor_departments[]
}

model doctor_departments {
  doctor_id     Int
  department_id Int
  departments   departments @relation(fields: [department_id], references: [department_id], onDelete: NoAction, onUpdate: NoAction)
  doctors       doctors     @relation(fields: [doctor_id], references: [doctor_id], onDelete: NoAction, onUpdate: NoAction)

  @@id([doctor_id, department_id])
}

model doctors {
  doctor_id          Int                  @id @default(autoincrement())
  first_name         String               @db.VarChar(100)
  last_name          String               @db.VarChar(100)
  specialization     String               @db.VarChar(200)
  phone              String               @unique @db.VarChar(20)
  appointments       appointments[]
  doctor_departments doctor_departments[]
}

model patients {
  patient_id    Int            @id @default(autoincrement())
  first_name    String         @db.VarChar(100)
  last_name     String         @db.VarChar(100)
  date_of_birth DateTime       @db.Date
  phone         String         @unique @db.VarChar(20)
  email         String         @unique @db.VarChar(100)
  appointments  appointments[]
}

/// This table contains check constraints and requires additional setup for migrations. Visit https://pris.ly/d/check-constraints for more info.
model treatments {
  treatment_id   Int          @id @default(autoincrement())
  appointment_id Int
  type           String       @db.VarChar(100)
  details        String?
  status         String       @db.VarChar(50)
  appointments   appointments @relation(fields: [appointment_id], references: [appointment_id], onDelete: NoAction, onUpdate: NoAction)
}
```
Початкова схема отримана командою npx prisma db pull з бази, яка відповідає лабораторній 5 (таблиці patients, doctors, departments, doctor_departments, appointments, treatments). Таблиця departments уже містить стовпці building і floor (результат нормалізації в лабораторній 5).

Prisma попередила, що CHECK-обмеження (appointments_status_check, chk_appointment_time, treatments_status_check) не підтримуються в schema.prisma. Вони лишаються в базі, але не описані в моделях.

## Міграція 1: init

Мета: створити історію міграцій для існуючої схеми.

Що зроблено: тестову базу lab6 створено, історію міграцій ініціалізовано командою npx prisma migrate dev --name init. Таблиці створені Prisma з schema.prisma.

Результат: npx prisma migrate status показує Database schema is up to date!. Міграція застосована, історія й база узгоджені.


---

## Міграція 2: add-patient-notes

Мета: додати необов'язкове поле для нотаток про пацієнта.

Що змінено: у моделі patients додано поле notes.

Фрагмент `schema.prisma` (до):
model patients {
  ...
  email         String   @unique @db.VarChar(100)
}

Фрагмент `schema.prisma` (після):
model patients {
  ...
  email         String   @unique @db.VarChar(100)
  notes         String?
}

SQL (`migration.sql`):
-- AlterTable
ALTER TABLE "patients" ADD COLUMN "notes" TEXT;

У результаті є notes з типом text.

Коментар: поле необов'язкове (String?), тому існуючі рядки не порушуються, значення NULL.

---

## Міграція 3: add-review-table

Мета: додати таблицю відгуків на прийом.

Що змінено: створено модель review з зовнішнім ключем на appointments.

Фрагмент `schema.prisma` (після):
model review {
  review_id      Int          @id @default(autoincrement())
  appointment_id Int
  rating         Int
  comment        String?
  appointments   appointments @relation(fields: [appointment_id], references: [appointment_id])
}
У моделі appointments додано рядок review review[].

SQL (`migration.sql`): CREATE TABLE "review" (...) і ALTER TABLE "review" ADD CONSTRAINT ... FOREIGN KEY ("appointment_id") REFERENCES "appointments"("appointment_id").

Перевірка: Prisma Studio або скрипт: створено відгук для існуючого прийому, запит повертає його. 

Коментар: зовнішній ключ гарантує, що відгук посилається на реальний прийом.

---

## Міграція 4: drop-patient-notes

Мета: показати видалення поля.

Що змінено: видалено поле notes з моделі patients.

SQL (`migration.sql`):
-- AlterTable
ALTER TABLE "patients" DROP COLUMN "notes";

Ризик: видалення поля з даними знищує їх. Поле notes було тестовим, тому втрат немає.

Перевірка: повторний запит з колонками patients більше не показує notes. 

---

## Висновки

- Міграції застосовуються послідовно, кожна в окремій папці з migration.sql.
- Prisma не підтримує CHECK, тому обмеження в базі не відображені в schema.prisma.