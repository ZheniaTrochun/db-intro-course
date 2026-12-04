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
- **id - UUID - PK** - унікальний ідентифікатор користувача
- **nickname - str - NOT NULL UNIQUE** - нікнейм користувача
- **email - str - NOT NULL UNIQUE** - ел. пошта
- **pass_hash - str - NOT NULL** - хеш паролю, який має звірятись при авторизації
- **role - enum (user, moderator, administartor) - NOT NULL** - чи є користувач модератором чи адміністратором

### UserPrifile:
- **user_id - UUID - PK, FK** - посиланя на ідентифікаторр юзера для реалізації 1..1
- **avatar_image_url - str** - пряме посилання на аватар користувача
- **profile_description - str** - опис профілю
- **name - str** - ім'я
- **surname - str** - призвище
- **phone - str UNIQUE** - номер моб. телефону

### UserSubscription:
- **user_id - UUID - PK, FK** - посиланя на ідентифікаторр юзера для реалізації 1..1
- **subscription_date - timestamp** - дата підписки
- **next_pay - timestamp** - дата наступної оплати
- **plan - enum(basic, premium) - NOT NULL** - чи є в користувача підписка

### Book:
- **isbn - str - PK** - унікальний міжнародний ідентифікатор для книг
- **title - str - NOT NULL UNIQUE** - нпазва
- **status - enum(draft, published, archived) - NOT NULL** - статус книги
- **subscription_level (guest, basic, premium) - NOT NULL** - чи загальнооодоступна ця книга, чи за підпискоою

### BookMetadata:
- **book_isbn - str - PK, FK** - поосилання на книгу для реалізації 1..1
- **description - str** - оопис книги
- **publicationDate - timestamp** - дата публікації книги (може бути NULL, якщо книга не публіковалась)
- **pages - int** - кількість сторінок
- **language - enum(ukrainian, english, mandarin) NOT NULL** - мова, якою написана кнга

### Shelf:
- **id - UUID - PK** - унікальний ідентифікатор полиці
- **user_id - UUID - FK** - посилання на користувача
- **title - str - NOT NULL** - назва полиці 
- **description - str** - опис

### Genre: 
- **id - UUID - PK** - унікальний ідентифікатор жанру
- **parrent_genre_id - UUID - FK** - посилання на батьківський жанр
- **title - str - NOT NULL** - назва жанру
- **description - str** - опис жанру

### Rate:
- **id - UUID - PK** - унікат=льний ідентифікатор кожного відгуку
- **user_id - UUID - FK NOT NULL** - посилання на юзера
- **book_isbn - str - FK, NOT NULL** - посилання на книгу
- **text - str** - текст повідомленя
- **rating - int** - виставлена оцінка
- **type - enum (comment, review) - NOT NULL** - це рецензія, чи коментар
- **status - enum (draft, pending, approved, rejected) - NOT NULL** - статус модерації

### BookAuthor:
- **id - UUID - PK** - унікальний ідентифікатоор авторства
- **user_id - UUID - FK NOT NULL** - посилання
- **book_isbn - str - FK NOT NULL** - посилання
- UNIQUE (user_id, book_isbn)

### BookOnShelf:
- **id - UUID - PK**
- **book_isbn - str - FK NOT NULL**
- **shelf_id - UUID - FK NOT NULL**
- UNIQUE (book_isbn, shelf_id)
 
### BookGenre:
- **id - UUID - PK**
- **book_isbn - str - FK NOT NULL**
- **genre_id - UUID - FK NOT NULL**
- UNIQUE (book_isbn, genre_id)
 
### OnUserSubscription:
- **subscription_id - UUID - PK** - унікальний ідентифікатор підписка
- **subscriber_id - UUID - FK** - поосилання на того, хто підписався
- **subscribed_on_id - UUID - FK** - посилання на кого підписались
- **subscription_date - timestamp NOT NULL** - коли підписались
- **notification_settings - enum(all, recomend, nothing) NOT NULL** - які повідомлення надсилати

### OnGenreSubscription
- **subscription_id - UUID - PK** - унікальний ідентифікатор підписка
- **subscriber_id - UUID - FK** - поосилання на того, хто підписався
- **genre_id - UUID - FK** - поосилання на жанр
- **subscription_date - timestamp NOT NULL** - коли підписались
- **notification_settings - enum(all, recomend, nothing) NOT NULL** - які повідомлення надсилати

## Relations:

