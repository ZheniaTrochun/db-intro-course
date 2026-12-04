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

## Entities

- User - користувач, його дані
- Book - конкретна книга
- Shelf - список книг створений автоматично, або користувачем
- Genre - жанр книг (теж є свого роду списком, але на нього обов'язково посилається будь-яка книга)
- Review - рецензія - розкрита думка про книгу з оцінкою
- Comment - теж саме, що і рецензія, але без оцінки і менш "формальне"

## Attributes:
### User: 
- id - UUID - PK
- nickname - str - NOT NULL
- name - str
- surname - str
- email - str - NOT NULL
- pass_hash - str - NOT NULL
- phone - str
- subscription_type - enum(basic, premium) - NOT NULL
- role - enum (user, moderator, administartor) - NOT NULL

### Book:
- isbn - str - PK
- title - str - NOT NULL
- description - str
- status - enum(draft, published, archived) NOT NULL
- subscription_level (guest, basic, premium) NOT NULL

### Shelf:
- id - UUID - PK
- title - str - NOT NULL
- description - str

### Genre: 
- id - UUID - PK
- title - str - NOT NULL
- description - str

### Review:
- id - UUID - PK
- text - str - NOT NULL
- rating - int
- status - enum (draft, pending, approved, rejected) NOT NULL

### Comment:
- id - UUID - PK
- text - str - NOT NULL
- status - enum (draft, pending, approved, rejected) NOT NULL


### Виконав: Гавязь Максим ІМ-53