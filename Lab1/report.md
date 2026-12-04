# Обраний домен - електронна бібліотека

### Опис домену: 
Сайт-бібліотека, де користувачі можуть читати книги онлайн, а автори - розміщувати. Бібліотека працює за принципом платних підписок з 2ма рівнями доступу: базовий (безкоштовний) та преміум. 

### Передбачений функціонал: 
* Розміщення та редагування книги авторами, 
* Тегування книг за жанрами та піджанрами, 
* Онлайн читання книг користувачами, 
* Пошук за багатьма фільтрами (теги, назви, автори, рік, довжина, [...]), 
* Створення власних списків рекомендацій користувачами, 
* Коментування книг, 
* Видання рецензій, 
* Підписка на авторів та жанри, 
* Співавторство

### Out of scope: 
* Фізичні (офлайн) бібліотеки, 
* Друковані книги, 
* Аудіокниги, 
* Рецензії на серії книг,
* Коментарі на рецензії,
* Книги написані мовою поза списку: українська, англійська, мандаринська

## Entities

- User - користувач, його дані
- UserProfile - профіль користувача
- UserSubscription - дані про підписку користувача
- Book - конкретна книга
- BookMetadata - додаткова інф-ція про книгу
- Shelf - список книг створений автоматично, або користувачем
- Genre - жанр книг (теж є свого роду списком, але на нього обов'язково посилається будь-яка книга)
- Rate - якась реакція користувачів на книгу (комент, рецензія)
### Associative entities:
- BookAuthor - з'єднує книгу з автором
- BookOnShelf - з'єднує книгу з полицею
- BookGenre - визначає жанр книги
- OnUserSubscription - поєднує двох користувачів
- OnGenreSubscription - поєднує користувача і жарн

## Attributes:
### User: 
- id - UUID - PK
- nickname - str - NOT NULL UNIQUE
- email - str - NOT NULL UNIQUE
- pass_hash - str - NOT NULL
- role - enum (user, moderator, administartor) - NOT NULL

### UserPrifile:
- user_id - UUID - PK, FK
- avatar_image_url - str
- profile_description - str
- name - str
- surname - str
- phone - str UNIQUE

### UserSubscription:
- user_id - UUID - PK, FK
- subscription_date - timestamp
- next_pay - timestamp
- plan - enum(basic, premium) - NOT NULL

### Book:
- isbn - str - PK
- title - str - NOT NULL UNIQUE
- status - enum(draft, published, archived) - NOT NULL
- subscription_level (guest, basic, premium) - NOT NULL

### BookMetadata:
- book_isbn - str - PK, FK
- description - str
- publicationDate - timestamp
- pages - int
- language - enum(ukrainian, english, mandarin) NOT NULL

### Shelf:
- id - UUID - PK
- user_id - UUID - FK
- title - str - NOT NULL
- description - str

### Genre: 
- id - UUID - PK
- parrent_genre_id - UUID - FK
- title - str - NOT NULL
- description - str

### Rate:
- id - UUID - PK
- user_id - UUID - FK NOT NULL
- book_isbn - str - FK, NOT NULL
- text - str
- rating - int
- type - enum (comment, review) - NOT NULL
- status - enum (draft, pending, approved, rejected) - NOT NULL

### BookAuthor:
- id - UUID - PK
- user_id - UUID - FK NOT NULL
- book_isbn - str - FK NOT NULL
- UNIQUE (user_id, book_isbn)

### BookOnShelf:
- id - UUID - PK
- book_isbn - str - FK NOT NULL
- shelf_id - UUID - FK NOT NULL
- UNIQUE (book_isbn, shelf_id)
 
### BookGenre:
- id - UUID - PK
- book_isbn - str - FK NOT NULL
- genre_id - UUID - FK NOT NULL
- UNIQUE (book_isbn, genre_id)
 
### OnUserSubscription:
subscription_id - UUID - PK
subscriber_id - UUID - FK
subscribed_on_id - UUID - FK
subscription_date - timestamp NOT NULL
notification_settings - enum(all, recomend, nothing) NOT NULL

### OnGenreSubscription
subscription_id - UUID - PK
subscriber_id - UUID - FK
genre_id - UUID - FK
subscription_date - timestamp NOT NULL
notification_settings - enum(all, recomend, nothing) NOT NULL

## Relations:

- User 1..1 - 1..1 UserProfile 
- User 1..1 - 1..1 UserSubscription
- User 0..1 - 0..N Shelf
- Book 0..N - 1..N User => Book 1..1 - 1..N BookAuthor and BookAuthor 0..N - 1..1 User
- Book 1..1 - 1..1 BookMetadata 
- Book 0..N - 0..N Shelf => Book 1..1 - 0..N BookOnShelf and BookOnShelf 0..N - 1..1 Shelf
- Book 0..N - 1..N Genre => Book 1..1 - 1..N BookGenre and BookGenre 0..N - 1..1 Genre
- Rate 0..N - 1..1 User
- Rate 0..N - 1..1 Book
- User 0..N - 0..N User (підписка) => User 1..1 - 0..N OnUserSubscription and OnUserSubscription 0..N - 1..1 User
- User 0..N - 0..N Genre (підписка) => User 1..1 - 0..N OnGenreSubscription and OnGenreSubscription 0..N - 1..1 Genre
- Genre 0..1 - 0..N Genre (піджанри)


### Виконав: Гавязь Максим ІМ-53