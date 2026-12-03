# Лабораторна 3. Операції з даними бібліотеки

Брюховецький Євген Вадимович, ІМ-51.

Використано шість таблиць та початкові дані лабораторної 2. [operations.sql](operations.sql) містить запити в порядку виконання. [Результат запуску](results/operations.txt) збережено з PostgreSQL 17.5.

| Запит | Мета | Очікуваний результат |
|---|---|---|
| Q1 SELECT WHERE | Історія читачки 1 | Видачі 1, 3, 8, 9 з інвентарними номерами та датами |
| Q2 SELECT WHERE IS NULL | Поточні незавершені видачі | Видачі 8 і 9, примірники 101 і 102 |
| Q3 INSERT | Зареєструвати читача 90 | Один новий запис без обов'язкової першої видачі |
| Q4 UPDATE SET WHERE | Змінити його телефон | Змінено тільки reader_id=90; останні цифри 091 |
| Q5 INSERT | Видати примірник 202 | Видача 90 з returned_on=NULL |
| Q6 UPDATE | Повернути лише примірник із видачі 8 | Видача 8 завершена з простроченням, 9 лишається активною |
| Q7 DELETE WHERE | Прибрати помилкову реєстрацію 91 | 0 записів із reader_id=91; наявну історію не видалено |

Після кожної зміни виконано SELECT. Перед UPDATE і DELETE використано SELECT із відповідною умовою. Блок DO перевіряє конкретні значення. Усі перевірки завершилися успішно. Наприкінці ROLLBACK повертає початковий стан: 6 читачів і 10 видач. Це свідомо повторювана демонстрація, а не збереження тестової видачі назавжди. Для справжньої операції після перевірки потрібен COMMIT.

Кожна UPDATE/DELETE має WHERE. FK захищають читачів з історією від видалення. Обмеження лабораторної 2 залишаються активними, тому помилкова дата або повторна активна видача не можуть пройти.

Запуск із кореня репозиторію після лабораторної 2:

```powershell
$env:DATABASE_URL='postgresql://postgres:password123@localhost:5432/library_labs'
node db-lab2-library/run.cjs db-lab3-library/operations.sql
```

Вимоги SELECT/INSERT/UPDATE/DELETE, WHERE, транзакції та перевірка результатів покрито Q1-Q7. У таблицях збережено не менше 5 рядків; початкове заповнення - [seed.sql](https://github.com/zxromxnd/db-intro-course/blob/lab2-library/db-lab2-library/seed.sql). [Завдання курсу](https://github.com/ZheniaTrochun/db-intro-course/blob/fcbed425a9f1470751ce84dd850e9a7b230f24ee/labs/3%20-%20OLTP/lab_3.md).

## Підготовка окремої гілки PR

Цей PR містить лише файли лабораторної 3. Залежності попередніх робіт отримати з їхніх гілок. Команди виконати з кореня власної локальної копії репозиторію перед наведеним вище запуском. Вони додають файли лише до робочої папки, без коміту.

```powershell
git fetch https://github.com/zxromxnd/db-intro-course.git lab2-library
git restore --source=FETCH_HEAD --worktree -- db-lab2-library
npm ci --prefix db-lab2-library
```

Для нової порожньої бази спочатку задати DATABASE_URL і завантажити схему та дані:

```powershell
$env:DATABASE_URL='postgresql://postgres:password123@localhost:5432/library_labs'
node db-lab2-library/run.cjs db-lab2-library/schema.sql db-lab2-library/seed.sql
```

Потім виконати команди перевірки цієї лабораторної. Схему й seed повторно в заповнену базу не завантажувати.
