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
- Book - конкретна книга
- BookMetadata - додаткова інф-ція про книгу
- Shelf - список книг створений автоматично, або користувачем
- Genre - жанр книг (теж є свого роду списком, але на нього обов'язково посилається будь-яка книга)
- Rate - якась реакція користувачів на книгу (комент, рецензія)

## Attributes:
### User: 
- id - UUID - PK
- nickname - str - NOT NULL
- email - str - NOT NULL
- pass_hash - str - NOT NULL
- role - enum (user, moderator, administartor) - NOT NULL

### UserPrifile:
- avatar_image_url - str
- profile description - str
- name - str
- surname - str
- phone - str
- subscription_type - enum(basic, premium) - NOT NULL

### Book:
- isbn - str - PK
- title - str - NOT NULL
- status - enum(draft, published, archived) - NOT NULL
- subscription_level (guest, basic, premium) - NOT NULL

### BookMetadata:
- description - str
- publicationDate - timestamp
- pages - int
- language - enum(ukrainian, english, mandarin)

### Shelf:
- id - UUID - PK
- title - str - NOT NULL
- description - str

### Genre: 
- id - UUID - PK
- title - str - NOT NULL
- description - str

### Rate:
- id - UUID - PK
- text - str
- rating - int
- type - enum (comment, review) - NOT NULL
- status - enum (draft, pending, approved, rejected) - NOT NULL

## Relations:

- User 1..1 - 1..1 UserProfile 
- Book 0..N - 1..N User => потрібна асоціативна сутність
- Book 1..1 - 1..1 BookMetadata 
- Book 0..N - 0..N Shelf => потрібна асоціативна сутність
- Book 0..N - 0..N Genre => потрібна асоціативна сутність
- Rate 0..N - 1..1 User
- Rate 0..N - 1..1 Book


### Виконав: Гавязь Максим ІМ-53