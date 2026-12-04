## Лабораторна робота №2 - створення реляційної БД в PostgreSQL

Із текстовою схемою бази даних та ER-діаграмою можна ознайомитись в [datamodel.md](.\data-model.md) та [ERD.mmd](.\ERD.mmd)

### Короткий опис:
В ході виконання роботи було створено 5 файлів: по одному - для заповнення та очищення бази даних таблицями і 3 для заповнення таблиць та перевірки обмежень (3 тестові файли з інф-цією зроблені ШІ)

### Тести:

#### Заповнення:
![users](./test-screenshots/users.png)

- `SELECT * FROM users`

![user_profiles](./test-screenshots/user_profiles.png)

- `SELECT * FROM user_profile`

![book](./test-screenshots/book.png)

- `SELECT * FROM book`

![book_metadata](./test-screenshots/book_metadata.png)

- `SELECT * FROM book_metadata`
 
![rate](./test-screenshots/rate.png)

- `SELECT * FROM rate` 

![book_on_shelf](./test-screenshots/book_on_shelf.png)

- `SELECT * FROM book_on_shelf`
 
![on_user_subscription](./test-screenshots/on_user_subscription.png)

- `SELECT * FROM on_user_subscription`

#### Констрейни:

![](./test-screenshots/rate_constraint.png)
![](./test-screenshots/empty_rate_constraint.png)
![](./test-screenshots/subscription_constraint.png)
![](./test-screenshots/on_user_subscription.png)