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
- **nickname - VARCHAR(50) - NOT NULL UNIQUE** - нікнейм користувача
- **email - VARCHAR(255) - NOT NULL UNIQUE** - ел. пошта
- **pass_hash - VARCHAR(255) - NOT NULL** - хеш паролю, який має звірятись при авторизації
- **role - enum (user, moderator, administartor) - NOT NULL** - чи є користувач модератором чи адміністратором

### UserPrifile:
- **user_id - UUID - PK, FK** - посиланя на ідентифікаторр юзера для реалізації 1..1
- **avatar_image_url - TEXT** - пряме посилання на аватар користувача
- **profile_description - TEXT** - опис профілю
- **name - VARCHAR(50)** - ім'я
- **surname - VARCHAR(50)** - призвище
- **phone - VARCHAR(20) UNIQUE** - номер моб. телефону

### UserSubscription:
- **user_id - UUID - PK, FK** - посиланя на ідентифікаторр юзера для реалізації 1..1
- **subscription_date - TIMESTAMP** - дата підписки
- **next_pay - TIMESTAMP** - дата наступної оплати
- **plan - enum(basic, premium) - NOT NULL** - чи є в користувача підписка

### Book:
- **isbn - VARCHAR(20) - PK** - унікальний міжнародний ідентифікатор для книг
- **title - VARCHAR(255) - NOT NULL UNIQUE** - нпазва
- **status - enum(draft, published, archived) - NOT NULL** - статус книги
- **subscription_level (guest, basic, premium) - NOT NULL** - чи загальнооодоступна ця книга, чи за підпискоою

### BookMetadata:
- **book_isbn - VARCHAR(20) - PK, FK** - поосилання на книгу для реалізації 1..1
- **description - TEXT** - оопис книги
- **publicationDate - TIMESTAMP** - дата публікації книги (може бути NULL, якщо книга не публіковалась)
- **pages - INTEGER** - кількість сторінок
- **language - enum(ukrainian, english, mandarin) NOT NULL** - мова, якою написана кнга

### Shelf:
- **id - UUID - PK** - унікальний ідентифікатор полиці
- **user_id - UUID - FK** - посилання на користувача
- **title - VARCHAR(150) - NOT NULL** - назва полиці 
- **description - TEXT** - опис

### Genre: 
- **id - UUID - PK** - унікальний ідентифікатор жанру
- **parrent_genre_id - UUID - FK** - посилання на батьківський жанр
- **title - VARCHAR(150) - NOT NULL** - назва жанру
- **description - TEXT** - опис жанру

### Rate:
- **id - UUID - PK** - унікат=льний ідентифікатор кожного відгуку
- **user_id - UUID - FK NOT NULL** - посилання на юзера
- **book_isbn - VARCHAR(20) - FK, NOT NULL** - посилання на книгу
- **text - TEXT** - текст повідомленя
- **rating - INTEGER** - виставлена оцінка
- **type - enum (comment, review) - NOT NULL** - це рецензія, чи коментар
- **status - enum (draft, pending, approved, rejected) - NOT NULL** - статус модерації

### BookAuthor:
- **id - UUID - PK** - унікальний ідентифікатоор авторства
- **user_id - UUID - FK NOT NULL** - посилання
- **book_isbn - VARCHAR(20) - FK NOT NULL** - посилання
- UNIQUE (user_id, book_isbn)

### BookOnShelf:
- **id - UUID - PK**
- **book_isbn - VARCHAR(20) - FK NOT NULL**
- **shelf_id - UUID - FK NOT NULL**
- UNIQUE (book_isbn, shelf_id)
 
### BookGenre:
- **id - UUID - PK**
- **book_isbn - VARCHAR(20) - FK NOT NULL**
- **genre_id - UUID - FK NOT NULL**
- UNIQUE (book_isbn, genre_id)
 
### OnUserSubscription:
- **subscription_id - UUID - PK** - унікальний ідентифікатор підписка
- **subscriber_id - UUID - FK** - поосилання на того, хто підписався
- **subscribed_on_id - UUID - FK** - посилання на кого підписались
- **subscription_date - TIMESTAMP NOT NULL** - коли підписались
- **notification_settings - enum(all, recomend, nothing) NOT NULL** - які повідомлення надсилати

### OnGenreSubscription
- **subscription_id - UUID - PK** - унікальний ідентифікатор підписка
- **subscriber_id - UUID - FK** - поосилання на того, хто підписався
- **genre_id - UUID - FK** - поосилання на жанр
- **subscription_date - TIMESTAMP NOT NULL** - коли підписались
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
