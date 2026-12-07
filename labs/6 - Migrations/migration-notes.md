# Лабораторна робота 6. Міграції схеми БД за допомогою Prisma

Проєкт: student-manager

Студенти групи ІМ-о51:

Кузнецов Кирило  
Тараєв Олексій  
Машута Олександр  
Конкус Андрій

## 1.

Взяли БД, створену під час 5-ї лабораторної роботи, і виконали наступні команди, щоб інсталювати та ініціалізувати Prisma:

```
$ npm init -y
$ npm i prisma -D
$ npx prisma init --datasource-provider postgresql
```

У .env прописали відповідний рядок.

```
DATABASE_URL="postgresql://postgres:YOUR_PASSWORD@localhost:5432/student_manager?schema=public"
```

Після `npx prisma db pull` в schema.prisma сформувалось 6 моделей (так само, як і назви таблиць).

Нам потрібно було відтворити 3 зміни, кожну в окремій міграції.

## 2. Міграція add-reminders-table

Хотіли, щоб для кожної домашки можна було поставити нагадування (або кілька нагадувань) про строк її виконання, тобто дату, коли треба нагадати студенту, і чи надіслано вже нагадування. Тобто створюємо нову таблицю, пов'язану один-до-багатьох із homeworks.

Стан схеми до внесення зміни:

```prisma
model homeworks {
id Int @id @default(autoincrement())
student_id Int
subject_id Int
title String @db.VarChar(200)
start_date DateTime @db.Date
due_date DateTime @db.Date
status String @db.VarChar(20)
...
}
```

Стан після:

```prisma
model homeworks {
...
reminders reminders[]
}

model reminders {
id Int @id @default(autoincrement())
homework_id Int
remind_at DateTime
sent Boolean @default(false)

homeworks homeworks @relation(fields: [homework_id], references: [id], onDelete: NoAction, onUpdate: NoAction)
}
```

`npx prisma migrate dev --name add-reminders-table`

Відповідна міграція:

```
CREATE TABLE reminders (
    id SERIAL PRIMARY KEY,
    homework_id INTEGER NOT NULL REFERENCES homeworks(id),
    remind_at TIMESTAMP(3) NOT NULL,
    sent BOOLEAN NOT NULL DEFAULT false
);
```

## 3. Міграція add-priority-to-homeworks

Також хотілося б вказати для кожної домашки пріоритет (low, normal, high). Оскільки у Prisma можна вказати значення за замовчуванням, і для нас це normal, то старим записам не треба нічого робити.

Стан схеми до внесення зміни:

```prisma
model homeworks {
...
due_date DateTime @db.Date
status String @db.VarChar(20)
}
```

Після:

```prisma
model homeworks {
...
due_date DateTime @db.Date
status String @db.VarChar(20)
priority String @default("normal")
}
```

`npx prisma migrate dev --name add-priority-to-homeworks`

Відповідна міграція:

```
-- AlterTable
ALTER TABLE "homeworks" ADD COLUMN "priority" TEXT NOT NULL DEFAULT 'normal';
```

## 4. Міграція rename-due-date-to-deadline

Вирішили, що краще перейменувати due_date на deadline. Але Prisma видаляє старе поле і додає нове. Нове поле доводиться робити optional, бо інакше не вийде додати стовпець, який NOT NULL, але для деяких записів ми не можемо одразу вказати йому значення.

Стан до:

```prisma
model homeworks {
...
start_date DateTime @db.Date
due_date DateTime @db.Date
status String @db.VarChar(20)
}
```

Стан після:

```prisma
model homeworks {
...
start_date DateTime @db.Date
deadline DateTime? @db.Date
status String @db.VarChar(20)
}
```

`npx prisma migrate dev --name rename-due-date-to-deadline`

Відповідна міграція:

```
-- AlterTable
ALTER TABLE "homeworks" DROP COLUMN "due_date";
ALTER TABLE "homeworks" ADD COLUMN "deadline" DATE;
```

## 5.

Щоб перевірити, що все працює коректно, написали простий скрипт verify.js, в якому додаємо одне нагадування для першої домашки, потім отримуємо всі домашки разом із нагадуваннями:

```javascript
const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
    await prisma.reminders.create({
        data: {
            homework_id: 1,
            remind_at: new Date('2026-11-08T18:00:00')
        }
    });

    const homeworks = await prisma.homeworks.findMany({
        include: { reminders: true }
    });
    console.log(homeworks);
}

main();
```

`node verify.js` відпрацював успішно. Як бачимо, у першої домашки є одне додане нагадування, а в усіх є поля deadline та priority:

![Застосування міграцій і результат node verify.js](screenshots/lab6_migrations_terminal.png)

![Таблиця homeworks із нагадуванням у Prisma Studio](screenshots/lab6_prisma_studio.png)