- **User 1..1 - 1..1 UserProfile** - 1 користувач має рівно 1 профіль
- **User 1..1 - 1..1 UserSubscription** - 1 користувач має рівно 1 інформацію про підписку
- **User 0..1 - 0..N Shelf** - користувач може бути автором безлічі полиць або взагалі без полиць. До ооднієї поолиці завжди відноситься не більше одного користувача (0 - якщо поолиця - системна)
- **Book 0..N - 1..N User** => **Book 1..1 - 1..N BookAuthor** and **BookAuthor 0..N - 1..1 User** - Книгу може написамти будь яка кількість користувачів, але щонайменше 1. Користувач може написати будь яку кількість книг, або не писати їх зовсім
- **Book 1..1 - 1..1 BookMetadata** - кожна книга у відповідність має строго одно розширену інформацію
- **Book 0..N - 0..N Shelf** => **Book 1..1 - 0..N BookOnShelf** and **BookOnShelf 0..N - 1..1 Shelf** - Одна книга моооже зберігатись на будь якій кількості поолиць. Так самоо як і поолиця може мати безліч книг на ній 
- **Book 0..N - 1..N Genre** => **Book 1..1 - 1..N BookGenre** and **BookGenre 0..N - 1..1 Genre** - Одна книга може належати до будь-якої кількості жанрів, але не менш ніж до 1. Жанр може включати в себе будь-яку кількість книг
- **Rate 0..N - 1..1 User** - відгук завжди належить рівно одному користувачу. Користувач може залишити будь-яку кількість відгуків
- **Rate 0..N - 1..1 Book** - відгук завжди належить рівно одній книзі. Книга мооже мати безліч відгуків
- **User 0..N - 0..N User** (підписка) => **User 1..1 - 0..N OnUserSubscription** and **OnUserSubscription 0..N - 1..1 User** - користувач може підписатись на будь-яку кількість інших користувачів. Так само як і будь-яка кількість коористувачів мооооже бути підписана до одного користувача
- **User 0..N - 0..N Genre** (підписка) => **User 1..1 - 0..N OnGenreSubscription** and **OnGenreSubscription 0..N - 1..1 Genre** - користувач може підписатись на будь-яку кількість жанрів. Так само як і будь-яка кількість коористувачів може бути підписана до одного жанру
- **Genre 0..1 - 0..N Genre** (піджанри) - Жанр може відноситись до 1 іншого жанру, як до батьківського, а може бути самостійним. Жанр моооже бути батьківським для будь-якої кількості інших жанрів

## Діаграма:

```mermaid
erDiagram
    User {
        uuid id PK
        string nickname UK "NOT NULL"
        string email UK "NOT NULL"
        string pass_hash "NOT NULL"
        enum role "user, moderator, administrator | NOT NULL"
    }

    UserProfile {
        uuid user_id PK,FK
        string avatar_image_url
        string profile_description
        string name
        string surname
        string phone UK
    }

    UserSubscription {
        uuid user_id PK,FK
        timestamp subscription_date
        timestamp next_pay
        enum plan "basic, premium | NOT NULL"
    }

    Book {
        string isbn PK
        string title UK "NOT NULL"
        enum status "draft, published, archived | NOT NULL"
        enum subscription_level "guest, basic, premium | NOT NULL"
    }

    BookMetadata {
        string book_isbn PK,FK
        string description
        timestamp publicationDate
        int pages
        enum language "ukrainian, english, mandarin | NOT NULL"
    }

    Shelf {
        uuid id PK
        uuid user_id FK "NULL для автоматичних полиць"
        string title "NOT NULL"
        string description
    }

    Genre {
        uuid id PK
        uuid parrent_genre_id FK "NULL для кореневих жанрів"
        string title "NOT NULL"
        string description
    }

    Rate {
        uuid id PK
        uuid user_id FK "NOT NULL"
        string book_isbn FK "NOT NULL"
        string text
        int rating
        enum type "comment, review | NOT NULL"
        enum status "draft, pending, approved, rejected | NOT NULL"
    }

    BookAuthor {
        uuid id PK
        uuid user_id FK "NOT NULL | UNIQUE(user_id, book_isbn)"
        string book_isbn FK "NOT NULL | UNIQUE(user_id, book_isbn)"
    }

    BookOnShelf {
        uuid id PK
        string book_isbn FK "NOT NULL | UNIQUE(book_isbn, shelf_id)"
        uuid shelf_id FK "NOT NULL | UNIQUE(book_isbn, shelf_id)"
    }

    BookGenre {
        uuid id PK
        string book_isbn FK "NOT NULL | UNIQUE(book_isbn, genre_id)"
        uuid genre_id FK "NOT NULL | UNIQUE(book_isbn, genre_id)"
    }

    OnUserSubscription {
        uuid subscription_id PK
        uuid subscriber_id FK "NOT NULL"
        uuid subscribed_on_id FK "NOT NULL"
        timestamp subscription_date "NOT NULL"
        enum notification_settings "all, recomend, nothing | NOT NULL"
    }

    OnGenreSubscription {
        uuid subscription_id PK
        uuid subscriber_id FK "NOT NULL"
        uuid genre_id FK "NOT NULL"
        timestamp subscription_date "NOT NULL"
        enum notification_settings "all, recomend, nothing | NOT NULL"
    }

    User ||--|| UserProfile : "has"
    User ||--|| UserSubscription : "has"
    Book ||--|| BookMetadata : "has"

    User |o--o{ Shelf : "owns"
    User ||--o{ Rate : "writes"
    Book ||--o{ Rate : "receives"
    Genre |o--o{ Genre : "parent of"

    Book ||--|{ BookAuthor : "written by"
    User ||--o{ BookAuthor : "authors"

    Book ||--o{ BookOnShelf : "placed on"
    Shelf ||--o{ BookOnShelf : "contains"

    Book ||--|{ BookGenre : "tagged with"
    Genre ||--o{ BookGenre : "categorizes"

    User ||--o{ OnUserSubscription : "subscribes"
    User ||--o{ OnUserSubscription : "subscribed to"

    User ||--o{ OnGenreSubscription : "subscribes"
    Genre ||--o{ OnGenreSubscription : "has subscribers"
```


### Виконав: Гавязь Максим ІМ-53